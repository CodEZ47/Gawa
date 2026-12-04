-- supabase/checks/api_privileges.sql: READ-ONLY drift check (docs/supabase-design.md §5.2).
--
-- Lists every privilege the API roles (PUBLIC, anon, authenticated, service_role) hold
-- on tables, views, sequences, columns and functions in the public and private
-- schemas, compared with the reviewed list, plus the other invariants of
-- privileges_test.sql. It writes nothing (no temp objects), so it runs in a read-only
-- transaction against any project:
--
--   supabase db query --remote --read-only -f supabase/checks/api_privileges.sql   # the linked project
--   supabase db query -f supabase/checks/api_privileges.sql                        # the local stack
--
-- One row per finding, problems first. status:
--   ok            a reviewed privilege that is present
--   NOT_REVIEWED  an API role holds a privilege that isn't on the list: drift, fix it
--   MISSING       a reviewed privilege is absent (a migration wasn't applied, or was undone)
--   PROBLEM       another invariant is broken (search_path, RLS, the private schema)
-- Clean = no row with a status other than "ok". CI runs it on the local stack and fails
-- on any such row, so this list and privileges_test.sql's list can't drift apart.
-- Keep the list identical to privileges_test.sql (test 1).
with api(role) as (values ('public'), ('anon'), ('authenticated'), ('service_role')),
reviewed(priv) as (select unnest(array[
  -- table and view SELECT
  'public.currencies:authenticated:SELECT', 'public.profiles:authenticated:SELECT',
  'public.groups:authenticated:SELECT', 'public.group_members:authenticated:SELECT',
  'public.expenses:authenticated:SELECT',
  'public.expense_payers:authenticated:SELECT', 'public.expense_shares:authenticated:SELECT',
  'public.expense_items:authenticated:SELECT', 'public.expense_item_shares:authenticated:SELECT',
  'public.expense_revisions:authenticated:SELECT', 'public.settlements:authenticated:SELECT',
  'public.activity:authenticated:SELECT',
  'public.group_member_balances:authenticated:SELECT', 'public.group_pair_balances:authenticated:SELECT',
  -- no table-level writes at all (D21)
  -- group_invites: every column except code_hash (column-level SELECT)
  'public.group_invites.id:authenticated:SELECT', 'public.group_invites.group_id:authenticated:SELECT',
  'public.group_invites.created_by:authenticated:SELECT', 'public.group_invites.placeholder_member_id:authenticated:SELECT',
  'public.group_invites.max_uses:authenticated:SELECT', 'public.group_invites.use_count:authenticated:SELECT',
  'public.group_invites.expires_at:authenticated:SELECT', 'public.group_invites.revoked_at:authenticated:SELECT',
  'public.group_invites.created_at:authenticated:SELECT',
  -- column-level writes
  'public.profiles.display_name:authenticated:UPDATE', 'public.profiles.avatar_url:authenticated:UPDATE',
  'public.profiles.default_currency:authenticated:UPDATE',
  'public.groups.name:authenticated:UPDATE', 'public.groups.color_hex:authenticated:UPDATE',
  'public.groups.currency:authenticated:UPDATE', 'public.groups.simplify_debts:authenticated:UPDATE',
  'public.groups.members_can_invite:authenticated:UPDATE',
  'public.group_members.id:authenticated:INSERT', 'public.group_members.group_id:authenticated:INSERT',
  'public.group_members.display_name:authenticated:INSERT',
  'public.group_members.display_name:authenticated:UPDATE',
  -- RPCs
  'public.save_expense():authenticated:EXECUTE', 'public.delete_expense():authenticated:EXECUTE',
  'public.restore_expense():authenticated:EXECUTE', 'public.revert_expense():authenticated:EXECUTE',
  'public.save_settlement():authenticated:EXECUTE', 'public.delete_settlement():authenticated:EXECUTE',
  'public.create_group():authenticated:EXECUTE', 'public.leave_group():authenticated:EXECUTE',
  'public.remove_member():authenticated:EXECUTE', 'public.set_member_role():authenticated:EXECUTE',
  'public.archive_group():authenticated:EXECUTE', 'public.unarchive_group():authenticated:EXECUTE',
  'public.create_invite():authenticated:EXECUTE', 'public.revoke_invite():authenticated:EXECUTE',
  'public.preview_invite():authenticated:EXECUTE', 'public.accept_invite():authenticated:EXECUTE',
  'public.sync_pull():authenticated:EXECUTE', 'public.sync_pull_group():authenticated:EXECUTE',
  'public.delete_my_account():authenticated:EXECUTE',
  'public.keepalive():anon:EXECUTE',
  -- private helpers called by policies and invoker RPCs
  'private.my_member():authenticated:EXECUTE', 'private.is_active_member():authenticated:EXECUTE',
  'private.is_any_member():authenticated:EXECUTE', 'private.is_group_admin():authenticated:EXECUTE',
  'private.group_is_writable():authenticated:EXECUTE', 'private.involved_in_expense():authenticated:EXECUTE',
  'private.my_left_at():authenticated:EXECUTE', 'private.shares_group_with():authenticated:EXECUTE',
  'private.can_write():authenticated:EXECUTE'])),
actual(priv) as (
  -- tables, views, sequences (relacl null = owner only)
  select format('%s.%s:%s:%s', n.nspname, c.relname, coalesce(r.rolname, 'public'), a.privilege_type)
  from pg_class c
  join pg_namespace n on n.oid = c.relnamespace
  cross join lateral aclexplode(coalesce(c.relacl,
    acldefault(case when c.relkind = 'S' then 's'::"char" else 'r'::"char" end, c.relowner))) a
  left join pg_roles r on r.oid = a.grantee
  where n.nspname in ('public', 'private') and c.relkind in ('r', 'p', 'v', 'm', 'S', 'f')
    and coalesce(r.rolname, 'public') in (select role from api)
  union
  -- column-level grants
  select format('%s.%s.%s:%s:%s', n.nspname, c.relname, att.attname, coalesce(r.rolname, 'public'), a.privilege_type)
  from pg_attribute att
  join pg_class c on c.oid = att.attrelid
  join pg_namespace n on n.oid = c.relnamespace
  cross join lateral aclexplode(att.attacl) a
  left join pg_roles r on r.oid = a.grantee
  where n.nspname in ('public', 'private') and att.attnum > 0 and not att.attisdropped
    and coalesce(r.rolname, 'public') in (select role from api)
  union
  -- functions (proacl null = the default: EXECUTE for PUBLIC)
  select format('%s.%s():%s:%s', n.nspname, p.proname, coalesce(r.rolname, 'public'), a.privilege_type)
  from pg_proc p
  join pg_namespace n on n.oid = p.pronamespace
  cross join lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
  left join pg_roles r on r.oid = a.grantee
  where n.nspname in ('public', 'private')
    and coalesce(r.rolname, 'public') in (select role from api)
),
findings(status, object) as (
  select case when r.priv is null then 'NOT_REVIEWED' else 'ok' end, a.priv
    from actual a left join reviewed r using (priv)
  union all
  select 'MISSING', r.priv from reviewed r where not exists (select 1 from actual a where a.priv = r.priv)
  union all
  -- every security definer function pins search_path to '' (event-trigger functions,
  -- which can't be called directly, may pin it to pg_catalog instead)
  select 'PROBLEM', 'security definer without search_path = '''': ' || p.oid::regprocedure::text
    from pg_proc p join pg_namespace n on n.oid = p.pronamespace
   where n.nspname in ('public', 'private') and p.prosecdef
     and not coalesce(p.proconfig @> array['search_path=""'], false)
     and not (p.prorettype = 'event_trigger'::regtype
              and coalesce(p.proconfig && array['search_path=pg_catalog', 'search_path=""'], false))
  union all
  select 'PROBLEM', 'RLS disabled: ' || n.nspname || '.' || c.relname
    from pg_class c join pg_namespace n on n.oid = c.relnamespace
   where n.nspname in ('public', 'private') and c.relkind in ('r', 'p') and not c.relrowsecurity
  union all
  -- the private schema: USAGE for authenticated only, nothing else for any API role
  select 'PROBLEM', format('private schema: %s holds %s', coalesce(r.rolname, 'public'), a.privilege_type)
    from pg_namespace n
    cross join lateral aclexplode(coalesce(n.nspacl, acldefault('n', n.nspowner))) a
    left join pg_roles r on r.oid = a.grantee
   where n.nspname = 'private' and coalesce(r.rolname, 'public') in (select role from api)
     and not (coalesce(r.rolname, 'public') = 'authenticated' and a.privilege_type = 'USAGE')
)
select status, object from findings
order by status = 'ok', status, object;
