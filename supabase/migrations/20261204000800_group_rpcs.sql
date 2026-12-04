-- Gawa server, migration 8: groups and membership (docs/supabase-design.md §4.6, §5.4).
-- Roles, status, archiving and membership changes only happen here (column grants
-- keep them out of direct updates).

create or replace function public.create_group(p_id uuid, p_name text, p_color_hex text, p_currency text,
                                               p_my_display_name text)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_uid    uuid := auth.uid();
  v_group  public.groups%rowtype;
  v_member uuid;
  v_name   text;
begin
  if v_uid is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  if p_id is null then
    raise exception 'id is required' using errcode = '22023';
  end if;

  select * into v_group from public.groups where id = p_id;
  if found then
    -- a retry of my own create is fine; anything else is someone else's id
    select id into v_member from public.group_members where group_id = p_id and user_id = v_uid and role = 'owner';
    if v_group.created_by = v_uid and v_member is not null then
      return jsonb_build_object('status', 'ok', 'group_id', p_id, 'member_id', v_member, 'version', v_group.version);
    end if;
    raise exception 'group id already in use' using errcode = '42501';
  end if;

  v_name := coalesce(nullif(btrim(p_my_display_name), ''),
                     (select display_name from public.profiles where id = v_uid), 'Me');

  insert into public.groups (id, name, color_hex, currency, created_by)
  values (p_id, p_name, p_color_hex, p_currency, v_uid)
  returning * into v_group;

  insert into public.group_members (id, group_id, user_id, display_name, role, status, joined_at, added_by)
  values (gen_random_uuid(), p_id, v_uid, left(v_name, 60), 'owner', 'active', now(), v_uid)
  returning id into v_member;

  return jsonb_build_object('status', 'ok', 'group_id', p_id, 'member_id', v_member, 'version', v_group.version);
end $$;

-- Leaving is refused unless my net balance is 0; the owner hands over ownership first
-- (unless nobody else with an account is still in the group: then the group is
-- archived, as for a deleted account). Leaving drops any admin role, so a later
-- rejoin starts as a plain member, and revokes the invites I created there.
create or replace function public.leave_group(p_group_id uuid)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_me public.group_members%rowtype; v_net bigint;
begin
  if auth.uid() is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  v_me := private.my_member(p_group_id);
  if v_me.id is null or v_me.status <> 'active' then
    raise exception 'not an active member of this group' using errcode = '42501';
  end if;
  perform private.lock_group(p_group_id);
  if v_me.role = 'owner' and exists (
       select 1 from public.group_members
        where group_id = p_group_id and id <> v_me.id and status = 'active' and user_id is not null) then
    raise exception 'hand over ownership before leaving' using errcode = '42501';
  end if;
  v_net := private.member_net(v_me.id);
  if v_net <> 0 then
    raise exception 'settle up first: your balance is %', v_net using errcode = '23514';
  end if;
  update public.group_members set status = 'left', left_at = now(), role = 'member' where id = v_me.id;
  update public.group_invites set revoked_at = now()
   where group_id = p_group_id and created_by = auth.uid() and revoked_at is null;
  if v_me.role = 'owner' then        -- only possible when no one with an account is left
    update public.groups set archived_at = now(), archived_by = auth.uid()
     where id = p_group_id and archived_at is null;
  end if;
  return jsonb_build_object('status', 'ok');
end $$;

create or replace function public.remove_member(p_member_id uuid)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_target public.group_members%rowtype; v_net bigint;
begin
  if auth.uid() is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  select * into v_target from public.group_members where id = p_member_id;
  if not found or not (private.is_group_admin(v_target.group_id) and private.can_write(v_target.group_id)) then
    raise exception 'only an admin can remove members' using errcode = '42501';
  end if;
  if v_target.user_id = auth.uid() then
    raise exception 'use leave_group to leave' using errcode = '22023';
  end if;
  if v_target.role = 'owner' then
    raise exception 'the owner can''t be removed' using errcode = '42501';
  end if;
  if v_target.status <> 'active' then
    raise exception 'member is not active' using errcode = '22023';
  end if;
  perform private.lock_group(v_target.group_id);
  v_net := private.member_net(v_target.id);
  if v_net <> 0 then
    raise exception 'settle up first: their balance is %', v_net using errcode = '23514';
  end if;
  update public.group_members set status = 'removed', left_at = now(), role = 'member' where id = v_target.id;
  if v_target.user_id is not null then           -- their invites stop working
    update public.group_invites set revoked_at = now()
     where group_id = v_target.group_id and created_by = v_target.user_id and revoked_at is null;
  end if;
  return jsonb_build_object('status', 'ok');
end $$;

-- Owner/admin rules: admins promote or demote members and admins (never the owner);
-- only the owner can hand over ownership, and then becomes an admin.
create or replace function public.set_member_role(p_member_id uuid, p_role public.member_role)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_target public.group_members%rowtype; v_me public.group_members%rowtype;
begin
  if auth.uid() is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  select * into v_target from public.group_members where id = p_member_id;
  if not found or not (private.is_group_admin(v_target.group_id) and private.can_write(v_target.group_id)) then
    raise exception 'only an admin can change roles' using errcode = '42501';
  end if;
  v_me := private.my_member(v_target.group_id);
  if v_target.status <> 'active' or v_target.user_id is null then
    raise exception 'roles are only for active members with an account' using errcode = '22023';
  end if;
  if v_target.role = p_role then
    return jsonb_build_object('status', 'ok');
  end if;

  if p_role = 'owner' then
    if v_me.role <> 'owner' then
      raise exception 'only the owner can hand over ownership' using errcode = '42501';
    end if;
    update public.group_members set role = 'admin' where id = v_me.id;
    update public.group_members set role = 'owner' where id = v_target.id;
  elsif v_target.role = 'owner' then
    if v_target.id = v_me.id then
      raise exception 'hand over ownership instead' using errcode = '22023';
    end if;
    raise exception 'the owner''s role can''t be changed' using errcode = '42501';
  else
    update public.group_members set role = p_role where id = v_target.id;
  end if;
  return jsonb_build_object('status', 'ok');
end $$;

create or replace function public.archive_group(p_group_id uuid)
returns jsonb language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  if not (private.is_group_admin(p_group_id) and private.can_write(p_group_id)) then
    raise exception 'only an admin can archive an active group' using errcode = '42501';
  end if;
  perform private.lock_group(p_group_id);
  if exists (select 1 from public.group_members m
              where m.group_id = p_group_id and private.member_net(m.id) <> 0) then
    raise exception 'every balance must be 0 before archiving' using errcode = '23514';
  end if;
  update public.groups set archived_at = now(), archived_by = auth.uid() where id = p_group_id;
  return jsonb_build_object('status', 'ok');
end $$;

create or replace function public.unarchive_group(p_group_id uuid)
returns jsonb language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  if not private.is_group_admin(p_group_id) then
    raise exception 'only an admin can unarchive' using errcode = '42501';
  end if;
  update public.groups set archived_at = null, archived_by = null
   where id = p_group_id and archived_at is not null;
  return jsonb_build_object('status', 'ok');
end $$;

revoke all on function
  public.create_group(uuid, text, text, text, text), public.leave_group(uuid), public.remove_member(uuid),
  public.set_member_role(uuid, public.member_role), public.archive_group(uuid), public.unarchive_group(uuid)
  from public, anon, authenticated, service_role;
grant execute on function
  public.create_group(uuid, text, text, text, text), public.leave_group(uuid), public.remove_member(uuid),
  public.set_member_role(uuid, public.member_role), public.archive_group(uuid), public.unarchive_group(uuid)
  to authenticated;
