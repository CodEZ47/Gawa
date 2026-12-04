-- supabase/tests/invites_test.sql: invite codes (docs/supabase-design.md §7).
begin;
create extension if not exists pgtap with schema extensions;
select plan(20);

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
create temp table codes (name text primary key, code text, invite_id uuid);
grant all on codes to authenticated;
create function pg_temp.invite(p_name text, p_placeholder uuid default null, p_max int default null) returns void language sql as $$
  insert into codes
  select p_name, r->>'code', (r->>'invite_id')::uuid
  from (select public.create_invite('aaaaaaaa-0000-0000-0000-000000000001', p_placeholder, p_max) as r) x
$$;
create function pg_temp.code(p_name text) returns text language sql as $$ select code from codes where name = p_name $$;

set local role authenticated;
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select public.create_group('aaaaaaaa-0000-0000-0000-000000000001', 'Flat', '#B3522E', 'RWF', 'Alice');
select pg_temp.invite('open');
select pg_temp.invite('single', null, 1);
select pg_temp.invite('expired');
select pg_temp.invite('revoked');
insert into public.group_members (id, group_id, display_name)
  values ('99999999-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'Grandma');
select pg_temp.invite('grandma', '99999999-0000-0000-0000-000000000001');

-- 1. Codes: 10 Crockford base32 characters, shown once; only the hash is stored
select matches(pg_temp.code('open'), '^[0-9A-HJKMNP-TV-Z]{5}-[0-9A-HJKMNP-TV-Z]{5}$', 'code is XXXXX-XXXXX in Crockford base32');
reset role;
select is((select code_hash from public.group_invites where id = (select invite_id from codes where name = 'open')),
          extensions.digest(replace(pg_temp.code('open'), '-', ''), 'sha256'),
          'only sha256 of the normalised code is stored');
update public.group_invites set expires_at = now() - interval '1 second'
 where id = (select invite_id from codes where name = 'expired');
set local role authenticated;
select is(public.revoke_invite((select invite_id from codes where name = 'revoked'))->>'status', 'ok', 'the creator revokes an invite');
select is((public.create_invite('aaaaaaaa-0000-0000-0000-000000000001', '99999999-0000-0000-0000-000000000001', 5))->>'max_uses',
          '1', 'an invite bound to a placeholder is single-use');
select throws_ok($$ select public.create_invite('aaaaaaaa-0000-0000-0000-000000000001', null, null, interval '31 days') $$,
  '22023', null, 'expiry is at most 30 days');

-- 2. Preview and accept (lower case, no dash: normalised)
select pg_temp.login('22222222-2222-2222-2222-222222222222');
select is(public.preview_invite(pg_temp.code('open'))->>'group_name', 'Flat', 'preview shows the group name');
select is(public.accept_invite(lower(replace(pg_temp.code('open'), '-', '')), 'Bob')->>'status', 'joined',
          'a code typed in lower case without the dash still works');
select is(public.accept_invite(pg_temp.code('open'), 'Bob')->>'status', 'already_member',
          'accepting again doesn''t add a second membership');

-- 3. Single use, expiry, revocation: all just "invalid"
select pg_temp.login('33333333-3333-3333-3333-333333333333');
select is(public.accept_invite(pg_temp.code('single'), 'Carol')->>'status', 'joined', 'single-use invite: first use');
select pg_temp.login('44444444-4444-4444-4444-444444444444');
select is(public.accept_invite(pg_temp.code('single'), 'Dave')->>'status', 'invalid', 'single-use invite: second use fails');
select is(public.accept_invite(pg_temp.code('expired'), 'Dave')->>'status', 'invalid', 'an expired invite fails');
select is(public.accept_invite(pg_temp.code('revoked'), 'Dave')->>'status', 'invalid', 'a revoked invite fails');

-- 4. A placeholder-bound invite hands that row (and its history) to whoever accepts it
select is(public.accept_invite(pg_temp.code('grandma'), '')->>'member_id',
          '99999999-0000-0000-0000-000000000001', 'accepting a placeholder invite takes over the placeholder');
reset role;
select is((select user_id from public.group_members where id = '99999999-0000-0000-0000-000000000001'),
          '44444444-4444-4444-4444-444444444444'::uuid, 'the placeholder row now belongs to Dave');
set local role authenticated;

-- 5. A removed member can't come back with an invite created before the removal
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select is(public.remove_member(pg_temp.mid('Carol'))->>'status', 'ok', 'Alice removes Carol (balance 0)');
select pg_temp.login('33333333-3333-3333-3333-333333333333');
select is(public.accept_invite(pg_temp.code('open'), 'Carol')->>'status', 'invalid',
          'a removed member can''t reuse an invite from before the removal');

-- 6. Rate limit: 10 failures per hour, then even a valid code is refused
select pg_temp.login('66666666-6666-6666-6666-666666666666');
select public.accept_invite('AAAAA-AAAAA', 'Frank') from generate_series(1, 10);
select is(public.accept_invite(pg_temp.code('open'), 'Frank')->>'status', 'rate_limited', 'the 11th attempt is rate-limited');
select is(public.preview_invite(pg_temp.code('open'))->>'status', 'rate_limited', 'preview is rate-limited too');

-- 7. Who may invite; the attempt log is unreadable
select pg_temp.login('55555555-5555-5555-5555-555555555555');
select throws_ok($$ select public.create_invite('aaaaaaaa-0000-0000-0000-000000000001') $$,
  '42501', null, 'a non-member can''t create an invite');
select throws_ok($$ select * from private.invite_attempts $$,
  '42501', null, 'the invite attempt log is not readable');

select * from finish();
rollback;
