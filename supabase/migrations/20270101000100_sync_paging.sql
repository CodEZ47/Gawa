-- Gawa server, migration 14: sync_pull pages every entity (docs/supabase-design.md §8.2).
--
-- Before: groups, members, expenses and settlements came back in one document that
-- grew with the group's history; only activity was paged. Now every entity is read in
-- keyset pages, (updated_at, id) for rows and id for activity, at most p_limit rows
-- of each per call.
--
-- Protocol (the app's CloudSyncService):
--   1. First page: p_after = null. Keep the returned server_time.
--   2. While has_more: call again with the same p_since and p_after = the previous
--      response's "next". An entity whose cursor is null or absent in p_after is done
--      and isn't read again.
--   3. Then store the FIRST page's server_time as the next p_since (with the 30 s
--      overlap, rows changed while paging are picked up next time; upserts are
--      idempotent because the app skips versions it already has).
--
-- Still SECURITY INVOKER: RLS decides every row. Same name, so the grants tests
-- (privileges_test.sql, checks/api_privileges.sql) keep matching it.

drop function if exists public.sync_pull_group(uuid);
drop function if exists public.sync_pull(timestamptz, bigint, uuid);

create function public.sync_pull(p_since timestamptz default null,
                                 p_last_activity_id bigint default 0,
                                 p_group_id uuid default null,
                                 p_after jsonb default null,
                                 p_limit int default 200)
returns jsonb language plpgsql stable security invoker set search_path = '' as $$
declare
  v_since timestamptz := coalesce(p_since - interval '30 seconds', '-infinity'::timestamptz);
  v_limit int := least(greatest(coalesce(p_limit, 200), 1), 1000);
  v_first boolean := p_after is null or jsonb_typeof(p_after) <> 'object';
  v_next  jsonb := '{}'::jsonb;
  v_out   jsonb;
  v_rows  jsonb;
  v_n     int;
  v_ts    timestamptz;
  v_id    uuid;
  v_act   bigint;
