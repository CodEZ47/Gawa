-- Gawa server, migration 2: tables (docs/supabase-design.md §4.4).
-- Each table: RLS on, everything revoked, then exactly the grants in §5.2.
-- Policies are added in migration 3, once the membership helpers exist; until then
-- RLS denies every row. No table has a note / description / SMS / raw-text column.

-- profiles: public display data only (email etc. stay in auth.users, §3.3)
create table public.profiles (
  id                uuid primary key references auth.users(id) on delete cascade,
  display_name      text not null check (char_length(display_name) between 1 and 60),
  avatar_url        text check (avatar_url is null or char_length(avatar_url) <= 500),
  default_currency  char(3) not null default 'RWF' references public.currencies(code),
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),
  version           bigint not null default 1
);
alter table public.profiles enable row level security;
revoke all on public.profiles from public, anon, authenticated, service_role;
grant select on public.profiles to authenticated;
grant update (display_name, avatar_url, default_currency) on public.profiles to authenticated;

-- groups
create table public.groups (
  id                 uuid primary key,
  name               text not null check (char_length(name) between 1 and 80),
  color_hex          text check (color_hex ~ '^#?[0-9A-Fa-f]{6,8}$'),
  currency           char(3) not null references public.currencies(code),   -- one currency per group (v1)
  simplify_debts     boolean not null default true,
  members_can_invite boolean not null default true,
  created_by         uuid references auth.users(id) on delete set null,
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now(),
  version            bigint not null default 1,
  archived_at        timestamptz,
  archived_by        uuid references auth.users(id) on delete set null
);
create index groups_updated_idx on public.groups (updated_at);
alter table public.groups enable row level security;
revoke all on public.groups from public, anon, authenticated, service_role;
grant select on public.groups to authenticated;
grant update (name, color_hex, currency, simplify_debts, members_can_invite) on public.groups to authenticated;

-- group_members (user_id null = placeholder or deleted account)
create table public.group_members (
  id            uuid primary key,
  group_id      uuid not null references public.groups(id) on delete cascade,
  user_id       uuid references auth.users(id) on delete set null,
  display_name  text not null check (char_length(display_name) between 1 and 60),
  role          public.member_role   not null default 'member',
  status        public.member_status not null default 'active',
  joined_at     timestamptz,
  left_at       timestamptz,
  added_by      uuid default auth.uid() references auth.users(id) on delete set null,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  version       bigint not null default 1,
  unique (id, group_id)
);
create unique index group_members_user_once on public.group_members (group_id, user_id) where user_id is not null;
create index group_members_user_idx  on public.group_members (user_id, group_id);
create index group_members_group_upd on public.group_members (group_id, updated_at);
alter table public.group_members enable row level security;
revoke all on public.group_members from public, anon, authenticated, service_role;
grant select on public.group_members to authenticated;
-- placeholders: a client may insert only these three columns (policy: user_id null, role member, active)
grant insert (id, group_id, display_name), update (display_name) on public.group_members to authenticated;

-- invites: only the sha256 of the code is stored (§7)
create table public.group_invites (
  id                     uuid primary key default gen_random_uuid(),
  group_id               uuid not null references public.groups(id) on delete cascade,
  created_by             uuid references auth.users(id) on delete set null,
  code_hash              bytea not null unique,
  placeholder_member_id  uuid,
  max_uses               int check (max_uses is null or max_uses > 0),
  use_count              int not null default 0,
  expires_at             timestamptz not null default now() + interval '7 days',
  revoked_at             timestamptz,
  created_at             timestamptz not null default now(),
  foreign key (placeholder_member_id, group_id) references public.group_members (id, group_id)
);
create index group_invites_group_idx on public.group_invites (group_id);
alter table public.group_invites enable row level security;
revoke all on public.group_invites from public, anon, authenticated, service_role;
-- every column except code_hash: the hash of a 50-bit code can be brute-forced offline,
-- so it is never readable through the API (only the definer invite RPCs use it)
grant select (id, group_id, created_by, placeholder_member_id, max_uses, use_count, expires_at,
               revoked_at, created_at) on public.group_invites to authenticated;

