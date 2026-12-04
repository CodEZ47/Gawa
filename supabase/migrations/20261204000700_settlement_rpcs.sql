-- Gawa server, migration 7: settlements (docs/supabase-design.md §4.4, §4.6, §5.4, D19, D21).
-- Payments and forgiveness are written only through these definer RPCs.

create or replace function private.settlement_snapshot(p_id uuid)
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'id', s.id, 'group_id', s.group_id, 'kind', s.kind, 'from_member_id', s.from_member_id,
    'to_member_id', s.to_member_id, 'amount_minor', s.amount_minor, 'currency', s.currency,
    'settled_at', s.settled_at, 'method', s.method, 'created_by', s.created_by,
    'version', s.version, 'deleted_at', s.deleted_at)
  from public.settlements s where s.id = p_id
$$;

create or replace function public.save_settlement(
  p_settlement   jsonb,   -- {id, group_id, kind, from_member_id, to_member_id, amount_minor, currency, settled_at, method}
  p_base_version bigint,  -- null for a create
  p_mutation_id  uuid
) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  v_uid      uuid := auth.uid();
  v_id       uuid;
  v_group    uuid;
  v_stored   uuid;
  v_exists   boolean;
  v_cur      public.settlements%rowtype;
  v_me       public.group_members%rowtype;
  v_admin    boolean;
  v_from     public.group_members%rowtype;
  v_to       public.group_members%rowtype;
  v_kind     public.settlement_kind;
  v_amount   bigint;
  v_limit    bigint;
  v_net_from bigint;
  v_net_to   bigint;
  v_simplify boolean;
  v_version  bigint;
  v_before   jsonb;
  v_key      text;
begin
  if jsonb_typeof(p_settlement) is distinct from 'object' then
    raise exception 'payload must be an object' using errcode = '22023';
  end if;
  for v_key in select jsonb_object_keys(p_settlement) loop
    if v_key not in ('id', 'group_id', 'kind', 'from_member_id', 'to_member_id', 'amount_minor',
                 'currency', 'settled_at', 'method') then
      raise exception 'field % is not allowed', v_key using errcode = '22023';
    end if;
  end loop;

  if v_uid is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  v_id     := (p_settlement->>'id')::uuid;
  v_group  := (p_settlement->>'group_id')::uuid;
  v_kind   := coalesce(p_settlement->>'kind', 'payment')::public.settlement_kind;
  v_amount := (p_settlement->>'amount_minor')::bigint;
  if v_id is null or v_group is null or v_amount is null then
    raise exception 'id, group_id and amount_minor are required' using errcode = '22023';
  end if;

  select group_id into v_stored from public.settlements where id = v_id;
  v_exists := found;
  if v_exists and v_stored is distinct from v_group then
    raise exception 'group_id is immutable' using errcode = '42501';
  end if;
  if not private.can_write(v_group) then
    raise exception 'not an active member of this group' using errcode = '42501';
  end if;
  perform private.lock_group(v_group);              -- serialise balance changes per group
  v_before := private.inactive_nets(v_group);
  v_me    := private.my_member(v_group);
  v_admin := private.is_group_admin(v_group);

  if v_exists then
    select * into v_cur from public.settlements where id = v_id for update;
    if v_cur.last_mutation_id = p_mutation_id then
      return jsonb_build_object('status', 'ok', 'version', v_cur.version);
    end if;
    if v_cur.version is distinct from p_base_version then
      return jsonb_build_object('status', 'conflict', 'server', private.settlement_snapshot(v_id));
    end if;
    if v_cur.deleted_at is not null then
      raise exception 'settlement is deleted' using errcode = '22023';
    end if;
    if v_cur.created_by is distinct from v_uid and not v_admin then
      raise exception 'only its creator or an admin can edit a settlement' using errcode = '42501';
    end if;
  end if;

  select * into v_from from public.group_members
   where id = (p_settlement->>'from_member_id')::uuid and group_id = v_group;
  if not found then raise exception 'from_member_id is not in this group' using errcode = '23503'; end if;
  select * into v_to from public.group_members
   where id = (p_settlement->>'to_member_id')::uuid and group_id = v_group;
  if not found then raise exception 'to_member_id is not in this group' using errcode = '23503'; end if;

  -- §5.4 / D19: who may record what
  if v_kind = 'payment' then
    if v_me.id not in (v_from.id, v_to.id) and not v_admin then
      raise exception 'a payment is recorded by the payer, the receiver or an admin' using errcode = '42501';
    end if;
  else
    -- an admin acting for a placeholder creditor may not forgive their own debt to it
    if not (v_me.id = v_to.id or (v_admin and v_to.user_id is null and v_from.id <> v_me.id)) then
      raise exception 'only the creditor can forgive (or an admin, for a placeholder creditor)'
        using errcode = '42501';
    end if;
  end if;

  -- The amount must not exceed what the debtor owes the creditor (the edited settlement
  -- itself left out). With simplified debts, a suggested PAYMENT can go between two
  -- people without a direct debt, so it may also go up to what the debtor owes overall
  -- and the creditor is owed overall. Forgiveness is always limited to the direct debt.
  v_limit := private.pair_debt(v_group, v_from.id, v_to.id, case when v_exists then v_id end);
  select simplify_debts into v_simplify from public.groups where id = v_group;
  if v_simplify and v_kind = 'payment' then
    v_net_from := private.member_net(v_from.id);
    v_net_to   := private.member_net(v_to.id);
    if v_exists then           -- undo the edited settlement's own effect on both nets
      v_net_from := v_net_from - case when v_cur.from_member_id = v_from.id then v_cur.amount_minor
                                      when v_cur.to_member_id   = v_from.id then -v_cur.amount_minor else 0 end;
      v_net_to   := v_net_to   - case when v_cur.from_member_id = v_to.id   then v_cur.amount_minor
                                      when v_cur.to_member_id   = v_to.id   then -v_cur.amount_minor else 0 end;
    end if;
    v_limit := greatest(v_limit, least(-v_net_from, v_net_to));
  end if;
  if v_amount > v_limit then
    raise exception 'amount % is more than the % owed', v_amount, greatest(v_limit, 0) using errcode = '23514';
  end if;

  if v_exists then
    update public.settlements set
      kind = v_kind, from_member_id = v_from.id, to_member_id = v_to.id, amount_minor = v_amount,
      currency = p_settlement->>'currency', settled_at = (p_settlement->>'settled_at')::timestamptz,
      method = p_settlement->>'method', last_mutation_id = p_mutation_id
    where id = v_id returning version into v_version;
  else
    insert into public.settlements (id, group_id, kind, from_member_id, to_member_id, amount_minor, currency,
                                    settled_at, method, created_by, last_mutation_id)
    values (v_id, v_group, v_kind, v_from.id, v_to.id, v_amount, p_settlement->>'currency',
            (p_settlement->>'settled_at')::timestamptz, p_settlement->>'method', v_uid, p_mutation_id)
    returning version into v_version;
  end if;
  perform private.assert_inactive_nets(v_group, v_before);
  return jsonb_build_object('status', 'ok', 'version', v_version);
