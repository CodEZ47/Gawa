-- supabase/tests/settlements_test.sql: who may record payments and forgiveness, the
-- "no more than the debt" check, and edits/deletes (docs/supabase-design.md §4.4, §5.4, D19).
begin;
create extension if not exists pgtap with schema extensions;
select plan(18);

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
create function pg_temp.exp(p_id uuid, p_amount bigint, p_payer text, p_shares jsonb) returns jsonb language sql as $$
  select jsonb_build_object(
    'id', p_id, 'group_id', 'aaaaaaaa-0000-0000-0000-000000000001', 'title', 'Expense', 'amount_minor', p_amount,
    'currency', 'RWF', 'category_key', 'food', 'spent_at', now(), 'split_method', 'equal',
    'payers', jsonb_build_array(jsonb_build_object('member_id', pg_temp.mid(p_payer), 'paid_minor', p_amount)),
    'shares', p_shares)
$$;
-- a settlement payload (method only for payments)
create function pg_temp.st(p_id uuid, p_kind text, p_from text, p_to text, p_amount bigint) returns jsonb language sql as $$
  select jsonb_strip_nulls(jsonb_build_object(
    'id', p_id, 'group_id', 'aaaaaaaa-0000-0000-0000-000000000001', 'kind', p_kind,
    'from_member_id', pg_temp.mid(p_from), 'to_member_id', pg_temp.mid(p_to), 'amount_minor', p_amount,
    'currency', 'RWF', 'settled_at', now(), 'method', case when p_kind = 'payment' then 'cash' end))
$$;
create temp table codes (code text);
grant all on codes to authenticated;

set local role authenticated;

