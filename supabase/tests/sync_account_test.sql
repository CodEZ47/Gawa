-- supabase/tests/sync_account_test.sql: sync_pull returns only what RLS allows, and
-- account deletion keeps balances while removing the person
-- (docs/supabase-design.md §3.3, §8.2, §11.3).
begin;
create extension if not exists pgtap with schema extensions;
select plan(17);

insert into auth.users (id, email, aud, role, raw_user_meta_data) values
  ('11111111-1111-1111-1111-111111111111', 'alice@test.local', 'authenticated', 'authenticated', '{"full_name":"Alice Example"}'),
  ('22222222-2222-2222-2222-222222222222', 'bob@test.local',   'authenticated', 'authenticated', '{}'),
  ('44444444-4444-4444-4444-444444444444', 'dave@test.local',  'authenticated', 'authenticated', '{}');

-- profiles: a display name only, never the email (§3.3)
select is((select display_name from public.profiles where id = '11111111-1111-1111-1111-111111111111'),
          'Alice Example', 'the profile takes the Google full name');
select is((select display_name from public.profiles where id = '22222222-2222-2222-2222-222222222222'),
          'bob', 'without a name, the part of the email before the @ (never the whole email)');

create function pg_temp.login(p_uid uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', p_uid, 'role', 'authenticated')::text, true);
$$;
create function pg_temp.mid(p_name text) returns uuid language sql security definer as $$
  select id from public.group_members where display_name = p_name
$$;
create temp table t (k text primary key, v text);
grant all on t to authenticated;

set local role authenticated;
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select public.create_group('aaaaaaaa-0000-0000-0000-000000000001', 'Flat', '#B3522E', 'RWF', 'Alice');
insert into t select 'code', public.create_invite('aaaaaaaa-0000-0000-0000-000000000001')->>'code';
select pg_temp.login('22222222-2222-2222-2222-222222222222');
select public.accept_invite((select v from t where k = 'code'), 'Bob');
select pg_temp.login('44444444-4444-4444-4444-444444444444');
select public.create_group('dddddddd-0000-0000-0000-000000000001', 'Dave''s', null, 'RWF', 'Dave');

select pg_temp.login('11111111-1111-1111-1111-111111111111');
select public.save_expense(jsonb_build_object(
  'id', 'eeeeeeee-0000-0000-0000-000000000001', 'group_id', 'aaaaaaaa-0000-0000-0000-000000000001',
  'title', 'Rent', 'amount_minor', 3000, 'currency', 'RWF', 'category_key', 'rent', 'spent_at', now(),
  'split_method', 'equal',
  'payers', jsonb_build_array(jsonb_build_object('member_id', pg_temp.mid('Alice'), 'paid_minor', 3000)),
  'shares', jsonb_build_array(jsonb_build_object('member_id', pg_temp.mid('Alice'), 'owed_minor', 1500),
                              jsonb_build_object('member_id', pg_temp.mid('Bob'),   'owed_minor', 1500))),
  null, gen_random_uuid());

-- sync_pull: only my groups, with the expense and its children
select pg_temp.login('22222222-2222-2222-2222-222222222222');
insert into t select 'pull', public.sync_pull()::text;
select is((select jsonb_array_length(v::jsonb->'groups') from t where k = 'pull'), 1, 'Bob pulls only his own group');
select is((select v::jsonb->'expenses'->0->>'title' from t where k = 'pull'), 'Rent', 'with its expense');
select is((select jsonb_array_length(v::jsonb->'expenses'->0->'shares') from t where k = 'pull'), 2, 'and its shares');
select ok((select (v::jsonb->'activity') @> '[{"kind":"expense.created"}]' from t where k = 'pull'), 'and the activity');
select is((public.sync_pull_group('dddddddd-0000-0000-0000-000000000001')->'groups'), '[]'::jsonb,
          'sync_pull_group returns nothing for a group I''m not in');
select is((public.sync_pull(now() + interval '1 hour')->'expenses'), '[]'::jsonb,
          'nothing changed since a later cursor');

-- delete_my_account (step 1 of the delete-account Edge Function, §11.3)
-- Alice is the owner of Flat; Bob is still in it.
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select is(public.delete_my_account()->>'archived_groups', '0', 'Alice''s cleanup: Flat still has Bob, so nothing is archived');
reset role;
select is((select count(*)::int from auth.users where id = '11111111-1111-1111-1111-111111111111'), 1,
          'the SQL step doesn''t delete the auth user (the Edge Function does, via the Auth admin API)');
select results_eq($$ select display_name, user_id, status::text from public.group_members
                     where id = (select payer.member_id from public.expense_payers payer
                                  where payer.expense_id = 'eeeeeeee-0000-0000-0000-000000000001') $$,
  $$ values ('Deleted user'::text, null::uuid, 'left'::text) $$,
  'her membership stays, as "Deleted user" with no account, so balances keep working');
select is((select role::text from public.group_members where display_name = 'Bob'), 'owner',
          'ownership passed to the remaining member');
select is((select archived_at from public.groups where id = 'aaaaaaaa-0000-0000-0000-000000000001'), null,
          'Flat stays active');

-- Dave is the only member with an account in his group (plus a placeholder): it is archived
set local role authenticated;
select pg_temp.login('44444444-4444-4444-4444-444444444444');
insert into public.group_members (id, group_id, display_name)
  values ('99999999-0000-0000-0000-000000000001', 'dddddddd-0000-0000-0000-000000000001', 'Grandpa');
select is(public.delete_my_account()->>'archived_groups', '1', 'Dave''s cleanup archives his group');
reset role;
select isnt((select archived_at from public.groups where id = 'dddddddd-0000-0000-0000-000000000001'), null,
            'a group with nobody left who has an account is archived, not left ownerless');

-- Step 2 (what the Auth admin API does): deleting the auth users cascades cleanly
select lives_ok($$ delete from auth.users where id in ('11111111-1111-1111-1111-111111111111',
                                                       '44444444-4444-4444-4444-444444444444') $$,
  'deleting the auth users afterwards works (created_by etc. become null)');
select is((select created_by from public.expenses where id = 'eeeeeeee-0000-0000-0000-000000000001'), null,
          'the expense stays, with created_by cleared');

select * from finish();
rollback;
