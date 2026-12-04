-- Gawa server, migration 1: foundation (docs/supabase-design.md §4.1-4.3, §5.2).
--
-- Privilege rules for EVERY migration (§5.2): don't rely on the project settings.
--   * every table: enable RLS in the migration that creates it;
--   * every table/view: revoke all from public, anon, authenticated, service_role,
--     then grant exactly what §5.2 lists, to authenticated only;
--   * every function: revoke all from public, anon, authenticated, service_role,
--     then grant EXECUTE by name. (Postgres grants EXECUTE to PUBLIC on every new
--     function, and per-schema default privileges can't take that away.)
-- supabase/tests/privileges_test.sql checks the exact result.

-- Backstop: objects that `postgres` (our migrations) creates later in these schemas
-- get no automatic grants. Per-schema defaults can only remove what was granted per
-- schema (e.g. Supabase's own defaults for anon/authenticated/service_role); the
-- global EXECUTE-to-PUBLIC default for functions is removed per function instead.
create schema if not exists private;          -- not exposed through the Data API

alter default privileges for role postgres in schema public, private
  revoke all on tables    from public, anon, authenticated, service_role;
alter default privileges for role postgres in schema public, private
  revoke all on sequences from public, anon, authenticated, service_role;
alter default privileges for role postgres in schema public, private
  revoke all on functions from public, anon, authenticated, service_role;

revoke all on schema private from public, anon, authenticated, service_role;
grant usage on schema private to authenticated;   -- policies call the helpers in §5.1

create extension if not exists pgcrypto with schema extensions;   -- digest(), gen_random_bytes()

-- §4.3 types
create type public.member_role     as enum ('owner', 'admin', 'member');
create type public.member_status   as enum ('active', 'left', 'removed');
create type public.split_method    as enum ('equal', 'exact', 'percent', 'shares', 'itemized');
create type public.settlement_kind as enum ('payment', 'forgiveness');
create type public.item_kind       as enum ('item', 'tax', 'tip', 'service', 'discount');
create type public.item_split      as enum ('equal', 'shares', 'exact', 'proportional');

-- §4.2 fixed, language-neutral shared category keys
create domain public.shared_category as text
  check (value in ('food', 'transport', 'rent', 'utilities', 'entertainment', 'other'));

-- §4.1 money: bigint minor units + ISO-4217 code
create table public.currencies (
  code        char(3) primary key check (code ~ '^[A-Z]{3}$'),
  minor_unit  smallint not null check (minor_unit between 0 and 4)
);
alter table public.currencies enable row level security;
revoke all on public.currencies from public, anon, authenticated, service_role;
grant select on public.currencies to authenticated;
create policy currencies_read on public.currencies for select to authenticated using (true);

insert into public.currencies (code, minor_unit) values
  ('RWF', 0), ('UGX', 0), ('BIF', 0), ('KES', 2), ('TZS', 2), ('USD', 2), ('EUR', 2), ('GBP', 2);

-- §4.3 shared trigger function: updated_at, version, immutable group_id / created_by
create or replace function private.touch_row() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := clock_timestamp();
  if tg_op = 'UPDATE' then
    new.version    := old.version + 1;
    new.created_at := old.created_at;
    if to_jsonb(new) ? 'group_id'
       and (to_jsonb(new)->>'group_id') is distinct from (to_jsonb(old)->>'group_id') then
      raise exception 'group_id is immutable' using errcode = '42501';
    end if;
    if to_jsonb(new) ? 'created_by'
       and (to_jsonb(new)->>'created_by') is distinct from (to_jsonb(old)->>'created_by')
       -- only a deleted account (on delete set null) may clear it
       and (to_jsonb(new)->>'created_by') is not null then
      raise exception 'created_by is immutable' using errcode = '42501';
    end if;
  end if;
  return new;
end $$;
revoke all on function private.touch_row() from public, anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
-- Size limits (docs/supabase-design.md §4.8), in one place. Exceeding one raises
-- 54000 (program_limit_exceeded) with the key as the HINT, so the app can match on
-- it: "limit reached: <key> (max <n>)".
create or replace function private.cap(p_key text)
returns int language sql immutable set search_path = '' as $$
  select case p_key
    when 'active_members_per_group'      then 50     -- accounts + placeholders
    when 'member_rows_per_group'         then 200    -- every row ever, incl. left/removed/deleted
    when 'payers_per_expense'            then 50
    when 'shares_per_expense'            then 50
    when 'items_per_expense'             then 100    -- items + tax/tip/service/discount lines
    when 'item_shares_per_expense'       then 1000   -- participants summed over all lines
    when 'groups_created_per_day'        then 20     -- per user, rolling 24 hours
    when 'open_invites_per_group'        then 20     -- not revoked, expired or used up
    when 'invites_created_per_group_per_day' then 50 -- rolling 24 hours
  end
$$;

create or replace function private.over_limit(p_key text)
returns void language plpgsql set search_path = '' as $$
begin
  raise exception 'limit reached: % (max %)', p_key, private.cap(p_key)
    using errcode = '54000', hint = p_key;
end $$;

revoke all on function private.cap(text), private.over_limit(text) from public, anon, authenticated, service_role;
