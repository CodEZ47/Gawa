-- Gawa server, migration 6: expense writes (docs/supabase-design.md §4.6, §4.7, D21-D24).
-- Clients can't write expenses or their child tables; these definer RPCs are the only
-- write path. Each checks auth.uid() and group membership itself (RLS doesn't apply).

-- §4.7 largest-remainder allocation, ties broken by member id (D23).
-- Callers validate first: same array lengths, distinct members, every weight > 0.
create or replace function private.allocate(p_amount bigint, p_members uuid[], p_weights numeric[])
returns table (member_id uuid, owed_minor bigint)
language sql immutable set search_path = '' as $$
  with w as (
    select u.m as member_id, round(u.wt * 10000)::numeric as w
    from unnest(p_members, p_weights) as u(m, wt)
  ), tot as (select sum(w) as total from w),
  q as (
    select w.member_id, div(p_amount * w.w, tot.total) as base, mod(p_amount * w.w, tot.total) as rem
    from w, tot
  ), lo as (select p_amount - sum(base) as left_over from q)
  select q.member_id,
         (q.base + case when row_number() over (order by q.rem desc, q.member_id) <= lo.left_over
                        then 1 else 0 end)::bigint
  from q, lo;
$$;

-- The expense with its payers, shares and items, from allowlisted columns only.
create or replace function private.expense_snapshot(p_expense_id uuid)
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'id', e.id, 'group_id', e.group_id, 'title', e.title, 'amount_minor', e.amount_minor,
    'currency', e.currency, 'category_key', e.category_key, 'spent_at', e.spent_at,
    'split_method', e.split_method, 'version', e.version, 'deleted_at', e.deleted_at,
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
                       from public.expense_items i where i.expense_id = e.id), '[]'::jsonb))
  from public.expenses e where e.id = p_expense_id
$$;

-- Saves the CURRENT state as a revision, before an RPC changes it. Internal only.
create or replace function private.write_expense_revision(p_expense_id uuid)
returns void language sql security definer set search_path = '' as $$
  insert into public.expense_revisions (expense_id, group_id, version, snapshot, replaced_by)
  select e.id, e.group_id, e.version, private.expense_snapshot(e.id), auth.uid()
  from public.expenses e where e.id = p_expense_id;
$$;

