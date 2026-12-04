-- supabase/tests/review_fixes_test.sql: one test (or more) per finding of the
-- independent security review that was fixed before the first db push.
begin;
create extension if not exists pgtap with schema extensions;
select plan(25);

insert into auth.users (id, email, aud, role) values
  ('11111111-1111-1111-1111-111111111111', 'alice@test.local', 'authenticated', 'authenticated'),
  ('22222222-2222-2222-2222-222222222222', 'bob@test.local',   'authenticated', 'authenticated'),
  ('33333333-3333-3333-3333-333333333333', 'carol@test.local', 'authenticated', 'authenticated'),
  ('44444444-4444-4444-4444-444444444444', 'dave@test.local',  'authenticated', 'authenticated'),
  ('55555555-5555-5555-5555-555555555555', 'eve@test.local',   'authenticated', 'authenticated'),
  ('66666666-6666-6666-6666-666666666666', 'frank@test.local', 'authenticated', 'authenticated');

create function pg_temp.login(p_uid uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', p_uid, 'role', 'authenticated')::text, true);
$$;
create function pg_temp.mid(p_name text) returns uuid language sql security definer as $$
  select id from public.group_members where display_name = p_name
$$;
create function pg_temp.sh(p_name text, p_owed bigint) returns jsonb language sql as $$
  select jsonb_build_object('member_id', pg_temp.mid(p_name), 'owed_minor', p_owed)
$$;
-- an expense in Flat paid in full by p_payer
create function pg_temp.exp(p_id uuid, p_amount bigint, p_payer text, p_method text, p_shares jsonb,
                            p_items jsonb default null) returns jsonb language sql as $$
  select jsonb_strip_nulls(jsonb_build_object(
    'id', p_id, 'group_id', 'aaaaaaaa-0000-0000-0000-000000000001', 'title', 'Expense', 'amount_minor', p_amount,
    'currency', 'RWF', 'category_key', 'food', 'spent_at', now(), 'split_method', p_method,
    'payers', jsonb_build_array(jsonb_build_object('member_id', pg_temp.mid(p_payer), 'paid_minor', p_amount)),
    'shares', p_shares, 'items', p_items))
$$;
create function pg_temp.st(p_kind text, p_from uuid, p_to uuid, p_amount bigint) returns jsonb language sql as $$
  select jsonb_strip_nulls(jsonb_build_object(
    'id', gen_random_uuid(), 'group_id', 'aaaaaaaa-0000-0000-0000-000000000001', 'kind', p_kind,
    'from_member_id', p_from, 'to_member_id', p_to, 'amount_minor', p_amount,
    'currency', 'RWF', 'settled_at', now(), 'method', case when p_kind = 'payment' then 'cash' end))
$$;
create temp table t (k text primary key, v text);
grant all on t to authenticated;
create function pg_temp.v(p_k text) returns text language sql as $$ select v from t where k = p_k $$;

set local role authenticated;

-- Setup: Alice (owner) with Bob, Carol, Dave and a placeholder Grandma
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select public.create_group('aaaaaaaa-0000-0000-0000-000000000001', 'Flat', '#B3522E', 'RWF', 'Alice');
insert into t select 'open', public.create_invite('aaaaaaaa-0000-0000-0000-000000000001')->>'code';
insert into public.group_members (id, group_id, display_name)
  values ('99999999-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'Grandma');
select pg_temp.login('22222222-2222-2222-2222-222222222222');
select public.accept_invite(pg_temp.v('open'), 'Bob');
insert into t select 'bob', public.create_invite('aaaaaaaa-0000-0000-0000-000000000001')->>'code';
select pg_temp.login('33333333-3333-3333-3333-333333333333');
select public.accept_invite(pg_temp.v('open'), 'Carol');
insert into t select 'carol', public.create_invite('aaaaaaaa-0000-0000-0000-000000000001')->>'code';
select pg_temp.login('44444444-4444-4444-4444-444444444444');
select public.accept_invite(pg_temp.v('open'), 'Dave');
insert into t select 'dave_member', pg_temp.mid('Dave')::text;

-- E1: Alice paid 2,000 for Alice + Carol. E3: Alice paid 600 for Alice + Dave.
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select public.save_expense(pg_temp.exp('eeeeeeee-0000-0000-0000-000000000001', 2000, 'Alice', 'equal',
  jsonb_build_array(pg_temp.sh('Alice', 1000), pg_temp.sh('Carol', 1000))), null, gen_random_uuid());
select public.save_expense(pg_temp.exp('eeeeeeee-0000-0000-0000-000000000003', 600, 'Alice', 'equal',
  jsonb_build_array(pg_temp.sh('Alice', 300), pg_temp.sh('Dave', 300))), null, gen_random_uuid());
-- Carol pays her 1,000 and leaves with a zero balance
select pg_temp.login('33333333-3333-3333-3333-333333333333');
select public.save_settlement(jsonb_set(pg_temp.st('payment', pg_temp.mid('Carol'), pg_temp.mid('Alice'), 1000),
                                        '{id}', '"dddddddd-0000-0000-0000-000000000001"'), null, gen_random_uuid());
select public.leave_group('aaaaaaaa-0000-0000-0000-000000000001');

-- Finding 1: nobody can give a former member a balance after they left
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select throws_ok($$ select public.save_expense(pg_temp.exp(gen_random_uuid(), 1000, 'Alice', 'equal',
                      jsonb_build_array(pg_temp.sh('Alice', 500), pg_temp.sh('Carol', 500))), null, gen_random_uuid()) $$,
  '22023', 'someone who has left the group can''t be added to an expense',
  'F1: a former member can''t be added to a new expense');
select throws_ok($$ select public.delete_expense('eeeeeeee-0000-0000-0000-000000000001', 1, gen_random_uuid()) $$,
  '23514', 'this would change the balance of someone who has left the group',
  'F1: deleting an old expense can''t change a former member''s balance');
select throws_ok($$ select public.delete_settlement('dddddddd-0000-0000-0000-000000000001', 1, gen_random_uuid()) $$,
  '23514', 'this would change the balance of someone who has left the group',
  'F1: deleting a former member''s payment can''t reopen their debt');

-- Finding 3: a former member can't read the invites they created
select pg_temp.login('33333333-3333-3333-3333-333333333333');
select is_empty($$ select id from public.group_invites $$, 'F3: a former member can''t read their old invites');

-- Finding 2: a removed admin comes back as a plain member
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select is(public.set_member_role(pg_temp.mid('Bob'), 'admin')->>'status', 'ok', 'Bob is made an admin');
select is(public.remove_member(pg_temp.mid('Bob'))->>'status', 'ok', 'Bob is removed');
reset role;
select isnt((select revoked_at from public.group_invites
              where code_hash = private.invite_code_hash(pg_temp.v('bob'))), null,
            'F3: removing Bob revoked the invite he had created');
set local role authenticated;
select pg_temp.login('11111111-1111-1111-1111-111111111111');
insert into t select 'later', public.create_invite('aaaaaaaa-0000-0000-0000-000000000001')->>'code';
reset role;
update public.group_invites set created_at = now() + interval '1 second'       -- created after the removal
 where code_hash = private.invite_code_hash(pg_temp.v('later'));
set local role authenticated;
select pg_temp.login('22222222-2222-2222-2222-222222222222');
select is(public.accept_invite(pg_temp.v('later'), 'Bob')->>'status', 'joined', 'Bob rejoins with a newer invite');
reset role;
select is((select role::text from public.group_members where display_name = 'Bob'), 'member',
          'F2: a removed admin rejoins as a plain member');
set local role authenticated;

-- Finding 3: invites stop working when their creator may no longer invite
select pg_temp.login('22222222-2222-2222-2222-222222222222');
insert into t select 'bob2', public.create_invite('aaaaaaaa-0000-0000-0000-000000000001')->>'code';
select pg_temp.login('11111111-1111-1111-1111-111111111111');
update public.groups set members_can_invite = false where id = 'aaaaaaaa-0000-0000-0000-000000000001';
select pg_temp.login('55555555-5555-5555-5555-555555555555');
select is(public.accept_invite(pg_temp.v('bob2'), 'Eve')->>'status', 'invalid',
          'F3: a member''s invite stops working when members may no longer invite');
select is(public.accept_invite(pg_temp.v('later'), 'Eve')->>'status', 'joined',
          'an admin''s invite still works');

-- Finding 7: the code hash is not readable through the API
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select throws_ok($$ select code_hash from public.group_invites $$, '42501', null,
  'F7: even an admin can''t read invite code hashes');
select lives_ok($$ select id, use_count, expires_at from public.group_invites $$, 'the other invite columns are readable');

-- Finding 1 (the allowed direction): a deleted account's balance can still be cleared
select pg_temp.login('44444444-4444-4444-4444-444444444444');
select public.delete_my_account();
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select is(public.save_settlement(pg_temp.st('forgiveness', pg_temp.v('dave_member')::uuid, pg_temp.mid('Alice'), 300),
            null, gen_random_uuid())->>'status', 'ok',
          'F1: the creditor can still forgive a deleted account''s debt (its balance moves toward 0)');

-- Minor: nobody can rename a "Deleted user" row
select pg_temp.login('22222222-2222-2222-2222-222222222222');
select is_empty($$ update public.group_members set display_name = 'Dave again'
                   where display_name = 'Deleted user' returning id $$,
  'minor: a "Deleted user" row can''t be renamed (impersonation)');

-- Finding 4: personal-only lines can't be smuggled in, and unused numeric fields stay empty
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select throws_ok($$ select public.save_expense(pg_temp.exp(gen_random_uuid(), 6123, 'Alice', 'itemized',
    jsonb_build_array(pg_temp.sh('Alice', 6123), pg_temp.sh('Bob', 0)),
    jsonb_build_array(jsonb_build_object('id', gen_random_uuid(), 'name', 'CANARY_PERSONAL_ITEM', 'amount_minor', 6123,
      'split', 'exact', 'shares', jsonb_build_array(
        jsonb_build_object('member_id', pg_temp.mid('Alice'), 'exact_minor', 6123),
        jsonb_build_object('member_id', pg_temp.mid('Bob'),   'exact_minor', 0))))), null, gen_random_uuid()) $$,
  '22023', 'personal-only lines are never stored on the server',
  'F4: a personal-only item padded with a 0 exact share is rejected');
select throws_ok($$ select public.save_expense(pg_temp.exp(gen_random_uuid(), 1100, 'Alice', 'itemized',
    jsonb_build_array(pg_temp.sh('Alice', 600), pg_temp.sh('Bob', 500)),
    jsonb_build_array(
      jsonb_build_object('id', gen_random_uuid(), 'position', 0, 'name', 'Shared', 'amount_minor', 1000,
        'shares', jsonb_build_array(jsonb_build_object('member_id', pg_temp.mid('Alice')),
                                    jsonb_build_object('member_id', pg_temp.mid('Bob')))),
      jsonb_build_object('id', gen_random_uuid(), 'position', 1, 'kind', 'tax', 'split', 'proportional',
        'name', 'Tax', 'amount_minor', 100,
        'shares', jsonb_build_array(jsonb_build_object('member_id', pg_temp.mid('Alice')),
                                    jsonb_build_object('member_id', pg_temp.mid('Grandma')))))), null, gen_random_uuid()) $$,
  '22023', 'personal-only lines are never stored on the server',
  'F4: a by-subtotal line padded with someone who had nothing is rejected');
select throws_ok($$ select public.save_expense(pg_temp.exp(gen_random_uuid(), 1000, 'Alice', 'equal',
    jsonb_build_array(pg_temp.sh('Alice', 500) || '{"share_input":6123}', pg_temp.sh('Bob', 500))), null, gen_random_uuid()) $$,
  '22023', 'share_input is only used by the shares and percent methods',
  'F4: share_input on an equal split is rejected');
select throws_ok($$ select public.save_expense(pg_temp.exp(gen_random_uuid(), 1000, 'Alice', 'itemized',
    jsonb_build_array(pg_temp.sh('Alice', 500), pg_temp.sh('Bob', 500)),
    jsonb_build_array(jsonb_build_object('id', gen_random_uuid(), 'name', 'Shared', 'amount_minor', 1000,
      'shares', jsonb_build_array(jsonb_build_object('member_id', pg_temp.mid('Alice'), 'weight', 6123),
                                  jsonb_build_object('member_id', pg_temp.mid('Bob')))))), null, gen_random_uuid()) $$,
  '22023', 'weight, exact_minor and share_input are only allowed where the split uses them',
  'F4: a weight on an equal item line is rejected');

-- Finding 5: an admin can't forgive their own debt to a placeholder, and forgiveness is
-- limited to the direct debt even with simplified debts.
-- E4: Grandma paid 400 for Grandma + Alice. E5: Alice paid 400 for Alice + Bob.
select public.save_expense(pg_temp.exp('eeeeeeee-0000-0000-0000-000000000004', 400, 'Grandma', 'equal',
  jsonb_build_array(pg_temp.sh('Grandma', 200), pg_temp.sh('Alice', 200))), null, gen_random_uuid());
select public.save_expense(pg_temp.exp('eeeeeeee-0000-0000-0000-000000000005', 400, 'Alice', 'equal',
  jsonb_build_array(pg_temp.sh('Alice', 200), pg_temp.sh('Bob', 200))), null, gen_random_uuid());
select throws_ok($$ select public.save_settlement(pg_temp.st('forgiveness', pg_temp.mid('Alice'), pg_temp.mid('Grandma'), 200),
                                                  null, gen_random_uuid()) $$,
  '42501', null, 'F5: an admin can''t forgive their own debt to a placeholder');
select throws_ok($$ select public.save_settlement(pg_temp.st('forgiveness', pg_temp.mid('Bob'), pg_temp.mid('Grandma'), 200),
                                                  null, gen_random_uuid()) $$,
  '23514', null, 'F5: forgiveness is limited to the direct debt (Bob owes Grandma nothing directly)');
select pg_temp.login('22222222-2222-2222-2222-222222222222');
select is(public.save_settlement(pg_temp.st('payment', pg_temp.mid('Bob'), pg_temp.mid('Grandma'), 200),
            null, gen_random_uuid())->>'status', 'ok',
          'a simplified PAYMENT between them is still allowed');

-- Finding 2/8: an owner who leaves as the last member with an account archives the group
select pg_temp.login('66666666-6666-6666-6666-666666666666');
select public.create_group('ffffffff-0000-0000-0000-000000000001', 'Solo', null, 'RWF', 'Frank');
insert into public.group_members (id, group_id, display_name)
  values ('99999999-0000-0000-0000-000000000002', 'ffffffff-0000-0000-0000-000000000001', 'Grandpa');
select is(public.leave_group('ffffffff-0000-0000-0000-000000000001')->>'status', 'ok', 'Frank leaves his solo group');
reset role;
select isnt((select archived_at from public.groups where id = 'ffffffff-0000-0000-0000-000000000001'), null,
            'the group is archived instead of left ownerless');
select is((select role::text from public.group_members where display_name = 'Frank'), 'member',
          'and Frank no longer holds the owner role');

select * from finish();
rollback;
