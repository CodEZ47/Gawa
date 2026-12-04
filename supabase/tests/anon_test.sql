-- supabase/tests/anon_test.sql: the anon role (no signed-in user) can't read or write
-- anything and can only call keepalive() (docs/supabase-design.md §5.2, §10.5).
begin;
create extension if not exists pgtap with schema extensions;
select plan(19);

set local role anon;
select set_config('request.jwt.claims', '{"role":"anon"}', true);

select throws_ok($$ select * from public.currencies $$,          '42501', null, 'anon: currencies not readable');
select throws_ok($$ select * from public.profiles $$,            '42501', null, 'anon: profiles not readable');
select throws_ok($$ select * from public.groups $$,              '42501', null, 'anon: groups not readable');
select throws_ok($$ select * from public.group_members $$,       '42501', null, 'anon: group_members not readable');
select throws_ok($$ select * from public.group_invites $$,       '42501', null, 'anon: group_invites not readable');
select throws_ok($$ select * from public.expenses $$,            '42501', null, 'anon: expenses not readable');
select throws_ok($$ select * from public.expense_shares $$,      '42501', null, 'anon: expense_shares not readable');
select throws_ok($$ select * from public.expense_items $$,       '42501', null, 'anon: expense_items not readable');
select throws_ok($$ select * from public.expense_revisions $$,   '42501', null, 'anon: expense_revisions not readable');
select throws_ok($$ select * from public.settlements $$,         '42501', null, 'anon: settlements not readable');
select throws_ok($$ select * from public.activity $$,            '42501', null, 'anon: activity not readable');
select throws_ok($$ select * from public.group_member_balances $$, '42501', null, 'anon: balances not readable');
select throws_ok($$ insert into public.group_members (id, group_id, display_name)
                    values (gen_random_uuid(), gen_random_uuid(), 'x') $$, '42501', null, 'anon: no inserts');

select throws_ok($$ select public.save_expense('{}'::jsonb, null, gen_random_uuid()) $$, '42501', null, 'anon: save_expense not executable');
select throws_ok($$ select public.create_group(gen_random_uuid(), 'x', null, 'RWF', 'x') $$, '42501', null, 'anon: create_group not executable');
select throws_ok($$ select public.accept_invite('AAAAA-AAAAA', 'x') $$, '42501', null, 'anon: accept_invite not executable');
select throws_ok($$ select public.sync_pull() $$, '42501', null, 'anon: sync_pull not executable');
select throws_ok($$ select private.is_active_member(gen_random_uuid()) $$, '42501', null, 'anon: no access to the private schema');

select is(public.keepalive(), 'ok', 'anon can call keepalive()');

select * from finish();
rollback;
