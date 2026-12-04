-- Gawa server, migration 13: lock down functions the Supabase platform puts in our
-- schemas (docs/supabase-design.md §5.2, "Objects we don't create").
--
-- public.rls_auto_enable() is created by the dashboard setting "Enable RLS on new
-- tables automatically", together with the event trigger `ensure_rls`
-- (ddl_command_end on CREATE TABLE / CREATE TABLE AS / SELECT INTO). It is SECURITY
-- DEFINER, owned by postgres, with the default ACL, so PUBLIC (hence anon and
-- authenticated) may EXECUTE it and the API lists it as /rest/v1/rpc/rls_auto_enable.
-- A direct call already fails ("trigger functions can only be called as triggers"),
-- but it shouldn't be callable at all.
--
-- Revoking EXECUTE doesn't affect the event trigger: Postgres checks EXECUTE only when
-- a function is called directly, never when it fires as a trigger (verified on the
-- local stack: with EXECUTE revoked, a table created by a role without EXECUTE still
-- got RLS enabled).
--
-- The local stack has no such function, so this does nothing there.
do $$
begin
  if to_regprocedure('public.rls_auto_enable()') is not null then
    revoke all on function public.rls_auto_enable() from public, anon, authenticated, service_role;
  end if;
end $$;
