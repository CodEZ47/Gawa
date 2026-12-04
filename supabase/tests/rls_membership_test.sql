-- supabase/tests/rls_membership_test.sql: former members, column-level protections,
-- leave/remove/archive rules, archived groups, activity visibility and privacy
-- (docs/supabase-design.md §5.3, §5.4, §11.4).
begin;
create extension if not exists pgtap with schema extensions;
select plan(30);

insert into auth.users (id, email, aud, role) values
  ('11111111-1111-1111-1111-111111111111', 'alice@test.local', 'authenticated', 'authenticated'),
  ('22222222-2222-2222-2222-222222222222', 'bob@test.local',   'authenticated', 'authenticated'),
  ('33333333-3333-3333-3333-333333333333', 'carol@test.local', 'authenticated', 'authenticated'),
  ('44444444-4444-4444-4444-444444444444', 'dave@test.local',  'authenticated', 'authenticated');

-- helpers (created as postgres)
create function pg_temp.login(p_uid uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', p_uid, 'role', 'authenticated')::text, true);
$$;
create function pg_temp.mid(p_name text) returns uuid language sql security definer as $$
  select id from public.group_members where display_name = p_name
$$;
create function pg_temp.sh(p_name text, p_owed bigint) returns jsonb language sql as $$
  select jsonb_build_object('member_id', pg_temp.mid(p_name), 'owed_minor', p_owed)
$$;
create function pg_temp.exp(p_id uuid, p_amount bigint, p_payer text, p_shares jsonb) returns jsonb language sql as $$
  select jsonb_build_object(
    'id', p_id, 'group_id', 'aaaaaaaa-0000-0000-0000-000000000001', 'title', 'Expense', 'amount_minor', p_amount,
    'currency', 'RWF', 'category_key', 'food', 'spent_at', now(), 'split_method', 'equal',
    'payers', jsonb_build_array(jsonb_build_object('member_id', pg_temp.mid(p_payer), 'paid_minor', p_amount)),
    'shares', p_shares)
$$;
create function pg_temp.pay(p_from text, p_to text, p_amount bigint) returns jsonb language sql as $$
  select public.save_settlement(jsonb_build_object(
    'id', gen_random_uuid(), 'group_id', 'aaaaaaaa-0000-0000-0000-000000000001', 'kind', 'payment',
    'from_member_id', pg_temp.mid(p_from), 'to_member_id', pg_temp.mid(p_to), 'amount_minor', p_amount,
    'currency', 'RWF', 'settled_at', now(), 'method', 'cash'), null, gen_random_uuid())
$$;
create temp table codes (code text);
grant all on codes to authenticated;

set local role authenticated;

-- Alice creates the group and an invite; Bob and Carol join
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select public.create_group('aaaaaaaa-0000-0000-0000-000000000001', 'Flat', '#B3522E', 'RWF', 'Alice');
insert into codes select public.create_invite('aaaaaaaa-0000-0000-0000-000000000001')->>'code';
select pg_temp.login('22222222-2222-2222-2222-222222222222');
select is(public.accept_invite((select code from codes), 'Bob')->>'status', 'joined', 'Bob joins with the code');
select pg_temp.login('33333333-3333-3333-3333-333333333333');
select is(public.accept_invite((select code from codes), 'Carol')->>'status', 'joined', 'Carol joins with the code');

-- E1: Alice paid 3,000 for Alice + Bob. E2: Alice paid 2,000 for Alice + Carol.
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select is(public.save_expense(pg_temp.exp('eeeeeeee-0000-0000-0000-000000000001', 3000, 'Alice',
            jsonb_build_array(pg_temp.sh('Alice', 1500), pg_temp.sh('Bob', 1500))), null, gen_random_uuid())->>'status',
          'ok', 'E1 saved');
select is(public.save_expense(pg_temp.exp('eeeeeeee-0000-0000-0000-000000000002', 2000, 'Alice',
            jsonb_build_array(pg_temp.sh('Alice', 1000), pg_temp.sh('Carol', 1000))), null, gen_random_uuid())->>'status',
          'ok', 'E2 saved');

-- Leaving, removal and archiving are refused while a balance isn't 0
select pg_temp.login('22222222-2222-2222-2222-222222222222');
select throws_ok($$ select public.leave_group('aaaaaaaa-0000-0000-0000-000000000001') $$,
  '23514', null, 'Bob can''t leave while he owes 1,500');
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select throws_ok($$ select public.remove_member(pg_temp.mid('Bob')) $$,
  '23514', null, 'Bob can''t be removed while he owes 1,500');
select throws_ok($$ select public.archive_group('aaaaaaaa-0000-0000-0000-000000000001') $$,
  '23514', null, 'a group with open balances can''t be archived');

-- Column-level protections: role, status, user_id, archived_at only change through RPCs
select pg_temp.login('22222222-2222-2222-2222-222222222222');
select throws_ok($$ update public.group_members set role = 'admin' where user_id = auth.uid() $$,
  '42501', null, 'a member can''t change their own role');
select throws_ok($$ update public.group_members set status = 'active' where user_id = auth.uid() $$,
  '42501', null, 'a member can''t change their own status');
select throws_ok($$ update public.group_members set user_id = auth.uid() where display_name = 'Carol' $$,
  '42501', null, 'a member can''t take over another member row');
select is_empty($$ update public.groups set name = 'Mine' returning id $$,
  'a non-admin member can''t rename the group (RLS: no rows)');
select throws_ok($$ insert into public.group_members (id, group_id, display_name, role)
                    values (gen_random_uuid(), 'aaaaaaaa-0000-0000-0000-000000000001', 'Boss', 'admin') $$,
  '42501', null, 'a placeholder can''t be inserted with a role');
select lives_ok($$ insert into public.group_members (id, group_id, display_name)
                   values ('99999999-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'Grandma') $$,
  'any active member can add a placeholder');

select pg_temp.login('11111111-1111-1111-1111-111111111111');
select throws_ok($$ update public.groups set archived_at = now() $$,
  '42501', null, 'archived_at can''t be set directly, even by the owner');
select throws_ok($$ update public.groups set currency = 'USD' where id = 'aaaaaaaa-0000-0000-0000-000000000001' $$,
  '23514', null, 'the currency can''t change once the group has expenses');
select is((select name from public.groups where id = 'aaaaaaaa-0000-0000-0000-000000000001'), 'Flat',
  'the group name is unchanged');

-- Carol settles up and leaves; afterwards she sees only what she was part of
select pg_temp.login('33333333-3333-3333-3333-333333333333');
select is(pg_temp.pay('Carol', 'Alice', 1000)->>'status', 'ok', 'Carol pays Alice 1,000');
select is(public.leave_group('aaaaaaaa-0000-0000-0000-000000000001')->>'status', 'ok', 'Carol leaves once her balance is 0');
select results_eq($$ select id from public.expenses order by id $$,
  $$ values ('eeeeeeee-0000-0000-0000-000000000002'::uuid) $$,
  'a former member sees only the expenses she was part of');
select is((select count(*)::int from public.settlements), 1, 'a former member sees only her own settlements');
select throws_ok($$ select public.save_expense(pg_temp.exp('eeeeeeee-0000-0000-0000-000000000003', 100, 'Carol',
                      jsonb_build_array(pg_temp.sh('Carol', 100))), null, gen_random_uuid()) $$,
  '42501', null, 'a former member can''t add expenses');

-- activity after she left is hidden from her
reset role;
insert into public.activity (group_id, kind, created_at)
  values ('aaaaaaaa-0000-0000-0000-000000000001', 'expense.created', now() + interval '1 hour');
set local role authenticated;
select pg_temp.login('33333333-3333-3333-3333-333333333333');
select is_empty($$ select id from public.activity where created_at > now() $$,
  'a former member doesn''t see activity after she left');

-- Bob settles; the group can be archived, and then nothing can be written
select pg_temp.login('22222222-2222-2222-2222-222222222222');
select is(pg_temp.pay('Bob', 'Alice', 1500)->>'status', 'ok', 'Bob pays Alice 1,500');
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select is(public.archive_group('aaaaaaaa-0000-0000-0000-000000000001')->>'status', 'ok', 'archive once every balance is 0');
select throws_ok($$ select public.save_expense(pg_temp.exp('eeeeeeee-0000-0000-0000-000000000004', 100, 'Alice',
                      jsonb_build_array(pg_temp.sh('Alice', 100))), null, gen_random_uuid()) $$,
  '42501', null, 'an archived group rejects new expenses');
select throws_ok($$ insert into public.group_members (id, group_id, display_name)
                    values (gen_random_uuid(), 'aaaaaaaa-0000-0000-0000-000000000001', 'Late') $$,
  '42501', null, 'an archived group rejects new placeholders');
select is(public.unarchive_group('aaaaaaaa-0000-0000-0000-000000000001')->>'status', 'ok', 'unarchive');

-- Non-members see nothing
select pg_temp.login('44444444-4444-4444-4444-444444444444');
select is_empty($$ select id from public.group_members where group_id = 'aaaaaaaa-0000-0000-0000-000000000001' $$,
  'a non-member can''t see the member list');
select is_empty($$ select id from public.activity $$, 'a non-member can''t see the activity');

-- Activity summaries hold only allowlisted keys (§2.4)
reset role;
select is_empty($$ select a.kind, k from public.activity a, jsonb_object_keys(a.summary) k
                   where k not in ('title', 'amount_minor', 'currency', 'member', 'from', 'to', 'on_behalf_of', 'role') $$,
  'activity summaries contain only titles, amounts, currencies, display names and roles');

select * from finish();
rollback;