-- invite rate limiting; only definer RPCs touch it (no policies, no grants)
create table private.invite_attempts (
  user_id      uuid not null,
  attempted_at timestamptz not null default now(),
  success      boolean not null
);
create index invite_attempts_user_time on private.invite_attempts (user_id, attempted_at desc);
alter table private.invite_attempts enable row level security;
revoke all on private.invite_attempts from public, anon, authenticated, service_role;

-- expenses: written only by the definer RPCs (D21)
create table public.expenses (
  id                uuid primary key,
  group_id          uuid not null references public.groups(id),
  title             text not null check (char_length(title) between 1 and 120),
  amount_minor      bigint not null check (amount_minor > 0),
  currency          char(3) not null references public.currencies(code),
  category_key      public.shared_category not null default 'other',
  spent_at          timestamptz not null,
  split_method      public.split_method not null,
  created_by        uuid references auth.users(id) on delete set null,
  updated_by        uuid references auth.users(id) on delete set null,
  last_mutation_id  uuid,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),
  version           bigint not null default 1,
  deleted_at        timestamptz,
  deleted_by        uuid references auth.users(id) on delete set null,
  unique (id, group_id)
);
create index expenses_group_upd  on public.expenses (group_id, updated_at);
create index expenses_group_date on public.expenses (group_id, spent_at desc) where deleted_at is null;
alter table public.expenses enable row level security;
revoke all on public.expenses from public, anon, authenticated, service_role;
grant select on public.expenses to authenticated;

create table public.expense_payers (
  expense_id  uuid not null,
  group_id    uuid not null,
  member_id   uuid not null,
  paid_minor  bigint not null check (paid_minor > 0),
  primary key (expense_id, member_id),
  foreign key (expense_id, group_id) references public.expenses (id, group_id) on delete cascade,
  foreign key (member_id,  group_id) references public.group_members (id, group_id)
);
create index expense_payers_group  on public.expense_payers (group_id);
create index expense_payers_member on public.expense_payers (member_id);
alter table public.expense_payers enable row level security;
revoke all on public.expense_payers from public, anon, authenticated, service_role;
grant select on public.expense_payers to authenticated;

create table public.expense_shares (
  expense_id   uuid not null,
  group_id     uuid not null,
  member_id    uuid not null,
  owed_minor   bigint not null check (owed_minor >= 0),
  share_input  numeric(12,4),   -- percent (0-100) | portions (>0) | null for equal/exact/itemized
  primary key (expense_id, member_id),
  foreign key (expense_id, group_id) references public.expenses (id, group_id) on delete cascade,
  foreign key (member_id,  group_id) references public.group_members (id, group_id)
);
create index expense_shares_group  on public.expense_shares (group_id);
create index expense_shares_member on public.expense_shares (member_id);
alter table public.expense_shares enable row level security;
revoke all on public.expense_shares from public, anon, authenticated, service_role;
grant select on public.expense_shares to authenticated;

-- itemized bills (D22-D24): only shared lines ever reach the server
create table public.expense_items (
  id            uuid primary key,
  expense_id    uuid not null,
  group_id      uuid not null,
  position      smallint not null default 0,
  kind          public.item_kind  not null default 'item',
  split         public.item_split not null default 'equal',
  name          text not null check (char_length(name) between 1 and 80),
  amount_minor  bigint not null check (amount_minor > 0),     -- a discount is stored positive and subtracted
  category_key  public.shared_category,
  check (kind <> 'item' or split <> 'proportional'),
  check (kind = 'item' or category_key is null),
  foreign key (expense_id, group_id) references public.expenses (id, group_id) on delete cascade
);
create index expense_items_expense on public.expense_items (expense_id);
alter table public.expense_items enable row level security;
revoke all on public.expense_items from public, anon, authenticated, service_role;
grant select on public.expense_items to authenticated;

