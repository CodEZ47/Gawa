-- Gawa server, migration 11: account deletion, step 1 of 2 (docs/supabase-design.md §11.3).
--
-- Deleting an account is done by the Edge Function `delete-account`
-- (supabase/functions/delete-account): it calls this RPC with the user's own JWT, then
-- deletes the auth user through the Auth admin API, with the service role key that
-- exists only as an Edge Function secret. Hosted projects may not let `postgres`
-- delete from auth.users, so the SQL side no longer tries.
--
-- This RPC only cleans up the caller's group data, and is safe to run twice:
--   * ownership passes to an active admin with an account, else to the longest-standing
--     active member with an account;
--   * every group the caller was active in that has no other active member with an
--     account left is ARCHIVED (read-only) instead of being left ownerless;
--   * the caller's memberships stay, so balances and history keep working, but become
--     "Deleted user" with no account and status `left` (no invite can take them over);
--   * the caller's invites are revoked and their invite-attempt log is deleted.
-- When the auth user is then deleted, profiles cascade and every *_by column is set null.

create or replace function public.delete_my_account()
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_uid      uuid := auth.uid();
  v_own      record;
  v_next     uuid;
  v_groups   uuid[];
  v_archived int;
begin
  if v_uid is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;

  select coalesce(array_agg(group_id), '{}') into v_groups
    from public.group_members where user_id = v_uid and status = 'active';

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

  -- groups with nobody left who could use them: archive rather than leave them ownerless
  update public.groups g set archived_at = now(), archived_by = v_uid
   where g.id = any(v_groups) and g.archived_at is null
     and not exists (select 1 from public.group_members m
                      where m.group_id = g.id and m.status = 'active' and m.user_id is not null);
  get diagnostics v_archived = row_count;

  update public.group_invites set revoked_at = now() where created_by = v_uid and revoked_at is null;
  delete from private.invite_attempts where user_id = v_uid;
  return jsonb_build_object('status', 'ok', 'archived_groups', v_archived);
end $$;

revoke all on function public.delete_my_account() from public, anon, authenticated, service_role;
grant execute on function public.delete_my_account() to authenticated;
