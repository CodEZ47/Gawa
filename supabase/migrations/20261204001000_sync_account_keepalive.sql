-- Gawa server, migration 10: device sync (§8.2), account deletion (§11.3), dev keepalive (§10.5).

-- §8.2 pull. SECURITY INVOKER: it runs as the caller, so RLS decides every row it returns.
-- p_since: the previous server_time (null = everything); 30 s overlap catches late commits.
-- sync_pull_group(group) is the same pull for one group, from the beginning.
create or replace function public.sync_pull(p_since timestamptz default null,
                                            p_last_activity_id bigint default 0,
                                            p_group_id uuid default null)
returns jsonb language sql stable security invoker set search_path = '' as $$
  with c as (
    select coalesce(p_since - interval '30 seconds', '-infinity'::timestamptz) as since
  ),
  ex as (
    select e.* from public.expenses e, c
    where e.updated_at > c.since and (p_group_id is null or e.group_id = p_group_id)
  ),
  act as (
    select a.* from public.activity a
    where a.id > coalesce(p_last_activity_id, 0) and (p_group_id is null or a.group_id = p_group_id)
    order by a.id
    limit 1001
  )
  select jsonb_build_object(
    'server_time', now(),
    'memberships', coalesce((select jsonb_agg(to_jsonb(m) order by m.group_id) from public.group_members m
                             where m.user_id = (select auth.uid())
                               and (p_group_id is null or m.group_id = p_group_id)), '[]'::jsonb),
    'groups', coalesce((select jsonb_agg(to_jsonb(g) order by g.id) from public.groups g, c
                        where g.updated_at > c.since and (p_group_id is null or g.id = p_group_id)), '[]'::jsonb),
    'members', coalesce((select jsonb_agg(to_jsonb(m) order by m.id) from public.group_members m, c
                         where m.updated_at > c.since and (p_group_id is null or m.group_id = p_group_id)), '[]'::jsonb),
    'expenses', coalesce((select jsonb_agg(to_jsonb(e) || jsonb_build_object(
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
        order by e.id) from ex e), '[]'::jsonb),
    'settlements', coalesce((select jsonb_agg(to_jsonb(s) order by s.id) from public.settlements s, c
                             where s.updated_at > c.since and (p_group_id is null or s.group_id = p_group_id)), '[]'::jsonb),
    'activity', coalesce((select jsonb_agg(to_jsonb(a) order by a.id)
                          from (select * from act order by id limit 1000) a), '[]'::jsonb),
    'activity_has_more', (select count(*) > 1000 from act)
  )
$$;

create or replace function public.sync_pull_group(p_group_id uuid)
returns jsonb language sql stable security invoker set search_path = '' as $$
  select public.sync_pull(null, 0, p_group_id)
$$;

-- §11.3 account deletion. Membership rows stay, so balances and history keep working;
-- they become "Deleted user" with no account, and are marked as having left so no
-- invite can take them over. Ownership passes to an admin, else the longest member.
-- Deleting auth.users cascades to profiles. (The public web deletion page and the
-- Edge Function variant come later, §11.3.)
create or replace function public.delete_my_account()
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := auth.uid();
  v_own record;
  v_next uuid;
begin
  if v_uid is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;

  for v_own in select id, group_id from public.group_members where user_id = v_uid and role = 'owner' loop
    select id into v_next from public.group_members
     where group_id = v_own.group_id and id <> v_own.id and status = 'active' and user_id is not null
     order by (role = 'admin') desc, joined_at nulls last, id
     limit 1;
    update public.group_members set role = 'member' where id = v_own.id;
    if v_next is not null then
      update public.group_members set role = 'owner' where id = v_next;
    end if;
  end loop;

  update public.group_members
     set user_id = null, display_name = 'Deleted user', role = 'member',
         status = case when status = 'active' then 'left'::public.member_status else status end,
         left_at = coalesce(left_at, now())
   where user_id = v_uid;

  delete from private.invite_attempts where user_id = v_uid;
  delete from auth.users where id = v_uid;
  return jsonb_build_object('status', 'ok');
end $$;

-- §10.5 development keepalive: reads nothing; the only function anon can call.
create or replace function public.keepalive() returns text
language sql stable security invoker set search_path = '' as $$ select 'ok'::text $$;

revoke all on function
  public.sync_pull(timestamptz, bigint, uuid), public.sync_pull_group(uuid),
  public.delete_my_account(), public.keepalive()
  from public, anon, authenticated, service_role;
grant execute on function
  public.sync_pull(timestamptz, bigint, uuid), public.sync_pull_group(uuid), public.delete_my_account()
  to authenticated;
grant execute on function public.keepalive() to anon;
