-- Gawa server, migration 9: invites (docs/supabase-design.md §7).
-- Codes: 10 Crockford base32 characters (50 random bits), shown as XXXXX-XXXXX, shown
-- once to their creator. Only sha256(normalised code) is stored. Invalid attempts
-- RETURN a status instead of raising, so the logged attempt isn't rolled back and the
-- rate limit (10 failures per user per hour) works.

-- Normalise what a person typed: upper case, no dashes or spaces, and Crockford's
-- look-alikes (O -> 0, I and L -> 1) so a misread character still matches.
create or replace function private.invite_code_hash(p_code text)
returns bytea language sql immutable set search_path = '' as $$
  select extensions.digest(
           convert_to(translate(upper(replace(replace(btrim(coalesce(p_code, '')), '-', ''), ' ', '')),
                                'OIL', '011'), 'UTF8'),
           'sha256')
$$;

create or replace function private.invite_failures(p_user_id uuid)
returns int language sql stable security definer set search_path = '' as $$
  select count(*)::int from private.invite_attempts
   where user_id = p_user_id and not success and attempted_at > now() - interval '1 hour'
$$;

create or replace function private.log_invite_attempt(p_user_id uuid, p_success boolean)
returns void language sql security definer set search_path = '' as $$
  insert into private.invite_attempts (user_id, success) values (p_user_id, p_success);
$$;

-- The invite for a code, or nothing when it's unknown, revoked, expired, used up, its
-- group is archived, or its creator is no longer an active member allowed to invite
-- (all look the same to the caller).
create or replace function private.usable_invite(p_code text)
returns public.group_invites language sql stable security definer set search_path = '' as $$
  select i.* from public.group_invites i
  join public.groups g on g.id = i.group_id
  where i.code_hash = private.invite_code_hash(p_code)
    and i.revoked_at is null and i.expires_at > now()
    and (i.max_uses is null or i.use_count < i.max_uses)
    and g.archived_at is null
    and exists (select 1 from public.group_members c
                 where c.group_id = i.group_id and c.user_id = i.created_by and c.status = 'active'
                   and (c.role in ('owner', 'admin') or g.members_can_invite))
$$;

-- One invite attempt at a time per user, so a burst of parallel requests can't all
-- pass the failure count before any of them is logged.
create or replace function private.lock_invite_attempts(p_user_id uuid)
returns void language sql security definer set search_path = '' as $$
  select pg_advisory_xact_lock(hashtextextended('gawa.invite_attempts:' || p_user_id::text, 0));
$$;

create or replace function public.create_invite(p_group_id uuid, p_placeholder_member_id uuid default null,
                                                p_max_uses int default null,
                                                p_expires_in interval default interval '7 days')
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_alphabet constant text := '0123456789ABCDEFGHJKMNPQRSTVWXYZ';   -- Crockford base32 (no I L O U)
  v_bytes  bytea;
  v_n      bigint;
  v_code   text;
  v_inv    public.group_invites%rowtype;
  v_max    int := p_max_uses;
begin
  if auth.uid() is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  if not private.can_write(p_group_id)
     or not (private.is_group_admin(p_group_id)
             or (select members_can_invite from public.groups where id = p_group_id)) then
    raise exception 'not allowed to invite to this group' using errcode = '42501';
  end if;
  if p_expires_in is null or p_expires_in < interval '1 hour' or p_expires_in > interval '30 days' then
    raise exception 'expiry must be between 1 hour and 30 days' using errcode = '22023';
  end if;
  if p_placeholder_member_id is not null then
    if not exists (select 1 from public.group_members
                    where id = p_placeholder_member_id and group_id = p_group_id
                      and user_id is null and status = 'active') then
      raise exception 'not a placeholder in this group' using errcode = '22023';
    end if;
    v_max := 1;                                 -- a placeholder-bound invite is personal
  end if;

  for attempt in 1..5 loop
    v_bytes := extensions.gen_random_bytes(7);
    v_n := 0;
    for i in 0..6 loop
      v_n := v_n * 256 + get_byte(v_bytes, i);
    end loop;
    v_code := '';
    for i in 1..10 loop                          -- 10 x 5 = 50 random bits
      v_code := v_code || substr(v_alphabet, (v_n & 31)::int + 1, 1);
      v_n := v_n >> 5;
    end loop;
    begin
      insert into public.group_invites (group_id, created_by, code_hash, placeholder_member_id, max_uses, expires_at)
      values (p_group_id, auth.uid(), private.invite_code_hash(v_code), p_placeholder_member_id, v_max,
              now() + p_expires_in)
      returning * into v_inv;
      exit;
    exception when unique_violation then
      v_inv := null;                             -- astronomically unlikely; try another code
    end;
  end loop;
  if v_inv.id is null then
    raise exception 'could not create an invite code' using errcode = '55000';
  end if;

  return jsonb_build_object('status', 'ok', 'invite_id', v_inv.id,
                            'code', substr(v_code, 1, 5) || '-' || substr(v_code, 6, 5),
                            'expires_at', v_inv.expires_at, 'max_uses', v_inv.max_uses);
end $$;

