-- supabase/tests/expense_rpcs_test.sql: save_expense validation, retries, conflicts,
-- revisions, delete / restore / revert (docs/supabase-design.md §4.4, §4.6, §4.7, D21).
begin;
create extension if not exists pgtap with schema extensions;
select plan(30);

insert into auth.users (id, email, aud, role) values
  ('11111111-1111-1111-1111-111111111111', 'alice@test.local', 'authenticated', 'authenticated'),
  ('22222222-2222-2222-2222-222222222222', 'bob@test.local',   'authenticated', 'authenticated'),
  ('33333333-3333-3333-3333-333333333333', 'carol@test.local', 'authenticated', 'authenticated'),
  ('44444444-4444-4444-4444-444444444444', 'dave@test.local',  'authenticated', 'authenticated');

create function pg_temp.login(p_uid uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', p_uid, 'role', 'authenticated')::text, true);
$$;
create function pg_temp.mid(p_name text) returns uuid language sql security definer as $$
  select id from public.group_members where display_name = p_name
$$;
create function pg_temp.sh(p_name text, p_owed bigint) returns jsonb language sql as $$
  select jsonb_build_object('member_id', pg_temp.mid(p_name), 'owed_minor', p_owed)
$$;
-- Alice pays p_amount, split as given
create function pg_temp.exp(p_id uuid, p_title text, p_amount bigint, p_method text, p_shares jsonb) returns jsonb language sql as $$
  select jsonb_build_object(
    'id', p_id, 'group_id', 'aaaaaaaa-0000-0000-0000-000000000001', 'title', p_title, 'amount_minor', p_amount,
    'currency', 'RWF', 'category_key', 'food', 'spent_at', '2026-12-01T12:00:00Z', 'split_method', p_method,
    'payers', jsonb_build_array(jsonb_build_object('member_id', pg_temp.mid('Alice'), 'paid_minor', p_amount)),
    'shares', p_shares)
$$;
create function pg_temp.ab(p_a bigint, p_b bigint) returns jsonb language sql as $$
  select jsonb_build_array(pg_temp.sh('Alice', p_a), pg_temp.sh('Bob', p_b))
$$;
create temp table t (k text primary key, v text);
grant all on t to authenticated;

set local role authenticated;
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select public.create_group('aaaaaaaa-0000-0000-0000-000000000001', 'Flat', '#B3522E', 'RWF', 'Alice');
insert into t select 'code', public.create_invite('aaaaaaaa-0000-0000-0000-000000000001')->>'code';
select pg_temp.login('22222222-2222-2222-2222-222222222222');
select public.accept_invite((select v from t where k = 'code'), 'Bob');
select pg_temp.login('33333333-3333-3333-3333-333333333333');
select public.accept_invite((select v from t where k = 'code'), 'Carol');
select public.leave_group('aaaaaaaa-0000-0000-0000-000000000001');            -- Carol: a former member

-- 1. Validation
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select throws_ok($$ select public.save_expense(pg_temp.exp(gen_random_uuid(), 'x', 3000, 'equal', pg_temp.ab(1500, 1500))
                                               || '{"note":"x"}', null, gen_random_uuid()) $$,
  '22023', null, 'a note field is rejected');
select throws_ok($$ select public.save_expense(jsonb_set(pg_temp.exp(gen_random_uuid(), 'x', 3000, 'equal', pg_temp.ab(1500, 1500)),
                                                         '{payers,0,note}', '"x"'), null, gen_random_uuid()) $$,
  '22023', null, 'a note hidden inside a payer is rejected');
select throws_ok($$ select public.save_expense(pg_temp.exp(gen_random_uuid(), 'x', 3000, 'exact', pg_temp.ab(1000, 1000)), null, gen_random_uuid()) $$,
  '23514', null, 'exact shares that don''t add up to the amount are rejected');
select throws_ok($$ select public.save_expense(jsonb_set(pg_temp.exp(gen_random_uuid(), 'x', 3000, 'equal', pg_temp.ab(1500, 1500)),
                                                         '{payers,0,paid_minor}', '2000'), null, gen_random_uuid()) $$,
  '23514', null, 'payers that don''t add up to the amount are rejected');
select throws_ok($$ select public.save_expense(jsonb_set(pg_temp.exp(gen_random_uuid(), 'x', 3000, 'equal', pg_temp.ab(1500, 1500)),
                                                         '{currency}', '"USD"'), null, gen_random_uuid()) $$,
  '23514', null, 'a currency other than the group''s is rejected');
select throws_ok($$ select public.save_expense(jsonb_set(pg_temp.exp(gen_random_uuid(), 'x', 3000, 'equal', pg_temp.ab(1500, 1500)),
                                                         '{category_key}', '"groceries"'), null, gen_random_uuid()) $$,
  '23514', null, 'an unknown category key is rejected');
select throws_ok($$ select public.save_expense(pg_temp.exp(gen_random_uuid(), 'x', 3000, 'equal', pg_temp.ab(2000, 1000)), null, gen_random_uuid()) $$,
  '22023', null, 'an "equal" split that isn''t the server''s equal split is rejected');
select throws_ok($$ select public.save_expense(pg_temp.exp(gen_random_uuid(), 'x', 3000, 'percent',
                      jsonb_build_array(pg_temp.sh('Alice', 1500) || '{"share_input":40}', pg_temp.sh('Bob', 1500) || '{"share_input":40}')),
                      null, gen_random_uuid()) $$,
  '22023', null, 'percentages that don''t add up to 100 are rejected');
select is(public.save_expense(pg_temp.exp('eeeeeeee-0000-0000-0000-000000000009', 'Portions', 1000, 'shares',
            jsonb_build_array(pg_temp.sh('Alice', 667) || '{"share_input":2}', pg_temp.sh('Bob', 333) || '{"share_input":1}')),
            null, gen_random_uuid())->>'status', 'ok', 'a "shares" split matching the server''s computation is accepted');
select throws_ok($$ select public.save_expense(pg_temp.exp(gen_random_uuid(), 'x', 3000, 'equal', pg_temp.ab(1500, 1500))
                      || jsonb_build_object('items', jsonb_build_array(jsonb_build_object('id', gen_random_uuid(), 'name', 'x',
                           'amount_minor', 3000, 'shares', jsonb_build_array(jsonb_build_object('member_id', pg_temp.mid('Bob')))))),
                      null, gen_random_uuid()) $$,
  '22023', null, 'items are only accepted with split_method itemized');

-- 2. Create, idempotent retry, edit, conflict, revisions
insert into t values ('m1', gen_random_uuid()::text);
select is(public.save_expense(pg_temp.exp('eeeeeeee-0000-0000-0000-000000000001', 'Lunch', 3000, 'equal', pg_temp.ab(1500, 1500)),
            null, (select v::uuid from t where k = 'm1'))->>'version', '1', 'create → version 1');
select is(public.save_expense(pg_temp.exp('eeeeeeee-0000-0000-0000-000000000001', 'Lunch', 3000, 'equal', pg_temp.ab(1500, 1500)),
            null, (select v::uuid from t where k = 'm1'))->>'status', 'ok', 'a retry with the same mutation id is a no-op');
select is(public.save_expense(pg_temp.exp('eeeeeeee-0000-0000-0000-000000000001', 'Dinner', 3000, 'equal', pg_temp.ab(1500, 1500)),
            1, gen_random_uuid())->>'version', '2', 'an edit with the current base version → version 2');
select is(public.save_expense(pg_temp.exp('eeeeeeee-0000-0000-0000-000000000001', 'Stale', 3000, 'equal', pg_temp.ab(1500, 1500)),
            1, gen_random_uuid())->>'status', 'conflict', 'an edit based on an old version is a conflict');
select is((select title from public.expenses where id = 'eeeeeeee-0000-0000-0000-000000000001'), 'Dinner',
          'the conflicting edit changed nothing');
select results_eq($$ select version, snapshot->>'title' from public.expense_revisions
                     where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' order by id $$,
  $$ values (1::bigint, 'Lunch'::text) $$, 'the edit saved the previous version as a revision');

-- 3. Delete, restore, revert
select is(public.delete_expense('eeeeeeee-0000-0000-0000-000000000001', 2, gen_random_uuid())->>'version', '3', 'delete → version 3');
select isnt((select deleted_at from public.expenses where id = 'eeeeeeee-0000-0000-0000-000000000001'), null, 'soft-deleted');
select throws_ok($$ select public.save_expense(pg_temp.exp('eeeeeeee-0000-0000-0000-000000000001', 'x', 3000, 'equal', pg_temp.ab(1500, 1500)),
                      3, gen_random_uuid()) $$,
  '22023', null, 'a deleted expense must be restored before it''s edited');
select is(public.restore_expense('eeeeeeee-0000-0000-0000-000000000001', 3, gen_random_uuid())->>'version', '4', 'restore → version 4');
select is(public.revert_expense('eeeeeeee-0000-0000-0000-000000000001',
            (select min(id) from public.expense_revisions where expense_id = 'eeeeeeee-0000-0000-0000-000000000001'),
            4, gen_random_uuid())->>'version', '5', 'revert to the first revision → a new version 5');
select is((select title from public.expenses where id = 'eeeeeeee-0000-0000-0000-000000000001'), 'Lunch',
          'the reverted expense has the old title again');
select results_eq($$ select kind from public.activity where entity_id = 'eeeeeeee-0000-0000-0000-000000000001' order by id $$,
  $$ values ('expense.created'), ('expense.updated'), ('expense.deleted'), ('expense.restored'), ('expense.reverted') $$,
  'every step is in the activity feed, in order');

-- 4. Non-members and former members can't use the expense RPCs
select pg_temp.login('44444444-4444-4444-4444-444444444444');
select throws_ok($$ select public.delete_expense('eeeeeeee-0000-0000-0000-000000000001', 5, gen_random_uuid()) $$,
  '42501', null, 'non-member: delete_expense fails');
select throws_ok($$ select public.restore_expense('eeeeeeee-0000-0000-0000-000000000001', 5, gen_random_uuid()) $$,
  '42501', null, 'non-member: restore_expense fails');
select throws_ok($$ select public.revert_expense('eeeeeeee-0000-0000-0000-000000000001', 1, 5, gen_random_uuid()) $$,
  '42501', null, 'non-member: revert_expense fails');
select pg_temp.login('33333333-3333-3333-3333-333333333333');
select throws_ok($$ select public.delete_expense('eeeeeeee-0000-0000-0000-000000000001', 5, gen_random_uuid()) $$,
  '42501', null, 'former member: delete_expense fails');
select throws_ok($$ select public.restore_expense('eeeeeeee-0000-0000-0000-000000000001', 5, gen_random_uuid()) $$,
  '42501', null, 'former member: restore_expense fails');
select throws_ok($$ select public.revert_expense('eeeeeeee-0000-0000-0000-000000000001', 1, 5, gen_random_uuid()) $$,
  '42501', null, 'former member: revert_expense fails');
select is_empty($$ select id from public.expense_revisions where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  'a former member who wasn''t part of it can''t read its revisions');

select * from finish();
rollback;
