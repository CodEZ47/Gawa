-- supabase/tests/limits_test.sql: the size limits of §4.8 (private.cap), each raising
-- 54000 "limit reached: <key> (max <n>)" with the key as the hint.
begin;
create extension if not exists pgtap with schema extensions;
select plan(16);

insert into auth.users (id, email, aud, role) values
  ('11111111-1111-1111-1111-111111111111', 'alice@test.local', 'authenticated', 'authenticated'),
  ('22222222-2222-2222-2222-222222222222', 'bob@test.local',   'authenticated', 'authenticated'),
  ('77777777-7777-7777-7777-777777777777', 'zed@test.local',   'authenticated', 'authenticated');

create function pg_temp.login(p_uid uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', p_uid, 'role', 'authenticated')::text, true);
$$;
-- an expense payload with n payers / shares / items (each item with k participants);
-- the limits are checked on the payload before anything else
create function pg_temp.big(p_payers int, p_shares int, p_items int, p_item_shares int) returns jsonb language sql as $$
  select jsonb_build_object(
    'id', gen_random_uuid(), 'group_id', 'aaaaaaaa-0000-0000-0000-000000000001', 'title', 'Big',
    'amount_minor', 1000, 'currency', 'RWF', 'category_key', 'food', 'spent_at', now(),
    'split_method', case when p_items > 0 then 'itemized' else 'equal' end,
    'payers', (select coalesce(jsonb_agg(jsonb_build_object('member_id', gen_random_uuid(), 'paid_minor', 1)), '[]')
                 from generate_series(1, p_payers)),
    'shares', (select coalesce(jsonb_agg(jsonb_build_object('member_id', gen_random_uuid(), 'owed_minor', 1)), '[]')
                 from generate_series(1, p_shares)),
    'items', (select coalesce(jsonb_agg(jsonb_build_object(
                 'id', gen_random_uuid(), 'name', 'Line', 'amount_minor', 10,
                 'shares', (select coalesce(jsonb_agg(jsonb_build_object('member_id', gen_random_uuid())), '[]')
                              from generate_series(1, p_item_shares)))), '[]')
                from generate_series(1, p_items)))
$$;
create temp table t (k text primary key, v text);
grant all on t to authenticated;
create function pg_temp.v(p_k text) returns text language sql as $$ select v from t where k = p_k $$;

-- ---------------------------------------------------------------------------
-- Members: 50 active (accounts + placeholders), 200 rows ever
set local role authenticated;
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select public.create_group('aaaaaaaa-0000-0000-0000-000000000001', 'Flat', null, 'RWF', 'Alice');
insert into t select 'open', public.create_invite('aaaaaaaa-0000-0000-0000-000000000001')->>'code';
reset role;
insert into public.group_members (id, group_id, display_name)
  select gen_random_uuid(), 'aaaaaaaa-0000-0000-0000-000000000001', 'P' || i from generate_series(1, 49) i;
set local role authenticated;

select throws_ok($$ insert into public.group_members (id, group_id, display_name)
                    values (gen_random_uuid(), 'aaaaaaaa-0000-0000-0000-000000000001', 'One too many') $$,
  '54000', 'limit reached: active_members_per_group (max 50)',
  'a 51st active member (placeholder) is refused');
select pg_temp.login('22222222-2222-2222-2222-222222222222');
select throws_ok($$ select public.accept_invite(pg_temp.v('open'), 'Bob') $$,
  '54000', 'limit reached: active_members_per_group (max 50)',
  'joining a full group is refused');

reset role;
update public.group_members set status = 'removed', left_at = now() where display_name = 'P49';
set local role authenticated;
select is(public.accept_invite(pg_temp.v('open'), 'Bob')->>'status', 'joined', 'with a free slot, Bob joins');
select public.leave_group('aaaaaaaa-0000-0000-0000-000000000001');
select pg_temp.login('11111111-1111-1111-1111-111111111111');
insert into public.group_members (id, group_id, display_name)
  values (gen_random_uuid(), 'aaaaaaaa-0000-0000-0000-000000000001', 'Takes Bob''s slot');
select pg_temp.login('22222222-2222-2222-2222-222222222222');
select throws_ok($$ select public.accept_invite(pg_temp.v('open'), 'Bob') $$,
  '54000', 'limit reached: active_members_per_group (max 50)',
  'rejoining (reactivation) also counts against the limit');

select pg_temp.login('11111111-1111-1111-1111-111111111111');
select public.create_group('aaaaaaaa-0000-0000-0000-000000000002', 'Churn', null, 'RWF', 'Alice');
reset role;
insert into public.group_members (id, group_id, display_name, status, left_at)
  select gen_random_uuid(), 'aaaaaaaa-0000-0000-0000-000000000002', 'Old ' || i, 'removed', now()
    from generate_series(1, 199) i;
set local role authenticated;
select throws_ok($$ insert into public.group_members (id, group_id, display_name)
                    values (gen_random_uuid(), 'aaaaaaaa-0000-0000-0000-000000000002', 'Row 201') $$,
  '54000', 'limit reached: member_rows_per_group (max 200)',
  'a group can''t grow past 200 member rows, even with few active members');

-- ---------------------------------------------------------------------------
-- Expense lines
select throws_ok($$ select public.save_expense(pg_temp.big(51, 1, 0, 0), null, gen_random_uuid()) $$,
  '54000', 'limit reached: payers_per_expense (max 50)', '51 payers are refused');
select throws_ok($$ select public.save_expense(pg_temp.big(1, 51, 0, 0), null, gen_random_uuid()) $$,
  '54000', 'limit reached: shares_per_expense (max 50)', '51 shares are refused');
select throws_ok($$ select public.save_expense(pg_temp.big(1, 1, 101, 1), null, gen_random_uuid()) $$,
  '54000', 'limit reached: items_per_expense (max 100)', '101 item lines are refused');
select throws_ok($$ select public.save_expense(pg_temp.big(1, 1, 21, 48), null, gen_random_uuid()) $$,
  '54000', 'limit reached: item_shares_per_expense (max 1000)', '1,008 item participants in total are refused');

-- ---------------------------------------------------------------------------
-- Groups: 20 created per user per 24 hours
select pg_temp.login('77777777-7777-7777-7777-777777777777');
select public.create_group('ffffffff-0000-0000-0000-000000000001', 'Zed 1', null, 'RWF', 'Zed');
select is((select count(*)::int from generate_series(2, 20) i,
             lateral public.create_group(gen_random_uuid(), 'Zed ' || i, null, 'RWF', 'Zed') r
            where r->>'status' = 'ok'), 19, 'Zed creates 20 groups in a day');
select throws_ok($$ select public.create_group(gen_random_uuid(), 'Zed 21', null, 'RWF', 'Zed') $$,
  '54000', 'limit reached: groups_created_per_day (max 20)', 'the 21st group in 24 hours is refused');
select is(public.create_group('ffffffff-0000-0000-0000-000000000001', 'Zed 1', null, 'RWF', 'Zed')->>'status', 'ok',
  'a retried create_group of an existing group still succeeds (it inserts nothing)');

-- ---------------------------------------------------------------------------
-- Invites: 20 open per group, 50 created per group per 24 hours
-- (in the select list, so it runs once per row; an uncorrelated LATERAL call runs once)
select is((select count(*)::int from (select public.create_invite('ffffffff-0000-0000-0000-000000000001') r
                                         from generate_series(1, 20)) s
            where r->>'status' = 'ok'), 20, '20 open invites are fine');
select throws_ok($$ select public.create_invite('ffffffff-0000-0000-0000-000000000001') $$,
  '54000', 'limit reached: open_invites_per_group (max 20)', 'a 21st open invite is refused');
select public.revoke_invite((select id from public.group_invites
                              where group_id = 'ffffffff-0000-0000-0000-000000000001' limit 1));
select lives_ok($$ select public.create_invite('ffffffff-0000-0000-0000-000000000001') $$,
  'revoking one frees a slot');
reset role;
insert into public.group_invites (group_id, created_by, code_hash, revoked_at)
  select 'ffffffff-0000-0000-0000-000000000001', '77777777-7777-7777-7777-777777777777',
         extensions.gen_random_bytes(32), now()
    from generate_series(1, 29);                                    -- 21 + 29 = 50 created today
set local role authenticated;
select public.revoke_invite((select id from public.group_invites
                              where group_id = 'ffffffff-0000-0000-0000-000000000001' and revoked_at is null limit 1));
select throws_ok($$ select public.create_invite('ffffffff-0000-0000-0000-000000000001') $$,
  '54000', 'limit reached: invites_created_per_group_per_day (max 50)',
  'create + revoke can''t make more than 50 invites a day');

select * from finish();
rollback;