create table public.expense_item_shares (
  item_id      uuid not null references public.expense_items(id) on delete cascade,
  expense_id   uuid not null,
  group_id     uuid not null,
  member_id    uuid not null,
  weight       numeric(12,4) check (weight > 0),
  exact_minor  bigint        check (exact_minor >= 0),
  owed_minor   bigint not null check (owed_minor >= 0),   -- computed by save_expense
  primary key (item_id, member_id),
  foreign key (expense_id, group_id) references public.expenses (id, group_id) on delete cascade,
  foreign key (member_id,  group_id) references public.group_members (id, group_id)
);
create index expense_item_shares_group   on public.expense_item_shares (group_id);
create index expense_item_shares_expense on public.expense_item_shares (expense_id);
alter table public.expense_item_shares enable row level security;
revoke all on public.expense_item_shares from public, anon, authenticated, service_role;
grant select on public.expense_item_shares to authenticated;

-- revisions: snapshots built by the server only (private.write_expense_revision)
create table public.expense_revisions (
  id           bigint generated always as identity primary key,
  expense_id   uuid not null,
  group_id     uuid not null,
  version      bigint not null,
  snapshot     jsonb not null,
  replaced_by  uuid references auth.users(id) on delete set null,
  replaced_at  timestamptz not null default now(),
  foreign key (expense_id, group_id) references public.expenses (id, group_id) on delete cascade
);
create index expense_revisions_expense on public.expense_revisions (expense_id, id desc);
alter table public.expense_revisions enable row level security;
revoke all on public.expense_revisions from public, anon, authenticated, service_role;
revoke all on sequence public.expense_revisions_id_seq from public, anon, authenticated, service_role;
grant select on public.expense_revisions to authenticated;

-- settlements: payments and forgiveness (no reference / transaction-id / note column)
create table public.settlements (
  id               uuid primary key,
  group_id         uuid not null references public.groups(id),
  kind             public.settlement_kind not null default 'payment',
  from_member_id   uuid not null,     -- the debtor
  to_member_id     uuid not null,     -- the creditor
  amount_minor     bigint not null check (amount_minor > 0),
  currency         char(3) not null references public.currencies(code),
  settled_at       timestamptz not null,
  method           text check (method in ('cash', 'mobile_money', 'bank', 'other')),
  created_by       uuid references auth.users(id) on delete set null,
  last_mutation_id uuid,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  version          bigint not null default 1,
  deleted_at       timestamptz,
  deleted_by       uuid references auth.users(id) on delete set null,
  check (from_member_id <> to_member_id),
  check (kind = 'payment' or method is null),
  foreign key (from_member_id, group_id) references public.group_members (id, group_id),
  foreign key (to_member_id,   group_id) references public.group_members (id, group_id)
);
create index settlements_group_upd on public.settlements (group_id, updated_at);
alter table public.settlements enable row level security;
revoke all on public.settlements from public, anon, authenticated, service_role;
grant select on public.settlements to authenticated;

-- activity: append-only, written only by the definer triggers (migration 4)
create table public.activity (
  id          bigint generated always as identity primary key,
  group_id    uuid not null references public.groups(id) on delete cascade,
  actor_id    uuid references auth.users(id) on delete set null,
  kind        text not null check (char_length(kind) <= 40),
  entity_id   uuid,
  summary     jsonb not null default '{}'::jsonb,   -- only title, amount_minor, currency, display names, role
  created_at  timestamptz not null default now()
);
create index activity_group_id on public.activity (group_id, id desc);
alter table public.activity enable row level security;
revoke all on public.activity from public, anon, authenticated, service_role;
revoke all on sequence public.activity_id_seq from public, anon, authenticated, service_role;
grant select on public.activity to authenticated;

-- Realtime is only a ping (§8.2): clients subscribe to INSERTs on activity (RLS applies).
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table public.activity;
  end if;
end $$;
