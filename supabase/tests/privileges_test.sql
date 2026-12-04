begin;
create extension if not exists pgtap with schema extensions;
select plan(7);

create temp view api_privs as
with api(role) as (values ('public'), ('anon'), ('authenticated'), ('service_role'))
-- tables, views, sequences (relacl null = owner only)
select format('%s.%s:%s:%s', n.nspname, c.relname, coalesce(r.rolname, 'public'), a.privilege_type) as priv
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
cross join lateral aclexplode(coalesce(c.relacl,
  acldefault(case when c.relkind = 'S' then 's'::"char" else 'r'::"char" end, c.relowner))) a
left join pg_roles r on r.oid = a.grantee
where n.nspname in ('public', 'private') and c.relkind in ('r', 'p', 'v', 'm', 'S', 'f')
  and coalesce(r.rolname, 'public') in (select role from api)
union all
-- column-level grants
select format('%s.%s.%s:%s:%s', n.nspname, c.relname, att.attname, coalesce(r.rolname, 'public'), a.privilege_type)
from pg_attribute att
join pg_class c on c.oid = att.attrelid
join pg_namespace n on n.oid = c.relnamespace
cross join lateral aclexplode(att.attacl) a
left join pg_roles r on r.oid = a.grantee
where n.nspname in ('public', 'private') and att.attnum > 0 and not att.attisdropped
  and coalesce(r.rolname, 'public') in (select role from api)
union all
-- functions (proacl null = the default: EXECUTE for PUBLIC)
select format('%s.%s():%s:%s', n.nspname, p.proname, coalesce(r.rolname, 'public'), a.privilege_type)
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
cross join lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
left join pg_roles r on r.oid = a.grantee
where n.nspname in ('public', 'private')
  and coalesce(r.rolname, 'public') in (select role from api);

-- 1. Exactly the reviewed privileges, nothing more
select set_eq('select priv from api_privs', array[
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
  'private.can_write():authenticated:EXECUTE'
], 'API roles hold exactly the reviewed privileges');

-- 2. Nothing for anon beyond keepalive, nothing at all for service_role
select is_empty($$ select priv from api_privs where priv like '%:anon:%' and priv <> 'public.keepalive():anon:EXECUTE' $$,
  'anon holds no privilege except EXECUTE on keepalive()');
select is_empty($$ select priv from api_privs where priv like '%:service_role:%' $$,
  'service_role holds no privilege on our objects');

-- 3. The private schema: usage for authenticated only, never CREATE
select schema_privs_are('private', 'authenticated', array['USAGE'], 'authenticated may only use the private schema');
select schema_privs_are('private', 'anon', array[]::text[], 'anon cannot use the private schema');

-- 4. Every security definer function pins its search_path (rules in §4.6). Event-trigger
--    functions the platform adds (e.g. public.rls_auto_enable on hosted projects) can't
--    be called directly and may pin pg_catalog instead (same rule as supabase/checks/).
select is_empty($$ select p.oid::regprocedure::text from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                   where n.nspname in ('public', 'private') and p.prosecdef
                     and not coalesce(p.proconfig @> array['search_path=""'], false)
                     and not (p.prorettype = 'event_trigger'::regtype
                              and coalesce(p.proconfig && array['search_path=pg_catalog', 'search_path=""'], false)) $$,
  'every security definer function sets search_path = ''''');

-- 5. RLS on every table in both schemas (even with the project setting ON)
select is_empty($$ select n.nspname, c.relname from pg_class c join pg_namespace n on n.oid = c.relnamespace
                   where n.nspname in ('public', 'private') and c.relkind in ('r', 'p') and not c.relrowsecurity $$,
  'RLS is enabled on every table');

select * from finish();
rollback;