begin
  v_out := jsonb_build_object(
    'server_time', now(),
    'memberships', coalesce((select jsonb_agg(to_jsonb(m) order by m.group_id) from public.group_members m
                             where m.user_id = (select auth.uid())
                               and (p_group_id is null or m.group_id = p_group_id)), '[]'::jsonb));

  -- groups -------------------------------------------------------------------
  v_rows := '[]'::jsonb; v_n := 0;
  if v_first or jsonb_typeof(p_after->'groups') = 'object' then
    v_ts := (p_after->'groups'->>'updated_at')::timestamptz;
    v_id := (p_after->'groups'->>'id')::uuid;
    select coalesce(jsonb_agg(to_jsonb(x) order by x.updated_at, x.id), '[]'::jsonb), count(*)
      into v_rows, v_n
      from (select g.* from public.groups g
             where g.updated_at > v_since and (p_group_id is null or g.id = p_group_id)
               and (v_ts is null or (g.updated_at, g.id) > (v_ts, v_id))
             order by g.updated_at, g.id limit v_limit + 1) x;
  end if;
  if v_n > v_limit then
    v_rows := v_rows - v_limit;
    v_next := v_next || jsonb_build_object('groups', jsonb_build_object(
      'updated_at', v_rows->(v_limit - 1)->'updated_at', 'id', v_rows->(v_limit - 1)->'id'));
  end if;
  v_out := v_out || jsonb_build_object('groups', v_rows);

  -- members ------------------------------------------------------------------
  v_rows := '[]'::jsonb; v_n := 0;
  if v_first or jsonb_typeof(p_after->'members') = 'object' then
    v_ts := (p_after->'members'->>'updated_at')::timestamptz;
    v_id := (p_after->'members'->>'id')::uuid;
    select coalesce(jsonb_agg(to_jsonb(x) order by x.updated_at, x.id), '[]'::jsonb), count(*)
      into v_rows, v_n
      from (select m.* from public.group_members m
             where m.updated_at > v_since and (p_group_id is null or m.group_id = p_group_id)
               and (v_ts is null or (m.updated_at, m.id) > (v_ts, v_id))
             order by m.updated_at, m.id limit v_limit + 1) x;
  end if;
  if v_n > v_limit then
    v_rows := v_rows - v_limit;
    v_next := v_next || jsonb_build_object('members', jsonb_build_object(
      'updated_at', v_rows->(v_limit - 1)->'updated_at', 'id', v_rows->(v_limit - 1)->'id'));
  end if;
  v_out := v_out || jsonb_build_object('members', v_rows);

  -- expenses, with payers, shares, items and revision metadata ----------------
  v_rows := '[]'::jsonb; v_n := 0;
  if v_first or jsonb_typeof(p_after->'expenses') = 'object' then
    v_ts := (p_after->'expenses'->>'updated_at')::timestamptz;
    v_id := (p_after->'expenses'->>'id')::uuid;
    select coalesce(jsonb_agg(to_jsonb(e) || jsonb_build_object(
        'payers', coalesce((select jsonb_agg(jsonb_build_object('member_id', p.member_id, 'paid_minor', p.paid_minor)
                                             order by p.member_id)
                            from public.expense_payers p where p.expense_id = e.id), '[]'::jsonb),
        'shares', coalesce((select jsonb_agg(jsonb_build_object('member_id', s.member_id, 'owed_minor', s.owed_minor,
                                                                'share_input', s.share_input) order by s.member_id)
                            from public.expense_shares s where s.expense_id = e.id), '[]'::jsonb),
        'items', coalesce((select jsonb_agg(jsonb_build_object(
                             'id', i.id, 'position', i.position, 'kind', i.kind, 'split', i.split, 'name', i.name,
                             'amount_minor', i.amount_minor, 'category_key', i.category_key,
                             'shares', coalesce((select jsonb_agg(jsonb_build_object(
                                                   'member_id', x.member_id, 'weight', x.weight,
                                                   'exact_minor', x.exact_minor, 'owed_minor', x.owed_minor)
                                                   order by x.member_id)
                                                 from public.expense_item_shares x where x.item_id = i.id), '[]'::jsonb))
                             order by i.position, i.id)
                           from public.expense_items i where i.expense_id = e.id), '[]'::jsonb),
        'revisions', coalesce((select jsonb_agg(jsonb_build_object('id', r.id, 'version', r.version,
                                                                   'replaced_by', r.replaced_by,
                                                                   'replaced_at', r.replaced_at) order by r.id)
                               from public.expense_revisions r where r.expense_id = e.id), '[]'::jsonb))
        order by e.updated_at, e.id), '[]'::jsonb), count(*)
      into v_rows, v_n
      from (select ex.* from public.expenses ex
             where ex.updated_at > v_since and (p_group_id is null or ex.group_id = p_group_id)
               and (v_ts is null or (ex.updated_at, ex.id) > (v_ts, v_id))
             order by ex.updated_at, ex.id limit v_limit + 1) e;
  end if;
  if v_n > v_limit then
    v_rows := v_rows - v_limit;
    v_next := v_next || jsonb_build_object('expenses', jsonb_build_object(
      'updated_at', v_rows->(v_limit - 1)->'updated_at', 'id', v_rows->(v_limit - 1)->'id'));
  end if;
  v_out := v_out || jsonb_build_object('expenses', v_rows);

  -- settlements --------------------------------------------------------------
  v_rows := '[]'::jsonb; v_n := 0;
  if v_first or jsonb_typeof(p_after->'settlements') = 'object' then
    v_ts := (p_after->'settlements'->>'updated_at')::timestamptz;
    v_id := (p_after->'settlements'->>'id')::uuid;
    select coalesce(jsonb_agg(to_jsonb(x) order by x.updated_at, x.id), '[]'::jsonb), count(*)
      into v_rows, v_n
      from (select s.* from public.settlements s
             where s.updated_at > v_since and (p_group_id is null or s.group_id = p_group_id)
               and (v_ts is null or (s.updated_at, s.id) > (v_ts, v_id))
             order by s.updated_at, s.id limit v_limit + 1) x;
  end if;
  if v_n > v_limit then
    v_rows := v_rows - v_limit;
    v_next := v_next || jsonb_build_object('settlements', jsonb_build_object(
      'updated_at', v_rows->(v_limit - 1)->'updated_at', 'id', v_rows->(v_limit - 1)->'id'));
  end if;
  v_out := v_out || jsonb_build_object('settlements', v_rows);

  -- activity (append-only, so the id is enough) -------------------------------
  v_rows := '[]'::jsonb; v_n := 0;
  if v_first or jsonb_typeof(p_after->'activity') = 'number' then
    v_act := greatest(coalesce((p_after->>'activity')::bigint, 0), coalesce(p_last_activity_id, 0));
    select coalesce(jsonb_agg(to_jsonb(x) order by x.id), '[]'::jsonb), count(*)
      into v_rows, v_n
      from (select a.* from public.activity a
             where a.id > v_act and (p_group_id is null or a.group_id = p_group_id)
             order by a.id limit v_limit + 1) x;
  end if;
  if v_n > v_limit then
    v_rows := v_rows - v_limit;
    v_next := v_next || jsonb_build_object('activity', v_rows->(v_limit - 1)->'id');
  end if;
  v_out := v_out || jsonb_build_object('activity', v_rows,
                                       'activity_has_more', v_next ? 'activity');

  return v_out || jsonb_build_object('next', v_next, 'has_more', v_next <> '{}'::jsonb);
end $$;

-- The whole of one group (a newly visible group), paged the same way.
create function public.sync_pull_group(p_group_id uuid, p_after jsonb default null, p_limit int default 200)
returns jsonb language sql stable security invoker set search_path = '' as $$
  select public.sync_pull(null, 0, p_group_id, p_after, p_limit)
$$;

revoke all on function public.sync_pull(timestamptz, bigint, uuid, jsonb, int),
                       public.sync_pull_group(uuid, jsonb, int)
  from public, anon, authenticated, service_role;
grant execute on function public.sync_pull(timestamptz, bigint, uuid, jsonb, int),
                          public.sync_pull_group(uuid, jsonb, int)
  to authenticated;