-- Alice (owner), Bob and Carol (members), Grandma (placeholder, no account)
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select public.create_group('aaaaaaaa-0000-0000-0000-000000000001', 'Flat', '#B3522E', 'RWF', 'Alice');
insert into codes select public.create_invite('aaaaaaaa-0000-0000-0000-000000000001')->>'code';
insert into public.group_members (id, group_id, display_name)
  values ('99999999-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'Grandma');
select pg_temp.login('22222222-2222-2222-2222-222222222222');
select public.accept_invite((select code from codes), 'Bob');
select pg_temp.login('33333333-3333-3333-3333-333333333333');
select public.accept_invite((select code from codes), 'Carol');

-- E1: Alice paid 3,000 for Alice, Bob, Grandma (1,000 each).
-- E2: Grandma paid 600 for Grandma and Carol (300 each), recorded by Alice.
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select public.save_expense(pg_temp.exp('eeeeeeee-0000-0000-0000-000000000001', 3000, 'Alice',
  jsonb_build_array(pg_temp.sh('Alice', 1000), pg_temp.sh('Bob', 1000), pg_temp.sh('Grandma', 1000))), null, gen_random_uuid());
select public.save_expense(pg_temp.exp('eeeeeeee-0000-0000-0000-000000000002', 600, 'Grandma',
  jsonb_build_array(pg_temp.sh('Grandma', 300), pg_temp.sh('Carol', 300))), null, gen_random_uuid());

-- Payments
select pg_temp.login('33333333-3333-3333-3333-333333333333');
select throws_ok($$ select public.save_settlement(pg_temp.st(gen_random_uuid(), 'payment', 'Bob', 'Alice', 500), null, gen_random_uuid()) $$,
  '42501', null, 'a member who neither paid nor received can''t record a payment');
select pg_temp.login('22222222-2222-2222-2222-222222222222');
select is(public.save_settlement(pg_temp.st('dddddddd-0000-0000-0000-000000000001', 'payment', 'Bob', 'Alice', 500),
            null, gen_random_uuid())->>'status', 'ok', 'the payer records a payment');
select throws_ok($$ select public.save_settlement(pg_temp.st(gen_random_uuid(), 'payment', 'Bob', 'Alice', 600), null, gen_random_uuid()) $$,
  '23514', null, 'a payment can''t exceed what is still owed (500)');

-- Forgiveness: only the creditor, or the owner/an admin for a placeholder creditor
select throws_ok($$ select public.save_settlement(pg_temp.st(gen_random_uuid(), 'forgiveness', 'Bob', 'Alice', 100), null, gen_random_uuid()) $$,
  '42501', null, 'the debtor can''t forgive his own debt');
select throws_ok($$ select public.save_settlement(pg_temp.st(gen_random_uuid(), 'forgiveness', 'Carol', 'Grandma', 100), null, gen_random_uuid()) $$,
  '42501', null, 'a plain member can''t forgive on behalf of a placeholder');
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select is(public.save_settlement(pg_temp.st('dddddddd-0000-0000-0000-000000000002', 'forgiveness', 'Bob', 'Alice', 200),
            null, gen_random_uuid())->>'status', 'ok', 'the creditor forgives part of a debt');
select is(public.save_settlement(pg_temp.st('dddddddd-0000-0000-0000-000000000003', 'forgiveness', 'Carol', 'Grandma', 300),
            null, gen_random_uuid())->>'status', 'ok', 'the owner forgives on behalf of a placeholder creditor');
select throws_ok($$ select public.save_settlement(pg_temp.st(gen_random_uuid(), 'forgiveness', 'Grandma', 'Bob', 100), null, gen_random_uuid()) $$,
  '42501', null, 'an admin can''t forgive on behalf of a member who has an account');
select throws_ok($$ select public.save_settlement(pg_temp.st(gen_random_uuid(), 'forgiveness', 'Grandma', 'Alice', 1500), null, gen_random_uuid()) $$,
  '23514', null, 'forgiveness can''t exceed the debt (Grandma owes Alice 1,000)');
select throws_ok($$ select public.save_settlement(jsonb_set(pg_temp.st(gen_random_uuid(), 'forgiveness', 'Grandma', 'Alice', 100),
                                                            '{method}', '"cash"'), null, gen_random_uuid()) $$,
  '23514', null, 'a forgiveness has no payment method');
select throws_ok($$ select public.save_settlement(pg_temp.st(gen_random_uuid(), 'payment', 'Bob', 'Alice', 1) || '{"note":"x"}', null, gen_random_uuid()) $$,
  '22023', null, 'save_settlement rejects a note field');

-- the on-behalf-of forgiveness is logged with the placeholder's name, actor = Alice (D19)
reset role;
select is((select summary->>'on_behalf_of' from public.activity
            where entity_id = 'dddddddd-0000-0000-0000-000000000003' and kind = 'settlement.forgiven'),
          'Grandma', 'activity records "on behalf of" the placeholder');
select is((select actor_id from public.activity where entity_id = 'dddddddd-0000-0000-0000-000000000003'),
          '11111111-1111-1111-1111-111111111111'::uuid, 'the forgiving admin is the actor');
set local role authenticated;

-- Edits and deletes: the creator or an admin
select pg_temp.login('33333333-3333-3333-3333-333333333333');
select throws_ok($$ select public.save_settlement(pg_temp.st('dddddddd-0000-0000-0000-000000000001', 'payment', 'Bob', 'Alice', 400), 1, gen_random_uuid()) $$,
  '42501', null, 'someone else can''t edit Bob''s payment');
select pg_temp.login('22222222-2222-2222-2222-222222222222');
select throws_ok($$ select public.delete_settlement('dddddddd-0000-0000-0000-000000000002', 1, gen_random_uuid()) $$,
  '42501', null, 'Bob can''t delete the forgiveness Alice recorded');
select is(public.delete_settlement('dddddddd-0000-0000-0000-000000000001', 1, gen_random_uuid())->>'status',
  'ok', 'Bob deletes his own payment');

-- Non-members can do nothing
select pg_temp.login('44444444-4444-4444-4444-444444444444');
select throws_ok($$ select public.save_settlement(pg_temp.st(gen_random_uuid(), 'payment', 'Bob', 'Alice', 1), null, gen_random_uuid()) $$,
  '42501', null, 'a non-member can''t record a settlement');
select throws_ok($$ select public.delete_settlement('dddddddd-0000-0000-0000-000000000002', 1, gen_random_uuid()) $$,
  '42501', null, 'a non-member can''t delete a settlement');

select * from finish();
rollback;
