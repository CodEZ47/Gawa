-- supabase/tests/sync_paging_test.sql: sync_pull pages every entity with keyset
-- cursors, returns each row exactly once, and stops when has_more is false (§8.2).
begin;
create extension if not exists pgtap with schema extensions;
select plan(13);

insert into auth.users (id, email, aud, role, raw_user_meta_data) values
  ('11111111-1111-1111-1111-111111111111', 'alice@test.local', 'authenticated', 'authenticated', '{}'),
  ('22222222-2222-2222-2222-222222222222', 'bob@test.local',   'authenticated', 'authenticated', '{}');

create function pg_temp.login(p_uid uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', p_uid, 'role', 'authenticated')::text, true);
$$;
create function pg_temp.mid(p_name text) returns uuid language sql security definer as $$
  select id from public.group_members where display_name = p_name
$$;
create temp table pages (n int primary key, body jsonb);
grant all on pages to authenticated;

set local role authenticated;
select pg_temp.login('11111111-1111-1111-1111-111111111111');
select public.create_group('aaaaaaaa-0000-0000-0000-000000000001', 'Flat', null, 'RWF', 'Alice');
insert into public.group_members (id, group_id, display_name) values
  ('bbbbbbbb-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'Grandma'),
  ('bbbbbbbb-0000-0000-0000-000000000002', 'aaaaaaaa-0000-0000-0000-000000000001', 'Cousin');

-- five expenses, each paid by Alice and shared with Grandma
select public.save_expense(jsonb_build_object(
  'id', ('eeeeeeee-0000-0000-0000-00000000000' || i)::uuid, 'group_id', 'aaaaaaaa-0000-0000-0000-000000000001',
  'title', 'Expense ' || i, 'amount_minor', 1000, 'currency', 'RWF', 'category_key', 'food',
  'spent_at', now(), 'split_method', 'equal',
  'payers', jsonb_build_array(jsonb_build_object('member_id', pg_temp.mid('Alice'), 'paid_minor', 1000)),
  'shares', jsonb_build_array(jsonb_build_object('member_id', pg_temp.mid('Alice'),   'owed_minor', 500),
                              jsonb_build_object('member_id', pg_temp.mid('Grandma'), 'owed_minor', 500))),
  null, gen_random_uuid())
from generate_series(1, 5) i;

-- page 1
insert into pages values (1, public.sync_pull(null, 0, null, null, 2));
select is((select jsonb_array_length(body->'expenses') from pages where n = 1), 2, 'page 1: at most p_limit expenses');
select is((select jsonb_array_length(body->'groups') from pages where n = 1), 1, 'page 1: the group');
select is((select jsonb_array_length(body->'members') from pages where n = 1), 2, 'page 1: 2 of 3 members');
select ok((select (body->>'has_more')::boolean from pages where n = 1), 'page 1: has_more');
select ok((select not (body->'next' ? 'groups') from pages where n = 1), 'groups fit in one page, so no groups cursor');

-- walk the rest with the same p_since and the returned cursors
do $$
declare i int := 1; v jsonb;
begin
  loop
    select body into v from pages where n = i;
    exit when not (v->>'has_more')::boolean or i > 20;
    i := i + 1;
    insert into pages values (i, public.sync_pull(null, 0, null, v->'next', 2));
  end loop;
end $$;

select ok((select count(*) >= 3 from pages), '5 expenses at 2 a page: at least 3 pages');
select ok((select not (body->>'has_more')::boolean from pages where n = (select max(n) from pages)),
          'the last page says has_more = false');
select is((select count(distinct e->>'id')::int from pages, jsonb_array_elements(body->'expenses') e), 5,
          'every expense exactly once ...');
select is((select count(*)::int from pages, jsonb_array_elements(body->'expenses') e), 5, '... with no repeats');
select is((select count(distinct m->>'id')::int from pages, jsonb_array_elements(body->'members') m), 3,
          'every member across the pages');
select is((select sum(jsonb_array_length(body->'groups'))::int from pages where n > 1), 0,
          'a finished entity is not read again on later pages');

select is((select count(distinct a->>'id')::int from pages, jsonb_array_elements(body->'activity') a),
          (select count(*)::int from public.activity), 'every activity row exactly once');

-- RLS still applies: Bob sees nothing of Flat
select pg_temp.login('22222222-2222-2222-2222-222222222222');
select is(public.sync_pull_group('aaaaaaaa-0000-0000-0000-000000000001', null, 2)->'expenses', '[]'::jsonb,
          'a non-member gets nothing, paged or not');

select * from finish();
rollback;
