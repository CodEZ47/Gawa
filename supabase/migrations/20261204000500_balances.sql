-- Gawa server, migration 5: balances (docs/supabase-design.md §6).
-- The views are security_invoker, so RLS applies to whoever queries them.

-- §6.1 per-member net: Σ paid − Σ owed + Σ settlements made − Σ settlements received
create or replace view public.group_member_balances with (security_invoker = true) as
select group_id, currency, member_id, sum(amt)::bigint as net_minor
from (
  select e.group_id, e.currency, p.member_id,  p.paid_minor  as amt
    from public.expense_payers p join public.expenses e on e.id = p.expense_id where e.deleted_at is null
  union all
  select e.group_id, e.currency, s.member_id, -s.owed_minor
    from public.expense_shares s join public.expenses e on e.id = s.expense_id where e.deleted_at is null
  union all
  select group_id, currency, from_member_id,  amount_minor from public.settlements where deleted_at is null
  union all
  select group_id, currency, to_member_id,   -amount_minor from public.settlements where deleted_at is null
) t
group by group_id, currency, member_id;

-- §6.2 per-pair balances (a_owes_b_minor < 0 means b owes a)
create or replace view public.group_pair_balances with (security_invoker = true) as
with live as (
  select id, group_id, currency from public.expenses where deleted_at is null
),
nets as (
  select x.expense_id, x.member_id, sum(x.amt) as net
  from (select expense_id, member_id, paid_minor as amt from public.expense_payers
        union all
        select expense_id, member_id, -owed_minor from public.expense_shares) x
  group by x.expense_id, x.member_id
),
pos as (select expense_id, sum(net) as total_pos from nets where net > 0 group by expense_id),
flows as (
  select l.group_id, l.currency, d.member_id as debtor, c.member_id as creditor,
         (-d.net)::numeric * c.net / p.total_pos as amt
  from nets d
  join nets c on c.expense_id = d.expense_id and c.net > 0
  join pos  p on p.expense_id = d.expense_id
  join live l on l.id = d.expense_id
  where d.net < 0
  union all
  select group_id, currency, to_member_id, from_member_id, amount_minor::numeric
  from public.settlements where deleted_at is null
)
select group_id, currency,
       least(debtor, creditor)    as member_a,
       greatest(debtor, creditor) as member_b,
       round(sum(case when debtor < creditor then amt else -amt end))::bigint as a_owes_b_minor
from flows
group by 1, 2, 3, 4
having round(sum(case when debtor < creditor then amt else -amt end)) <> 0;

revoke all on public.group_member_balances, public.group_pair_balances
  from public, anon, authenticated, service_role;
grant select on public.group_member_balances, public.group_pair_balances to authenticated;

-- ---------------------------------------------------------------------------
-- Internal versions for the definer RPCs (leave / remove / archive / save_settlement).
-- They see every row of the group, whatever the caller's own visibility (§6.1).

create or replace function private.member_net(p_member_id uuid)
returns bigint language sql stable security definer set search_path = '' as $$
  select coalesce(sum(amt), 0)::bigint from (
    select p.paid_minor as amt from public.expense_payers p
      join public.expenses e on e.id = p.expense_id
     where p.member_id = p_member_id and e.deleted_at is null
    union all
    select -s.owed_minor from public.expense_shares s
      join public.expenses e on e.id = s.expense_id
     where s.member_id = p_member_id and e.deleted_at is null
    union all
    select amount_minor  from public.settlements where from_member_id = p_member_id and deleted_at is null
    union all
    select -amount_minor from public.settlements where to_member_id   = p_member_id and deleted_at is null
  ) t
$$;

-- How much p_debtor owes p_creditor directly (negative: the creditor owes the debtor),
-- leaving out one settlement (the one being edited), rounded like §6.2.
create or replace function private.pair_debt(p_group_id uuid, p_debtor uuid, p_creditor uuid, p_exclude uuid)
returns bigint language sql stable security definer set search_path = '' as $$
  with nets as (
    select x.expense_id, x.member_id, sum(x.amt) as net
    from (select p.expense_id, p.member_id, p.paid_minor as amt
            from public.expense_payers p join public.expenses e on e.id = p.expense_id
           where e.group_id = p_group_id and e.deleted_at is null
          union all
          select s.expense_id, s.member_id, -s.owed_minor
            from public.expense_shares s join public.expenses e on e.id = s.expense_id
           where e.group_id = p_group_id and e.deleted_at is null) x
    group by x.expense_id, x.member_id
  ),
  pos as (select expense_id, sum(net) as total_pos from nets where net > 0 group by expense_id),
  flows as (
    select d.member_id as debtor, c.member_id as creditor, (-d.net)::numeric * c.net / p.total_pos as amt
    from nets d
    join nets c on c.expense_id = d.expense_id and c.net > 0
    join pos  p on p.expense_id = d.expense_id
    where d.net < 0
    union all
    select to_member_id, from_member_id, amount_minor::numeric
    from public.settlements
    where group_id = p_group_id and deleted_at is null and id is distinct from p_exclude
  )
  select coalesce(round(sum(case when debtor = p_debtor then amt else -amt end)), 0)::bigint
  from flows
  where (debtor = p_debtor and creditor = p_creditor) or (debtor = p_creditor and creditor = p_debtor)
$$;

revoke all on function private.member_net(uuid), private.pair_debt(uuid, uuid, uuid, uuid)
  from public, anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
-- Serialises every balance-changing RPC per group (expenses, settlements, leave,
-- remove, archive), so a limit or zero-balance check can't race a concurrent write.
-- FOR NO KEY UPDATE conflicts with itself but not with foreign-key checks.
create or replace function private.lock_group(p_group_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  perform 1 from public.groups where id = p_group_id for no key update;
end $$;

-- Former members (left, removed, deleted accounts) can't act in the group, so no one
-- else may push their balance away from zero: their net may only stay the same or
-- move toward 0 (e.g. settling with a deleted account that still owes or is owed).
-- RPCs take inactive_nets() before writing and assert_inactive_nets() after.
create or replace function private.inactive_nets(p_group_id uuid)
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_object_agg(m.id, private.member_net(m.id)), '{}'::jsonb)
  from public.group_members m
  where m.group_id = p_group_id and m.status <> 'active'
$$;

create or replace function private.assert_inactive_nets(p_group_id uuid, p_before jsonb)
returns void language plpgsql security definer set search_path = '' as $$
declare v record; v_before bigint;
begin
  for v in select m.id, private.member_net(m.id) as net
             from public.group_members m
            where m.group_id = p_group_id and m.status <> 'active' loop
    v_before := coalesce((p_before->>(v.id::text))::bigint, 0);
    if not (v.net = v_before
            or (v_before > 0 and v.net >= 0 and v.net < v_before)
            or (v_before < 0 and v.net <= 0 and v.net > v_before)) then
      raise exception 'this would change the balance of someone who has left the group'
        using errcode = '23514';
    end if;
  end loop;
end $$;

revoke all on function private.lock_group(uuid), private.inactive_nets(uuid), private.assert_inactive_nets(uuid, jsonb)
  from public, anon, authenticated, service_role;
