-- Gawa server, migration 12: size limits (docs/supabase-design.md §4.8).
--
-- The caps live in private.cap() (migration 1). Payers, shares and item lines are
-- checked on the payload by save_expense (migration 6). The caps below are enforced by
-- BEFORE triggers instead, because more than one path writes these rows (create_group,
-- accept_invite, a client inserting a placeholder directly under RLS, create_invite);
-- a trigger covers every path, including future RPCs. Each one takes the group lock
-- (or, for groups, a per-user advisory lock) first, so concurrent writes can't both
-- pass the count. Exceeding a cap raises 54000 with the cap's key as the HINT.

-- Members: at most N active members (accounts + placeholders) and M rows ever per group.
create or replace function private.enforce_member_limits() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'UPDATE' and (new.status <> 'active' or old.status = 'active') then
    return new;                                   -- only a (re)activation adds a member
  end if;
  perform private.lock_group(new.group_id);
  if tg_op = 'INSERT'
     and (select count(*) from public.group_members where group_id = new.group_id)
         >= private.cap('member_rows_per_group') then
    perform private.over_limit('member_rows_per_group');
  end if;
  if new.status = 'active'
     and (select count(*) from public.group_members
           where group_id = new.group_id and status = 'active' and id <> new.id)
         >= private.cap('active_members_per_group') then
    perform private.over_limit('active_members_per_group');
  end if;
  return new;
end $$;

create trigger group_members_limits before insert or update of status on public.group_members
  for each row execute function private.enforce_member_limits();

-- Groups: at most N created per user in any 24 hours (a retried create_group with the
-- same id returns early and doesn't insert, so it doesn't count).
create or replace function private.enforce_group_limits() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.created_by is null then
    return new;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('gawa.groups_created:' || new.created_by::text, 0));
  if (select count(*) from public.groups
       where created_by = new.created_by and created_at > now() - interval '24 hours')
     >= private.cap('groups_created_per_day') then
    perform private.over_limit('groups_created_per_day');
  end if;
  return new;
end $$;

create trigger groups_limits before insert on public.groups
  for each row execute function private.enforce_group_limits();

-- Invites: at most N open (usable) invites per group, and M created per group in any
-- 24 hours (so create + revoke can't grow the table without bound).
create or replace function private.enforce_invite_limits() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  perform private.lock_group(new.group_id);
  if new.revoked_at is null
     and (select count(*) from public.group_invites
       where group_id = new.group_id and revoked_at is null and expires_at > now()
         and (max_uses is null or use_count < max_uses))
     >= private.cap('open_invites_per_group') then
    perform private.over_limit('open_invites_per_group');
  end if;
  if (select count(*) from public.group_invites
       where group_id = new.group_id and created_at > now() - interval '24 hours')
     >= private.cap('invites_created_per_group_per_day') then
    perform private.over_limit('invites_created_per_group_per_day');
  end if;
  return new;
end $$;

create trigger group_invites_limits before insert on public.group_invites
  for each row execute function private.enforce_invite_limits();

revoke all on function private.enforce_member_limits(), private.enforce_group_limits(),
  private.enforce_invite_limits()
  from public, anon, authenticated, service_role;
