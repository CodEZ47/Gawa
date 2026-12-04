-- supabase/tests/rls_groups_test.sql
begin;
create extension if not exists pgtap with schema extensions;
select plan(7);

insert into auth.users (id, email, aud, role) values
  ('11111111-1111-1111-1111-111111111111', 'alice@test.local', 'authenticated', 'authenticated'),
  ('22222222-2222-2222-2222-222222222222', 'bob@test.local',   'authenticated', 'authenticated');

set local role authenticated;

-- Alice: group, expense
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select lives_ok($$ select public.create_group('aaaaaaaa-0000-0000-0000-000000000001', 'Flat', '#B3522E', 'RWF', 'Alice') $$,
  'Alice creates a group');
select is((public.save_expense(
  jsonb_build_object(
    'id','eeeeeeee-0000-0000-0000-000000000001','group_id','aaaaaaaa-0000-0000-0000-000000000001',
    'title','Rent','amount_minor',300000,'currency','RWF','category_key','rent','spent_at', now(),'split_method','exact',
    'payers', jsonb_build_array(jsonb_build_object('member_id',(select id from public.group_members where user_id = auth.uid()),'paid_minor',300000)),
    'shares', jsonb_build_array(jsonb_build_object('member_id',(select id from public.group_members where user_id = auth.uid()),'owed_minor',300000))),
  null, gen_random_uuid()))->>'status', 'ok', 'Alice adds an expense');

-- Bob: not a member
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select is_empty($$ select * from public.groups   where id = 'aaaaaaaa-0000-0000-0000-000000000001' $$,
  'non-member cannot read the group');
select is_empty($$ select * from public.expenses where group_id = 'aaaaaaaa-0000-0000-0000-000000000001' $$,
  'non-member cannot read its expenses');
select is_empty($$ select * from public.group_member_balances where group_id = 'aaaaaaaa-0000-0000-0000-000000000001' $$,
  'balances view does not leak to non-members');
select throws_ok($$ insert into public.expenses (id, group_id, title, amount_minor, currency, spent_at, split_method, created_by)
                    values (gen_random_uuid(), 'aaaaaaaa-0000-0000-0000-000000000001', 'x', 1, 'RWF', now(), 'equal', auth.uid()) $$,
  '42501', null, 'non-member cannot insert an expense');

reset role;
select is_empty($$ select table_name, column_name from information_schema.columns
                   where table_schema = 'public' and column_name ~* '(note|sms|body|raw|message)' $$,
  'no note / SMS columns exist on the server');

select * from finish();
rollback;