-- §4.7: the server computes every owed_minor itself and rejects client shares that differ.
-- Called after the client's rows were inserted (shares as sent; item shares with owed 0).
create or replace function private.compute_expense_shares(p_expense_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_e          public.expenses%rowtype;
  v_payer      uuid;            -- the only payer, if there is exactly one
  v_line       record;
  v_members    uuid[];
  v_weights    numeric[];
  v_n          int;
  v_server     jsonb;
  v_bad        boolean;
  v_total      bigint;
begin
  select * into v_e from public.expenses where id = p_expense_id;

  if not exists (select 1 from public.expense_payers where expense_id = p_expense_id) then
    raise exception 'an expense needs at least one payer' using errcode = '22023';
  end if;
  select case when count(*) = 1 then min(member_id::text)::uuid end into v_payer
    from public.expense_payers where expense_id = p_expense_id;

  if v_e.split_method <> 'itemized' then
    if exists (select 1 from public.expense_items where expense_id = p_expense_id) then
      raise exception 'items are only allowed with split_method itemized' using errcode = '22023';
    end if;
    if not exists (select 1 from public.expense_shares where expense_id = p_expense_id) then
      raise exception 'an expense needs at least one share' using errcode = '22023';
    end if;
    -- share_input only where the method uses it: no free numeric field for anything else
    if v_e.split_method in ('equal', 'exact') and exists (
         select 1 from public.expense_shares where expense_id = p_expense_id and share_input is not null) then
      raise exception 'share_input is only used by the shares and percent methods' using errcode = '22023';
    end if;

    if v_e.split_method = 'exact' then
      null;                                            -- amounts as given; totals checked below
    else
      if v_e.split_method in ('shares', 'percent') and exists (
           select 1 from public.expense_shares where expense_id = p_expense_id
            and (share_input is null or share_input <= 0)) then
        raise exception 'every share needs a positive share_input' using errcode = '22023';
      end if;
      if v_e.split_method = 'percent' and (
           select sum(share_input) from public.expense_shares where expense_id = p_expense_id) <> 100 then
        raise exception 'percentages must add up to 100' using errcode = '22023';
      end if;
      select array_agg(member_id order by member_id),
             array_agg(case when v_e.split_method = 'equal' then 1 else share_input end order by member_id)
        into v_members, v_weights
        from public.expense_shares where expense_id = p_expense_id;

      select coalesce(jsonb_agg(jsonb_build_object('member_id', a.member_id, 'owed_minor', a.owed_minor)
                                order by a.member_id), '[]'::jsonb),
             bool_or(a.owed_minor is distinct from s.owed_minor)
        into v_server, v_bad
        from private.allocate(v_e.amount_minor, v_members, v_weights) a
        join public.expense_shares s on s.expense_id = p_expense_id and s.member_id = a.member_id;
      if v_bad then
        raise exception 'shares differ from the server''s computation' using errcode = '22023',
          detail = v_server::text;
      end if;
    end if;

    perform private.assert_expense_balanced(p_expense_id);
    return;
  end if;

  -- ---- itemized ----
  if not exists (select 1 from public.expense_items where expense_id = p_expense_id) then
    raise exception 'an itemized expense needs at least one item' using errcode = '22023';
  end if;
  if not exists (select 1 from public.expense_items where expense_id = p_expense_id and kind = 'item') then
    raise exception 'an itemized expense needs at least one item line' using errcode = '22023';
  end if;
  -- unused numeric fields must be empty: weight only for "shares" lines, exact_minor only for
  -- "exact" lines, no share_input on an itemized expense
  if exists (select 1 from public.expense_item_shares x join public.expense_items i on i.id = x.item_id
              where i.expense_id = p_expense_id
                and ((x.weight is not null and i.split <> 'shares') or (x.exact_minor is not null and i.split <> 'exact')))
     or exists (select 1 from public.expense_shares where expense_id = p_expense_id and share_input is not null) then
    raise exception 'weight, exact_minor and share_input are only allowed where the split uses them' using errcode = '22023';
  end if;

  -- items first, then adjustment lines in position order (their split may depend on subtotals)
  for v_line in
    select i.* from public.expense_items i where i.expense_id = p_expense_id
    order by (i.kind <> 'item'), i.position, i.id
  loop
    select array_agg(member_id order by member_id), count(*)
      into v_members, v_n
      from public.expense_item_shares where item_id = v_line.id;
    if v_n = 0 then
      raise exception 'line "%" has no participants', v_line.name using errcode = '22023';
    end if;
    -- D24: a line whose only participant is the only payer is personal and must stay on the phone
    if v_payer is not null and v_n = 1 and v_members[1] = v_payer then
      raise exception 'personal-only lines are never stored on the server' using errcode = '22023';
    end if;

    if v_line.split = 'exact' then
      if exists (select 1 from public.expense_item_shares where item_id = v_line.id and exact_minor is null)
         or (select sum(exact_minor) from public.expense_item_shares where item_id = v_line.id) <> v_line.amount_minor then
        raise exception 'exact amounts of line "%" must add up to its amount', v_line.name using errcode = '22023';
      end if;
      update public.expense_item_shares set owed_minor = exact_minor where item_id = v_line.id;
      continue;
    end if;

    if v_line.split = 'equal' then
      select array_agg(1::numeric) into v_weights from unnest(v_members);
    elsif v_line.split = 'shares' then
      if exists (select 1 from public.expense_item_shares where item_id = v_line.id and weight is null) then
        raise exception 'line "%" needs a weight for every participant', v_line.name using errcode = '22023';
      end if;
      select array_agg(weight order by member_id) into v_weights
        from public.expense_item_shares where item_id = v_line.id;
    else  -- proportional (adjustment lines only, by the participants' item subtotals)
      select array_agg(x.member_id order by x.member_id), array_agg(st.subtotal::numeric order by x.member_id)
        into v_members, v_weights
        from public.expense_item_shares x
        join lateral (select coalesce(sum(s.owed_minor), 0) as subtotal
                        from public.expense_item_shares s
                        join public.expense_items i on i.id = s.item_id
                       where i.expense_id = p_expense_id and i.kind = 'item' and s.member_id = x.member_id) st on true
       where x.item_id = v_line.id and st.subtotal > 0;
      if v_members is null then
        raise exception 'line "%" is split by what each person had, but its participants had nothing',
          v_line.name using errcode = '22023';
      end if;
    end if;

    update public.expense_item_shares s set owed_minor = a.owed_minor
      from private.allocate(v_line.amount_minor, v_members, v_weights) a
     where s.item_id = v_line.id and s.member_id = a.member_id;
  end loop;

  -- D24 again, after allocation: a line where nobody but the only payer owes anything is
  -- personal-only, however it was padded (zero exact amounts, participants with no subtotal)
  if v_payer is not null and exists (
       select 1 from public.expense_items i
        where i.expense_id = p_expense_id
          and not exists (select 1 from public.expense_item_shares x
                           where x.item_id = i.id and x.owed_minor > 0 and x.member_id <> v_payer)) then
    raise exception 'personal-only lines are never stored on the server' using errcode = '22023';
  end if;

  -- member totals = items + tax + tip + service − discount
  select coalesce(jsonb_agg(jsonb_build_object('member_id', t.member_id, 'owed_minor', t.owed) order by t.member_id), '[]'::jsonb),
         coalesce(bool_or(t.owed < 0), false), coalesce(sum(t.owed), 0)
    into v_server, v_bad, v_total
    from (select s.member_id, sum(case when i.kind = 'discount' then -s.owed_minor else s.owed_minor end) as owed
            from public.expense_item_shares s join public.expense_items i on i.id = s.item_id
           where i.expense_id = p_expense_id
           group by s.member_id) t;

  if v_bad then
    raise exception 'discounts can''t exceed what a person had' using errcode = '22023';
  end if;
  if v_total <> v_e.amount_minor then
    raise exception 'amount (%) must equal items + tax/tip/service − discounts (%)',
      v_e.amount_minor, v_total using errcode = '23514';
  end if;

  -- the client's shares must match the server's result exactly (same members, same amounts)
  select exists (
    select 1 from jsonb_to_recordset(v_server) t(member_id uuid, owed_minor bigint)
    full join (select member_id, owed_minor from public.expense_shares where expense_id = p_expense_id) s
      on s.member_id = t.member_id
    where coalesce(t.owed_minor, 0) <> coalesce(s.owed_minor, 0)) into v_bad;
  if v_bad then
    raise exception 'shares differ from the server''s computation' using errcode = '22023',
      detail = v_server::text;
  end if;

  -- store the server's result (share_input isn't used for itemized)
  delete from public.expense_shares where expense_id = p_expense_id;
  insert into public.expense_shares (expense_id, group_id, member_id, owed_minor, share_input)
  select p_expense_id, v_e.group_id, t.member_id, t.owed_minor, null
    from jsonb_to_recordset(v_server) t(member_id uuid, owed_minor bigint);

  perform private.assert_expense_balanced(p_expense_id);
end $$;

-- Writes the row and its children from a payload, then computes and checks the split.
-- Shared by save_expense (client payload, validated first) and revert_expense (a
-- server-built snapshot). The caller has done every permission and version check.
create or replace function private.apply_expense(p jsonb, p_id uuid, p_group uuid, p_mutation_id uuid,
                                                 p_exists boolean, p_undelete boolean)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_version bigint;
  v_before  jsonb := private.inactive_nets(p_group);   -- former members' balances before the change
  v_prev    uuid[];                                     -- members already on the stored expense
begin
  perform set_config('gawa.saving_expense', 'on', true);
  select coalesce(array_agg(distinct member_id), '{}') into v_prev from (
    select member_id from public.expense_payers      where expense_id = p_id union all
    select member_id from public.expense_shares      where expense_id = p_id union all
    select member_id from public.expense_item_shares where expense_id = p_id) x;

  if p_exists then
    update public.expenses set
      title = p->>'title', amount_minor = (p->>'amount_minor')::bigint,
      currency = p->>'currency', category_key = coalesce(p->>'category_key', 'other'),
      spent_at = (p->>'spent_at')::timestamptz,
      split_method = (p->>'split_method')::public.split_method,
      updated_by = auth.uid(), last_mutation_id = p_mutation_id,
      deleted_at = case when p_undelete then null else deleted_at end,
      deleted_by = case when p_undelete then null else deleted_by end
    where id = p_id returning version into v_version;
  else
    insert into public.expenses (id, group_id, title, amount_minor, currency, category_key, spent_at,
                                 split_method, created_by, updated_by, last_mutation_id)
    values (p_id, p_group, p->>'title', (p->>'amount_minor')::bigint, p->>'currency',
            coalesce(p->>'category_key', 'other'), (p->>'spent_at')::timestamptz,
            (p->>'split_method')::public.split_method, auth.uid(), auth.uid(), p_mutation_id)
    returning version into v_version;
  end if;

  delete from public.expense_payers where expense_id = p_id;
  delete from public.expense_shares where expense_id = p_id;
  delete from public.expense_items  where expense_id = p_id;     -- cascades to item shares

  -- member ids must belong to the group: the composite foreign keys enforce it (23503)
  insert into public.expense_payers (expense_id, group_id, member_id, paid_minor)
  select p_id, p_group, (x->>'member_id')::uuid, (x->>'paid_minor')::bigint
  from jsonb_array_elements(coalesce(p->'payers', '[]'::jsonb)) x;

  insert into public.expense_shares (expense_id, group_id, member_id, owed_minor, share_input)
  select p_id, p_group, (x->>'member_id')::uuid, (x->>'owed_minor')::bigint, (x->>'share_input')::numeric
  from jsonb_array_elements(coalesce(p->'shares', '[]'::jsonb)) x;

  insert into public.expense_items (id, expense_id, group_id, position, kind, split, name, amount_minor, category_key)
  select (i->>'id')::uuid, p_id, p_group, coalesce((i->>'position')::smallint, 0),
         coalesce(i->>'kind', 'item')::public.item_kind, coalesce(i->>'split', 'equal')::public.item_split,
         i->>'name', (i->>'amount_minor')::bigint, i->>'category_key'
  from jsonb_array_elements(coalesce(p->'items', '[]'::jsonb)) i;

  insert into public.expense_item_shares (item_id, expense_id, group_id, member_id, weight, exact_minor, owed_minor)
  select (i->>'id')::uuid, p_id, p_group, (s->>'member_id')::uuid,
         (s->>'weight')::numeric, (s->>'exact_minor')::bigint, 0        -- owed_minor is computed next
  from jsonb_array_elements(coalesce(p->'items', '[]'::jsonb)) i,
       jsonb_array_elements(coalesce(i->'shares', '[]'::jsonb)) s;

  -- someone who has left (or was removed, or deleted their account) can't be ADDED to an
  -- expense; members already on it stay, so old expenses remain editable
  if exists (select 1 from (
               select member_id from public.expense_payers      where expense_id = p_id union
               select member_id from public.expense_shares      where expense_id = p_id union
               select member_id from public.expense_item_shares where expense_id = p_id) n
             join public.group_members m on m.id = n.member_id
             where m.status <> 'active' and not (n.member_id = any(v_prev))) then
    raise exception 'someone who has left the group can''t be added to an expense' using errcode = '22023';
  end if;

  perform private.compute_expense_shares(p_id);
  perform private.assert_inactive_nets(p_group, v_before);
  return v_version;
end $$;

-- Locks the expense for an RPC after checking the caller may write its group.
-- Returns the stored row; raises 42501 when the caller isn't an active member of a
-- writable group, and 22023 when the expense doesn't exist.
create or replace function private.lock_expense_for_write(p_expense_id uuid)
returns public.expenses language plpgsql security definer set search_path = '' as $$
declare v_group uuid; v_cur public.expenses%rowtype;
begin
  if auth.uid() is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  select group_id into v_group from public.expenses where id = p_expense_id;
  if not found then
    raise exception 'expense not found' using errcode = '22023';
  end if;
  if not private.can_write(v_group) then
    raise exception 'not an active member of this group' using errcode = '42501';
  end if;
  perform private.lock_group(v_group);                -- serialise balance changes per group
  select * into v_cur from public.expenses where id = p_expense_id for update;
  return v_cur;
end $$;

-- ---------------------------------------------------------------------------
create or replace function public.save_expense(
  p_expense      jsonb,   -- {id, group_id, title, amount_minor, currency, category_key, spent_at, split_method,
                          --  payers:[{member_id, paid_minor}], shares:[{member_id, owed_minor, share_input}],
                          --  items:[{id, position, kind, split, name, amount_minor, category_key,
                          --          shares:[{member_id, weight, exact_minor}]}]}   (shared lines only, D24)
  p_base_version bigint,  -- null for a create
  p_mutation_id  uuid     -- outbox entry id; makes retries idempotent
) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  v_uid     uuid := auth.uid();
  v_id      uuid;
  v_group   uuid;
  v_stored  uuid;
  v_cur     public.expenses%rowtype;
  v_exists  boolean;
  v_version bigint;
  v_key     text;
begin
  if jsonb_typeof(p_expense) is distinct from 'object' then
    raise exception 'payload must be an object' using errcode = '22023';
  end if;
  for v_key in select jsonb_object_keys(p_expense) loop            -- allowlist: e.g. "note" is rejected
    if v_key not in ('id', 'group_id', 'title', 'amount_minor', 'currency', 'category_key', 'spent_at',
                 'split_method', 'payers', 'shares', 'items') then
      raise exception 'field % is not allowed', v_key using errcode = '22023';
    end if;
  end loop;
  -- nested allowlists too, so nothing (e.g. a "note") can hide inside a payer, share or item
  if exists (select 1 from jsonb_array_elements(coalesce(p_expense->'payers', '[]')) x, jsonb_object_keys(x) as kk(k)
             where k not in ('member_id', 'paid_minor'))
  or exists (select 1 from jsonb_array_elements(coalesce(p_expense->'shares', '[]')) x, jsonb_object_keys(x) as kk(k)
             where k not in ('member_id', 'owed_minor', 'share_input'))
  or exists (select 1 from jsonb_array_elements(coalesce(p_expense->'items', '[]')) x, jsonb_object_keys(x) as kk(k)
             where k not in ('id', 'position', 'kind', 'split', 'name', 'amount_minor', 'category_key', 'shares'))
  or exists (select 1 from jsonb_array_elements(coalesce(p_expense->'items', '[]')) i,
                           jsonb_array_elements(coalesce(i->'shares', '[]')) x, jsonb_object_keys(x) as kk(k)
             where k not in ('member_id', 'weight', 'exact_minor')) then
    raise exception 'nested field not allowed' using errcode = '22023';
  end if;
  -- size limits (§4.8), checked on the payload before anything is parsed or written
  if jsonb_array_length(coalesce(p_expense->'payers', '[]')) > private.cap('payers_per_expense') then
    perform private.over_limit('payers_per_expense');
  end if;
  if jsonb_array_length(coalesce(p_expense->'shares', '[]')) > private.cap('shares_per_expense') then
    perform private.over_limit('shares_per_expense');
  end if;
  if jsonb_array_length(coalesce(p_expense->'items', '[]')) > private.cap('items_per_expense') then
    perform private.over_limit('items_per_expense');
  end if;
  if (select coalesce(sum(jsonb_array_length(coalesce(i->'shares', '[]'))), 0)
        from jsonb_array_elements(coalesce(p_expense->'items', '[]')) i) > private.cap('item_shares_per_expense') then
    perform private.over_limit('item_shares_per_expense');
  end if;

  -- Explicit checks, because a definer function bypasses RLS:
  if v_uid is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  v_id    := (p_expense->>'id')::uuid;
  v_group := (p_expense->>'group_id')::uuid;
  if v_id is null or v_group is null then
    raise exception 'id and group_id are required' using errcode = '22023';
  end if;

  select group_id into v_stored from public.expenses where id = v_id;
  v_exists := found;
  if v_exists and v_stored is distinct from v_group then
    raise exception 'group_id is immutable' using errcode = '42501';
  end if;
  if not private.can_write(v_group) then      -- caller is an active member of a non-archived group
    raise exception 'not an active member of this group' using errcode = '42501';
  end if;
  perform private.lock_group(v_group);                -- serialise balance changes per group

  if v_exists then
    select * into v_cur from public.expenses where id = v_id for update;
    if v_cur.last_mutation_id = p_mutation_id then
      return jsonb_build_object('status', 'ok', 'version', v_cur.version);   -- retry of a save that succeeded
    end if;
    if v_cur.version is distinct from p_base_version then
      return jsonb_build_object('status', 'conflict', 'server', private.expense_snapshot(v_id));
    end if;
    if v_cur.deleted_at is not null then
      raise exception 'expense is deleted; restore it first' using errcode = '22023';
    end if;
    perform private.write_expense_revision(v_id);
  end if;

  v_version := private.apply_expense(p_expense, v_id, v_group, p_mutation_id, v_exists, false);
  return jsonb_build_object('status', 'ok', 'version', v_version);
end $$;

create or replace function public.delete_expense(p_expense_id uuid, p_base_version bigint, p_mutation_id uuid)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_cur public.expenses%rowtype; v_before jsonb;
begin
  v_cur := private.lock_expense_for_write(p_expense_id);
  if v_cur.last_mutation_id = p_mutation_id then
    return jsonb_build_object('status', 'ok', 'version', v_cur.version);
  end if;
  if v_cur.version is distinct from p_base_version then
    return jsonb_build_object('status', 'conflict', 'server', private.expense_snapshot(p_expense_id));
  end if;
  if v_cur.deleted_at is null then
    v_before := private.inactive_nets(v_cur.group_id);
    perform private.write_expense_revision(p_expense_id);
    update public.expenses
       set deleted_at = now(), deleted_by = auth.uid(), updated_by = auth.uid(), last_mutation_id = p_mutation_id
     where id = p_expense_id returning * into v_cur;
    perform private.assert_inactive_nets(v_cur.group_id, v_before);
  end if;
  return jsonb_build_object('status', 'ok', 'version', v_cur.version);
end $$;

create or replace function public.restore_expense(p_expense_id uuid, p_base_version bigint, p_mutation_id uuid)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_cur public.expenses%rowtype; v_before jsonb;
begin
  v_cur := private.lock_expense_for_write(p_expense_id);
  if v_cur.last_mutation_id = p_mutation_id then
    return jsonb_build_object('status', 'ok', 'version', v_cur.version);
  end if;
  if v_cur.version is distinct from p_base_version then
    return jsonb_build_object('status', 'conflict', 'server', private.expense_snapshot(p_expense_id));
  end if;
  if v_cur.deleted_at is not null then
    v_before := private.inactive_nets(v_cur.group_id);
    perform private.write_expense_revision(p_expense_id);
    update public.expenses
       set deleted_at = null, deleted_by = null, updated_by = auth.uid(), last_mutation_id = p_mutation_id
     where id = p_expense_id returning * into v_cur;
    perform private.assert_inactive_nets(v_cur.group_id, v_before);
  end if;
  return jsonb_build_object('status', 'ok', 'version', v_cur.version);
end $$;

-- Restores a revision as a NEW version (nothing is rewritten; logged as expense.reverted).
create or replace function public.revert_expense(p_expense_id uuid, p_revision_id bigint,
                                                 p_base_version bigint, p_mutation_id uuid)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_cur      public.expenses%rowtype;
  v_snapshot jsonb;
  v_version  bigint;
begin
  v_cur := private.lock_expense_for_write(p_expense_id);
  if v_cur.last_mutation_id = p_mutation_id then
    return jsonb_build_object('status', 'ok', 'version', v_cur.version);
  end if;
  if v_cur.version is distinct from p_base_version then
    return jsonb_build_object('status', 'conflict', 'server', private.expense_snapshot(p_expense_id));
  end if;
  select snapshot into v_snapshot from public.expense_revisions
   where id = p_revision_id and expense_id = p_expense_id;
  if not found then
    raise exception 'revision not found for this expense' using errcode = '22023';
  end if;

  perform private.write_expense_revision(p_expense_id);
  perform set_config('gawa.expense_event', 'reverted', true);
  v_version := private.apply_expense(v_snapshot - 'version' - 'deleted_at', p_expense_id, v_cur.group_id,
                                     p_mutation_id, true, true);
  perform set_config('gawa.expense_event', '', true);
  return jsonb_build_object('status', 'ok', 'version', v_version);
end $$;

revoke all on function
  private.allocate(bigint, uuid[], numeric[]), private.expense_snapshot(uuid),
  private.write_expense_revision(uuid), private.compute_expense_shares(uuid),
  private.apply_expense(jsonb, uuid, uuid, uuid, boolean, boolean), private.lock_expense_for_write(uuid),
  public.save_expense(jsonb, bigint, uuid), public.delete_expense(uuid, bigint, uuid),
  public.restore_expense(uuid, bigint, uuid), public.revert_expense(uuid, bigint, bigint, uuid)
  from public, anon, authenticated, service_role;
grant execute on function
  public.save_expense(jsonb, bigint, uuid), public.delete_expense(uuid, bigint, uuid),
  public.restore_expense(uuid, bigint, uuid), public.revert_expense(uuid, bigint, bigint, uuid)
  to authenticated;
