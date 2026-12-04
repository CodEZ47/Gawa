-- supabase/tests/direct_writes_test.sql: a group MEMBER can't write the RPC-only tables directly,
-- and the definer RPCs do their own membership and amount checks (D21).
begin;
create extension if not exists pgtap with schema extensions;
select plan(25);

insert into auth.users (id, email, aud, role) values
  ('11111111-1111-1111-1111-111111111111', 'alice@test.local', 'authenticated', 'authenticated'),
  ('22222222-2222-2222-2222-222222222222', 'bob@test.local',   'authenticated', 'authenticated');

set local role authenticated;

-- Bob: his own group, so he has a member id outside Alice's group
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select public.create_group('bbbbbbbb-0000-0000-0000-000000000001', 'Bob''s', '#482319', 'RWF', 'Bob');
create temp table ids on commit drop as
  select (select id from public.group_members where user_id = auth.uid()) as bob_member;

-- Alice: group, a placeholder, and one expense through the RPC (she paid 3,000; split 1,500 / 1,500)
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select public.create_group('aaaaaaaa-0000-0000-0000-000000000001', 'Flat', '#B3522E', 'RWF', 'Alice');
insert into public.group_members (id, group_id, display_name)
  values ('cccccccc-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'Grandma');
select is((public.save_expense(jsonb_build_object(
    'id','eeeeeeee-0000-0000-0000-000000000001','group_id','aaaaaaaa-0000-0000-0000-000000000001',
    'title','Food','amount_minor',3000,'currency','RWF','category_key','food','spent_at',now(),'split_method','equal',
    'payers', jsonb_build_array(jsonb_build_object('member_id',(select id from public.group_members where user_id = auth.uid()),'paid_minor',3000)),
    'shares', jsonb_build_array(
      jsonb_build_object('member_id',(select id from public.group_members where user_id = auth.uid()),'owed_minor',1500),
      jsonb_build_object('member_id','cccccccc-0000-0000-0000-000000000001','owed_minor',1500))),
  null, gen_random_uuid()))->>'status', 'ok', 'a member saves an expense through the RPC');

-- 1. Direct writes by the member are refused (no privilege: 42501), for every RPC-only table
select throws_ok($$ insert into public.expenses (id, group_id, title, amount_minor, currency, spent_at, split_method, created_by)
  values (gen_random_uuid(), 'aaaaaaaa-0000-0000-0000-000000000001', 'x', 1, 'RWF', now(), 'equal', auth.uid()) $$,
  '42501', null, 'member: direct INSERT on expenses fails');
select throws_ok($$ update public.expenses set title = 'y' where id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct UPDATE on expenses fails');
select throws_ok($$ delete from public.expenses where id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct DELETE on expenses fails');

select throws_ok($$ insert into public.expense_payers (expense_id, group_id, member_id, paid_minor)
  values ('eeeeeeee-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000001', 1) $$,
  '42501', null, 'member: direct INSERT on expense_payers fails');
select throws_ok($$ update public.expense_payers set paid_minor = 1 where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct UPDATE on expense_payers fails');
select throws_ok($$ delete from public.expense_payers where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct DELETE on expense_payers fails');

select throws_ok($$ insert into public.expense_shares (expense_id, group_id, member_id, owed_minor)
  values ('eeeeeeee-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000001', 1) $$,
  '42501', null, 'member: direct INSERT on expense_shares fails');
select throws_ok($$ update public.expense_shares set owed_minor = 1 where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct UPDATE on expense_shares fails');
select throws_ok($$ delete from public.expense_shares where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct DELETE on expense_shares fails');

select throws_ok($$ insert into public.expense_items (id, expense_id, group_id, position, name, amount_minor)
  values (gen_random_uuid(), 'eeeeeeee-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 0, 'x', 1) $$,
  '42501', null, 'member: direct INSERT on expense_items fails');
select throws_ok($$ update public.expense_items set name = 'y' where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct UPDATE on expense_items fails');
select throws_ok($$ delete from public.expense_items where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct DELETE on expense_items fails');

select throws_ok($$ insert into public.expense_item_shares (item_id, expense_id, group_id, member_id, weight)
  values (gen_random_uuid(), 'eeeeeeee-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000001', 1) $$,
  '42501', null, 'member: direct INSERT on expense_item_shares fails');
select throws_ok($$ update public.expense_item_shares set weight = 2 where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct UPDATE on expense_item_shares fails');
select throws_ok($$ delete from public.expense_item_shares where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct DELETE on expense_item_shares fails');

select throws_ok($$ insert into public.settlements (id, group_id, kind, from_member_id, to_member_id, amount_minor, currency, settled_at, created_by)
  values (gen_random_uuid(), 'aaaaaaaa-0000-0000-0000-000000000001', 'forgiveness', 'cccccccc-0000-0000-0000-000000000001',
          (select id from public.group_members where user_id = auth.uid() and group_id = 'aaaaaaaa-0000-0000-0000-000000000001'),
          999999, 'RWF', now(), auth.uid()) $$,
  '42501', null, 'member: direct INSERT on settlements fails (would skip the amount check)');
select throws_ok($$ update public.settlements set amount_minor = 1 $$,
  '42501', null, 'member: direct UPDATE on settlements fails');
select throws_ok($$ delete from public.settlements $$,
  '42501', null, 'member: direct DELETE on settlements fails');

select throws_ok($$ insert into public.expense_revisions (expense_id, group_id, version, snapshot)
  values ('eeeeeeee-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 1, '{"note":"x"}') $$,
  '42501', null, 'member: direct INSERT on expense_revisions fails (no client-built snapshot JSON)');
select throws_ok($$ insert into public.activity (group_id, kind) values ('aaaaaaaa-0000-0000-0000-000000000001', 'expense.created') $$,
  '42501', null, 'member: direct INSERT on activity fails');

-- 2. The definer RPCs check membership, foreign member ids and amounts themselves
select throws_ok($$ select public.save_expense(jsonb_build_object(
    'id','eeeeeeee-0000-0000-0000-000000000002','group_id','aaaaaaaa-0000-0000-0000-000000000001',
    'title','x','amount_minor',100,'currency','RWF','category_key','food','spent_at',now(),'split_method','exact',
    'payers', jsonb_build_array(jsonb_build_object('member_id',(select bob_member from ids),'paid_minor',100)),
    'shares', jsonb_build_array(jsonb_build_object('member_id',(select bob_member from ids),'owed_minor',100))),
  null, gen_random_uuid()) $$,
  '23503', null, 'save_expense rejects a member id from another group');
select throws_ok($$ select public.save_settlement(jsonb_build_object(
    'id','dddddddd-0000-0000-0000-000000000001','group_id','aaaaaaaa-0000-0000-0000-000000000001','kind','forgiveness',
    'from_member_id','cccccccc-0000-0000-0000-000000000001',
    'to_member_id',(select id from public.group_members where user_id = auth.uid() and group_id = 'aaaaaaaa-0000-0000-0000-000000000001'),
    'amount_minor',2000,'currency','RWF','settled_at',now()), null, gen_random_uuid()) $$,
  '23514', null, 'save_settlement rejects forgiving more than the debt (owed 1,500)');

-- Bob is not a member of Alice's group
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select throws_ok($$ select public.save_expense(jsonb_build_object(
    'id','eeeeeeee-0000-0000-0000-000000000001','group_id','aaaaaaaa-0000-0000-0000-000000000001',
    'title','hijack','amount_minor',3000,'currency','RWF','category_key','food','spent_at',now(),'split_method','equal',
    'payers','[]'::jsonb,'shares','[]'::jsonb), 1, gen_random_uuid()) $$,
  '42501', null, 'non-member: save_expense on another group''s expense fails');
select throws_ok($$ select public.save_expense(jsonb_build_object(
    'id','eeeeeeee-0000-0000-0000-000000000001','group_id','bbbbbbbb-0000-0000-0000-000000000001',
    'title','move','amount_minor',3000,'currency','RWF','category_key','food','spent_at',now(),'split_method','equal',
    'payers','[]'::jsonb,'shares','[]'::jsonb), 1, gen_random_uuid()) $$,
  '42501', null, 'an expense can''t be moved into a group the caller controls');

select * from finish();
rollback;