-- What the joiner sees before accepting: nothing more than this.
create or replace function public.preview_invite(p_code text)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_uid uuid := auth.uid(); v_inv public.group_invites%rowtype;
begin
  if v_uid is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  perform private.lock_invite_attempts(v_uid);
  if private.invite_failures(v_uid) >= 10 then
    return jsonb_build_object('status', 'rate_limited');
  end if;
  v_inv := private.usable_invite(p_code);
  if v_inv.id is null then
    perform private.log_invite_attempt(v_uid, false);
    return jsonb_build_object('status', 'invalid');
  end if;
  perform private.log_invite_attempt(v_uid, true);
  return jsonb_build_object(
    'status', 'ok',
    'group_name', (select name from public.groups where id = v_inv.group_id),
    'member_count', (select count(*) from public.group_members where group_id = v_inv.group_id and status = 'active'),
    'inviter_display_name', (select display_name from public.group_members
                              where group_id = v_inv.group_id and user_id = v_inv.created_by),
    'placeholder_name', (select display_name from public.group_members where id = v_inv.placeholder_member_id));
end $$;

create or replace function public.accept_invite(p_code text, p_display_name text)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_uid    uuid := auth.uid();
  v_inv    public.group_invites%rowtype;
  v_member public.group_members%rowtype;
  v_name   text;
begin
  if v_uid is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  perform private.lock_invite_attempts(v_uid);
  if private.invite_failures(v_uid) >= 10 then
    return jsonb_build_object('status', 'rate_limited');
  end if;

  select * into v_inv from public.group_invites where id = (private.usable_invite(p_code)).id for update;
  if not found then
    perform private.log_invite_attempt(v_uid, false);
    return jsonb_build_object('status', 'invalid');
  end if;
  -- re-check everything under the row lock (a concurrent accept, revoke, removal or
  -- archive may have committed meanwhile)
  if (private.usable_invite(p_code)).id is distinct from v_inv.id then
    perform private.log_invite_attempt(v_uid, false);
    return jsonb_build_object('status', 'invalid');
  end if;

  v_name := left(coalesce(nullif(btrim(p_display_name), ''),
                          (select display_name from public.profiles where id = v_uid), 'Member'), 60);

  select * into v_member from public.group_members where group_id = v_inv.group_id and user_id = v_uid;
  if found then
    if v_member.status = 'active' then             -- already in: don't use up the invite
      perform private.log_invite_attempt(v_uid, true);
      return jsonb_build_object('status', 'already_member', 'group_id', v_inv.group_id, 'member_id', v_member.id);
    end if;
    if v_member.status = 'removed' and v_inv.created_at <= v_member.left_at then
      perform private.log_invite_attempt(v_uid, false);   -- an invite from before the removal
      return jsonb_build_object('status', 'invalid');
    end if;
    -- a returning member always comes back as a plain member, whatever role they had
    update public.group_members set status = 'active', left_at = null, joined_at = now(), role = 'member'
     where id = v_member.id returning * into v_member;
  elsif v_inv.placeholder_member_id is not null then
    v_member := null;
    update public.group_members
       set user_id = v_uid, joined_at = now(),
           display_name = coalesce(left(nullif(btrim(p_display_name), ''), 60), display_name)
     where id = v_inv.placeholder_member_id and user_id is null and status = 'active'
     returning * into v_member;
  else
    v_member := null;
  end if;

  if v_member.id is null then
    insert into public.group_members (id, group_id, user_id, display_name, role, status, joined_at, added_by)
    values (gen_random_uuid(), v_inv.group_id, v_uid, v_name, 'member', 'active', now(), v_inv.created_by)
    returning * into v_member;
  end if;

  update public.group_invites set use_count = use_count + 1 where id = v_inv.id;
  perform private.log_invite_attempt(v_uid, true);
  return jsonb_build_object('status', 'joined', 'group_id', v_inv.group_id, 'member_id', v_member.id);
end $$;

create or replace function public.revoke_invite(p_invite_id uuid)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_inv public.group_invites%rowtype;
begin
  if auth.uid() is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  select * into v_inv from public.group_invites where id = p_invite_id;
  if not found
     or not private.is_active_member(v_inv.group_id)
     or not (v_inv.created_by = auth.uid() or private.is_group_admin(v_inv.group_id)) then
    raise exception 'not allowed to revoke this invite' using errcode = '42501';
  end if;
  update public.group_invites set revoked_at = now() where id = p_invite_id and revoked_at is null;
  return jsonb_build_object('status', 'ok');
end $$;

revoke all on function
  private.invite_code_hash(text), private.invite_failures(uuid), private.log_invite_attempt(uuid, boolean),
  private.usable_invite(text), private.lock_invite_attempts(uuid),
  public.create_invite(uuid, uuid, int, interval), public.preview_invite(text),
  public.accept_invite(text, text), public.revoke_invite(uuid)
  from public, anon, authenticated, service_role;
grant execute on function
  public.create_invite(uuid, uuid, int, interval), public.preview_invite(text),
  public.accept_invite(text, text), public.revoke_invite(uuid)
  to authenticated;