end $$;

create or replace function public.delete_settlement(p_settlement_id uuid, p_base_version bigint, p_mutation_id uuid)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_group uuid; v_cur public.settlements%rowtype; v_before jsonb;
begin
  if auth.uid() is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  select group_id into v_group from public.settlements where id = p_settlement_id;
  if not found then
    raise exception 'settlement not found' using errcode = '22023';
  end if;
  if not private.can_write(v_group) then
    raise exception 'not an active member of this group' using errcode = '42501';
  end if;
  perform private.lock_group(v_group);
  select * into v_cur from public.settlements where id = p_settlement_id for update;
  if v_cur.last_mutation_id = p_mutation_id then
    return jsonb_build_object('status', 'ok', 'version', v_cur.version);
  end if;
  if v_cur.version is distinct from p_base_version then
    return jsonb_build_object('status', 'conflict', 'server', private.settlement_snapshot(p_settlement_id));
  end if;
  if v_cur.created_by is distinct from auth.uid() and not private.is_group_admin(v_group) then
    raise exception 'only its creator or an admin can delete a settlement' using errcode = '42501';
  end if;
  if v_cur.deleted_at is null then
    v_before := private.inactive_nets(v_group);
    update public.settlements
       set deleted_at = now(), deleted_by = auth.uid(), last_mutation_id = p_mutation_id
     where id = p_settlement_id returning * into v_cur;
    perform private.assert_inactive_nets(v_group, v_before);
  end if;
  return jsonb_build_object('status', 'ok', 'version', v_cur.version);
end $$;

revoke all on function
  private.settlement_snapshot(uuid), public.save_settlement(jsonb, bigint, uuid),
  public.delete_settlement(uuid, bigint, uuid)
  from public, anon, authenticated, service_role;
grant execute on function
  public.save_settlement(jsonb, bigint, uuid), public.delete_settlement(uuid, bigint, uuid)
  to authenticated;
