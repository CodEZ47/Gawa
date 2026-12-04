-- Gawa server, migration 3: membership helpers, RLS policies, profile creation
-- (docs/supabase-design.md §3.3, §5.1, §5.3).
--
-- The helpers are security definer (owned by postgres, which owns the tables and
-- isn't subject to non-forced RLS), so policies on group_members can call them
-- without recursing. Each one answers only about the caller (auth.uid()).

create or replace function private.my_member(p_group_id uuid)
returns public.group_members language sql stable security definer set search_path = '' as $$
  select gm.* from public.group_members gm
  where gm.group_id = p_group_id and gm.user_id = (select auth.uid())
$$;

create or replace function private.is_active_member(p_group_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.group_members gm
                 where gm.group_id = p_group_id and gm.user_id = (select auth.uid())
                   and gm.status = 'active')
$$;

create or replace function private.is_any_member(p_group_id uuid)        -- active, left or removed
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.group_members gm
                 where gm.group_id = p_group_id and gm.user_id = (select auth.uid()))
$$;

create or replace function private.is_group_admin(p_group_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.group_members gm
                 where gm.group_id = p_group_id and gm.user_id = (select auth.uid())
                   and gm.status = 'active' and gm.role in ('owner', 'admin'))
$$;

create or replace function private.group_is_writable(p_group_id uuid)    -- only for groups I'm in
returns boolean language sql stable security definer set search_path = '' as $$
  select private.is_any_member(p_group_id)
     and exists (select 1 from public.groups g where g.id = p_group_id and g.archived_at is null)
$$;

create or replace function private.involved_in_expense(p_expense_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.group_members gm
    where gm.user_id = (select auth.uid())
      and (exists (select 1 from public.expense_payers p where p.expense_id = p_expense_id and p.member_id = gm.id)
        or exists (select 1 from public.expense_shares s where s.expense_id = p_expense_id and s.member_id = gm.id)))
$$;

create or replace function private.my_left_at(p_group_id uuid)
returns timestamptz language sql stable security definer set search_path = '' as $$
  select gm.left_at from public.group_members gm
  where gm.group_id = p_group_id and gm.user_id = (select auth.uid())
$$;

create or replace function private.shares_group_with(p_user_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.group_members a
                 join public.group_members b on b.group_id = a.group_id
                 where a.user_id = (select auth.uid()) and b.user_id = p_user_id)
$$;

create or replace function private.can_write(p_group_id uuid)            -- active member + not archived
returns boolean language sql stable security definer set search_path = '' as $$
  select private.is_active_member(p_group_id) and private.group_is_writable(p_group_id)
$$;

revoke all on function
  private.my_member(uuid), private.is_active_member(uuid), private.is_any_member(uuid),
  private.is_group_admin(uuid), private.group_is_writable(uuid), private.involved_in_expense(uuid),
  private.my_left_at(uuid), private.shares_group_with(uuid), private.can_write(uuid)
  from public, anon, authenticated, service_role;
grant execute on function
  private.my_member(uuid), private.is_active_member(uuid), private.is_any_member(uuid),
  private.is_group_admin(uuid), private.group_is_writable(uuid), private.involved_in_expense(uuid),
  private.my_left_at(uuid), private.shares_group_with(uuid), private.can_write(uuid)
  to authenticated;

-- ---------------------------------------------------------------------------
-- Policies (§5.3). Writes to expenses, their children, revisions, settlements and
-- activity have no policies and no grants: only the definer RPCs write them (D21).

-- profiles
create policy profiles_select on public.profiles for select to authenticated
  using (id = (select auth.uid()) or private.shares_group_with(id));
create policy profiles_update on public.profiles for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

-- groups (created via create_group; archive via RPC)
create policy groups_select on public.groups for select to authenticated
  using (private.is_any_member(id));
create policy groups_update on public.groups for update to authenticated
  using (private.is_group_admin(id) and private.can_write(id))
  with check (private.is_group_admin(id) and private.can_write(id));

-- group_members
create policy members_select on public.group_members for select to authenticated
  using (private.is_any_member(group_id));
create policy members_insert_placeholder on public.group_members for insert to authenticated
  with check (private.can_write(group_id) and user_id is null and role = 'member' and status = 'active');
-- my own name, or an active placeholder's (not a "Deleted user" row, which has status left)
create policy members_update_name on public.group_members for update to authenticated
  using (private.can_write(group_id) and (user_id = (select auth.uid()) or (user_id is null and status = 'active')))
  with check (private.can_write(group_id) and (user_id = (select auth.uid()) or (user_id is null and status = 'active')));

-- group_invites (create / revoke / accept via RPC)
create policy invites_select on public.group_invites for select to authenticated
  using (private.is_active_member(group_id)
         and (private.is_group_admin(group_id) or created_by = (select auth.uid())));

-- expenses and children: active members read all; former members only their own
create policy expenses_select on public.expenses for select to authenticated
  using (private.is_active_member(group_id)
         or (private.is_any_member(group_id) and private.involved_in_expense(id)));
create policy payers_select on public.expense_payers for select to authenticated
  using (private.is_active_member(group_id)
         or (private.is_any_member(group_id) and private.involved_in_expense(expense_id)));
create policy shares_select on public.expense_shares for select to authenticated
  using (private.is_active_member(group_id)
         or (private.is_any_member(group_id) and private.involved_in_expense(expense_id)));
create policy items_select on public.expense_items for select to authenticated
  using (private.is_active_member(group_id)
         or (private.is_any_member(group_id) and private.involved_in_expense(expense_id)));
create policy item_shares_select on public.expense_item_shares for select to authenticated
  using (private.is_active_member(group_id)
         or (private.is_any_member(group_id) and private.involved_in_expense(expense_id)));
create policy revisions_select on public.expense_revisions for select to authenticated
  using (private.is_active_member(group_id)
         or (private.is_any_member(group_id) and private.involved_in_expense(expense_id)));

-- settlements: former members see only the ones they're part of
create policy settlements_select on public.settlements for select to authenticated
  using (private.is_active_member(group_id)
         or (private.is_any_member(group_id)
             and (private.my_member(group_id)).id in (from_member_id, to_member_id)));

-- activity: former members see it up to when they left
create policy activity_select on public.activity for select to authenticated
  using (private.is_active_member(group_id)
         or (private.is_any_member(group_id) and created_at <= private.my_left_at(group_id)));

-- ---------------------------------------------------------------------------
-- Profiles are created with the account (§3.3). Only a display name is copied:
-- Google's full name, or the part of the email before the @. Never the email itself.
create or replace function private.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  v_name text := left(btrim(coalesce(
                   nullif(btrim(new.raw_user_meta_data->>'full_name'), ''),
                   nullif(btrim(new.raw_user_meta_data->>'name'), ''),
                   nullif(split_part(coalesce(new.email, ''), '@', 1), ''),
                   'Gawa user')), 60);
begin
  insert into public.profiles (id, display_name) values (new.id, coalesce(nullif(v_name, ''), 'Gawa user'))
  on conflict (id) do nothing;
  return new;
end $$;
revoke all on function private.handle_new_user() from public, anon, authenticated, service_role;

create trigger on_auth_user_created after insert on auth.users
  for each row execute function private.handle_new_user();
