-- supabase/checks/deleted_account.sql: READ-ONLY check after deleting a test
-- account in the app (docs/supabase-design.md §11.3). Writes nothing.
--
-- 1. BEFORE deleting, copy the test account's user id (Dashboard → Authentication
--    → Users) and paste it below in place of the zeros. Don't commit it.
-- 2. Delete the account in the app (Settings → Gawa account → Delete account).
-- 3. supabase db query --remote --read-only -f supabase/checks/deleted_account.sql
--
-- Clean = every row says ok. Only counts are printed, no personal values.
with target(uid) as (values ('00000000-0000-0000-0000-000000000000'::uuid)),
checks(name, bad) as (
  select 'auth user is gone',
         (select count(*) from auth.users u, target t where u.id = t.uid)
  union all
  select 'profile is gone',
         (select count(*) from public.profiles p, target t where p.id = t.uid)
  union all
  select 'no membership still points at the user',
         (select count(*) from public.group_members m, target t where m.user_id = t.uid)
  union all
  select 'no open invite created by the user',
         (select count(*) from public.group_invites i, target t
           where i.created_by = t.uid and i.revoked_at is null)
  union all
  select 'no invite attempts kept for the user',
         (select count(*) from private.invite_attempts a, target t where a.user_id = t.uid)
  union all
  -- invariants over every group (not only the test user's)
  select 'every unarchived group with a real member has an owner',
         (select count(*) from public.groups g
           where g.archived_at is null
             and exists (select 1 from public.group_members m
                          where m.group_id = g.id and m.status = 'active' and m.user_id is not null)
             and not exists (select 1 from public.group_members m
                              where m.group_id = g.id and m.role = 'owner'
                                and m.status = 'active' and m.user_id is not null))
  union all
  select 'no unarchived group is left with nobody who can use it',
         (select count(*) from public.groups g
           where g.archived_at is null
             and not exists (select 1 from public.group_members m
                              where m.group_id = g.id and m.status = 'active' and m.user_id is not null))
  union all
  select 'the target id was filled in',
         (select count(*) from target where uid = '00000000-0000-0000-0000-000000000000')
)
select case when bad = 0 then 'ok' else 'PROBLEM' end as status, name, bad as rows
  from checks order by (bad = 0), name;
