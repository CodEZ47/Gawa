-- supabase/tests/itemized_test.sql: the server computes itemized shares itself (§4.7, D23/D24).
begin;
create extension if not exists pgtap with schema extensions;
select plan(7);

insert into auth.users (id, email, aud, role) values
  ('11111111-1111-1111-1111-111111111111', 'alice@test.local', 'authenticated', 'authenticated');
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select public.create_group('aaaaaaaa-0000-0000-0000-000000000001', 'Flat', '#B3522E', 'RWF', 'Alice');
insert into public.group_members (id, group_id, display_name) values
  ('bbbbbbbb-0000-0000-0000-000000000002', 'aaaaaaaa-0000-0000-0000-000000000001', 'Bob'),
  ('cccccccc-0000-0000-0000-000000000003', 'aaaaaaaa-0000-0000-0000-000000000001', 'Carol');

-- helper: Alice's member id, and a payload builder for "Alice paid; items + 10% tax on the shared part"
create temp table me on commit drop as
  select id from public.group_members where user_id = auth.uid();
create or replace function pg_temp.bill(p_shares jsonb, p_items jsonb, p_amount bigint) returns jsonb
language sql as $$
  select jsonb_build_object(
    'id','eeeeeeee-0000-0000-0000-000000000001','group_id','aaaaaaaa-0000-0000-0000-000000000001',
    'title','Dinner','amount_minor',p_amount,'currency','RWF','category_key','food','spent_at',now(),
    'split_method','itemized',
    'payers', jsonb_build_array(jsonb_build_object('member_id',(select id from me),'paid_minor',p_amount)),
    'shares', p_shares, 'items', p_items)
$$;

-- shared part of the 30,000 example: 24,000 of items for 3 people + 2,400 tax by subtotal
create temp table good on commit drop as select
  jsonb_build_array(
    jsonb_build_object('id','11110000-0000-0000-0000-000000000001','position',0,'name','Brochettes','amount_minor',15000,
      'shares', jsonb_build_array(jsonb_build_object('member_id',(select id from me)),
                                  jsonb_build_object('member_id','bbbbbbbb-0000-0000-0000-000000000002'),
                                  jsonb_build_object('member_id','cccccccc-0000-0000-0000-000000000003'))),
    jsonb_build_object('id','11110000-0000-0000-0000-000000000002','position',1,'name','Wine','amount_minor',9000,
      'shares', jsonb_build_array(jsonb_build_object('member_id',(select id from me)),
                                  jsonb_build_object('member_id','bbbbbbbb-0000-0000-0000-000000000002'),
                                  jsonb_build_object('member_id','cccccccc-0000-0000-0000-000000000003'))),
    jsonb_build_object('id','11110000-0000-0000-0000-000000000003','position',2,'kind','tax','split','proportional',
      'name','Tax','amount_minor',2400,
      'shares', jsonb_build_array(jsonb_build_object('member_id',(select id from me)),
                                  jsonb_build_object('member_id','bbbbbbbb-0000-0000-0000-000000000002'),
                                  jsonb_build_object('member_id','cccccccc-0000-0000-0000-000000000003')))
  ) as items,
  jsonb_build_array(
    jsonb_build_object('member_id',(select id from me),'owed_minor',8800),
    jsonb_build_object('member_id','bbbbbbbb-0000-0000-0000-000000000002','owed_minor',8800),
    jsonb_build_object('member_id','cccccccc-0000-0000-0000-000000000003','owed_minor',8800)) as shares;

-- 1. a correct itemized expense is accepted
select is((public.save_expense(pg_temp.bill((select shares from good), (select items from good), 26400),
           null, gen_random_uuid()))->>'status', 'ok', 'itemized expense with tax is accepted');

-- 2. item totals add up: item shares = item amounts, member totals = expense amount
select is_empty($$ select i.id from public.expense_items i
                   join public.expense_item_shares s on s.item_id = i.id
                   where i.expense_id = 'eeeeeeee-0000-0000-0000-000000000001'
                   group by i.id, i.amount_minor having sum(s.owed_minor) <> i.amount_minor $$,
  'every line''s participant amounts add up to the line amount');
select is((select sum(owed_minor) from public.expense_shares where expense_id = 'eeeeeeee-0000-0000-0000-000000000001'),
  26400::numeric, 'member totals add up to the expense amount');
select results_eq($$ select owed_minor from public.expense_shares
                     where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' order by member_id $$,
  $$ values (8800::bigint), (8800::bigint), (8800::bigint) $$,
  'server-computed shares: 5,000 + 3,000 + 800 tax each');

-- 3. client shares that don't match the server's computation are rejected
select throws_ok($$ select public.save_expense(pg_temp.bill(
    jsonb_build_array(
      jsonb_build_object('member_id',(select id from me),'owed_minor',8801),
      jsonb_build_object('member_id','bbbbbbbb-0000-0000-0000-000000000002','owed_minor',8800),
      jsonb_build_object('member_id','cccccccc-0000-0000-0000-000000000003','owed_minor',8799)),
    (select items from good), 26400), 1, gen_random_uuid()) $$,
  '22023', null, 'shares that differ from the server''s own computation are rejected');

-- 4. an item with only me as participant, when I'm the only payer, is rejected (must stay on the phone)
select throws_ok($$ select public.save_expense(pg_temp.bill(
    jsonb_build_array(jsonb_build_object('member_id',(select id from me),'owed_minor',6000)),
    jsonb_build_array(jsonb_build_object('id','11110000-0000-0000-0000-000000000009','position',0,'name','Salad',
      'amount_minor',6000,'shares', jsonb_build_array(jsonb_build_object('member_id',(select id from me))))),
    6000), 1, gen_random_uuid()) $$,
  '22023', null, 'a personal-only item (only me, paid by me) is never accepted');

-- 5. a "note" hidden inside an item is rejected by the nested allowlist
select throws_ok($$ select public.save_expense(pg_temp.bill((select shares from good),
    jsonb_set((select items from good), '{0,note}', '"x"'), 26400), 1, gen_random_uuid()) $$,
  '22023', null, 'unknown keys inside items are rejected');

select * from finish();
rollback;
