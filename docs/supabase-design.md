# Group sync on Supabase: design

Status: **approved decisions incorporated (rev. 3). Backend is final: Supabase, Frankfurt. Nothing here has been implemented yet.**
Scope: replace the Firestore group sync with Supabase, change the shared-expense model to work like Splitwise, and define how Gawa is distributed and signed.
Read first: [`SECURITY_NOTES.md`](../SECURITY_NOTES.md). Its rules are requirements for this design.

**Product context.** Gawa is used by a small group of friends, with APKs shared directly.

> **Scope (decided 2027-01-01): friends-only, no public launch.** Phases P2, P3 and P4 are built; **P5 (launch readiness) and every 🚫 LAUNCH BLOCKER (§13) are out of scope** and kept only for reference. Sign-in is **Google only** (no email codes). **gawa-dev is the only Supabase project** (no separate prod project); release APKs are built with `--dart-define-from-file=.env` pointing at it. Where the text below says otherwise, this note wins.

---

## 0. Where we are today

| Area | Today (schema 50) | Problem |
|---|---|---|
| Identity | Member = `HMAC-SHA256(groupKey, rawDeviceId)` (`group_member_crypto.dart`). No accounts. | A lost phone means lost membership; two phones count as two members; no way to recognise the same person across groups. |
| Groups | `groups` (`id = groupKey`), `ownerDeviceIdHash`, `disabledAt` (soft-disable) | The owner is a device, not a person. |
| Members | `group_members` (`deviceIdHash`, `pending` placeholders, `isCurrentDevice`) | Member UUIDs are local and differ per device ("wrong member names" bug). |
| Expenses | `shared_expenses`: **one** `payerId` + `splitsJson` (`[{memberId, amount, settled}]`) + `totalAmount REAL`, linked 1:1 to a `transactions` row | Single payer only, floating-point money, splits stored as a JSON blob, settlement state stored inside the splits. |
| Settlements | `applyMemberSettlement` **scales down** a member's unsettled split amounts and adds a personal transaction in category `gawa-settlement` | History is destroyed; no settlement record that others can see. |
| Balances | Pairwise netting over a gross matrix (`group_balance_logic.dart`) | No group-wide simplification. |
| Sync | `firestore_sync_service.dart` (1,418 lines) pushes **whole `Transaction.toJson()` rows**, including `note` (raw SMS for SMS drafts) | Breaks SECURITY_NOTES §3. The Firebase project is deleted, so this code no longer works. |
| App identity | `com.budget.tracker_app` is upstream Cashew's Play Store package name. **P0 changes it to `io.github.codez47.gawa`** (Android `applicationId` and iOS bundle ID) | Gawa can then be installed alongside Cashew. The ID is permanent from the first release-signed build. See §12.1. |

There is **no server data to migrate**: the Firebase project is gone. The group feature was never released, so old local groups are retired (§3.5).

---

## 1. Goals

1. **Splitwise-style shared expenses on top of Cashew.** Groups, members (including placeholders), expenses with flexible splits, multiple payers, itemised bills, settlements and debt forgiveness, balances, debt simplification, an activity feed, and undo.
2. **Shared data lives on the server** (Supabase Postgres) and is the source of truth for groups, members, expenses, and settlements.
3. **Personal data stays on the device.** Cashew's wallets, budgets, personal transactions, notes, SMS rules, and SMS drafts are never uploaded.
4. **Each person's own share shows up in their personal ledger** as Cashew transactions linked to the shared expense ID, using the **share + clearing** model (§9). **Other members' transactions are never copied into anyone's ledger.**
5. **Works offline.** Every screen reads from a local cache. Edits queue in an outbox (§8).
6. **Secure and private by default.** RLS on every table based on group membership, personal data that never leaves the phone (privacy model, §2), no secrets in the repo, and a release-signing process that never puts the key at risk (§12).

Non-goals for v1: more than one currency per group (the `currency` column stays so it can be added later), receipt photos, recurring shared expenses, comments, a web client, push notifications, App Links, end-to-end encrypted cloud backup (§2.5).

---

## 2. Privacy model

### 2.1 Where each kind of data lives

| Data | Stored | Who can see it |
|---|---|---|
| **Group expenses**: groups, member display names, shared expenses (title, amount, date, currency, category key, payers, shares, items), settlements, forgiveness, activity, revisions | **Server** (Supabase, Frankfurt) | **Only members of that group**, enforced by RLS (§5), like Splitwise. Former members see only the expenses they were part of. |
| **Account**: email or Google account ID (in `auth.users`), display name, avatar | **Server** (Supabase Auth) | The user. Other members of their groups see **only the display name** (§3.3). |
| **Personal data**: everything Cashew tracks (personal transactions, including my linked share transactions; wallets; budgets; categories; notes; SMS rules and SMS drafts; objectives; settings) | **Only on the device** (plus the user's own Google Drive backup, if enabled, §2.5) | **Nobody else**: not other group members, and not us as developers. It is never uploaded. |

**Developer access to group data.** As with any cloud service, people with admin access to the Supabase project (dashboard, `service_role`) can technically read **group** data on the server. Admin access is limited to named maintainers with 2FA, and user data is only looked at when a user asks for support. The Privacy Policy says this (§13, L6). Personal data never reaches the server, so it can't be seen this way.

### 2.2 Group expense vs. my share

The server stores **only the group expense**: who paid and who owes what. **My share is created on my phone** as a local personal transaction (share + clearing, §9). The server never learns:
- which wallet or local category I used;
- my notes;
- whether I recorded the expense at all;
- anything about my other spending.

Other members' shares never become transactions on my phone. I only see their effect on my balance.

### 2.3 How it's enforced (by design, not by convention)

- **The server has no place to put personal data.** There are no tables or columns for personal transactions, wallets, budgets, notes, or SMS text (§4). Write RPCs accept only allowlisted fields and reject anything else, such as `note` (§4.6).
- **One gateway in the app.** All network traffic goes through `lib/services/supabase/` behind a `SupabaseGateway` interface. Payloads are built field by field (`SharedExpensePayload`, §9.6); a local row is never serialised with `toJson()`. `SharedLedgerService` *writes* local transactions from server data, but nothing flows the other way.
- **SMS drafts:** the SMS text stays in the local note; only the editable title and the numbers are shared (§9.6).

### 2.4 Tests that prove it (run in CI)

**Server: pgTAP** (`supabase/tests/privacy_schema_test.sql`), run by a CI job (`supabase db start` + `supabase test db`, added in P1). Any new table or column fails CI until it's added to the allowlist in a reviewed change.

```sql
begin;
create extension if not exists pgtap with schema extensions;
select plan(6);

-- 1. Only the reviewed shared-data tables exist
select tables_are('public', array[
  'currencies','profiles','groups','group_members','group_invites','expenses',
  'expense_payers','expense_shares','expense_items','expense_item_shares',
  'expense_revisions','settlements','activity'
], 'public schema holds only shared-data tables');
select tables_are('private', array['invite_attempts'], 'private schema holds only invite rate-limit data');

-- 2. Every column is on the reviewed allowlist (base tables only; views excluded)
select set_eq(
  $$ select c.table_name::text || '.' || c.column_name::text
     from information_schema.columns c
     join information_schema.tables t on t.table_schema = c.table_schema and t.table_name = c.table_name
     where c.table_schema = 'public' and t.table_type = 'BASE TABLE' $$,
  array[
    'currencies.code','currencies.minor_unit',
    'profiles.id','profiles.display_name','profiles.avatar_url','profiles.default_currency',
    'profiles.created_at','profiles.updated_at','profiles.version',
    'groups.id','groups.name','groups.color_hex','groups.currency','groups.simplify_debts',
    'groups.members_can_invite','groups.created_by','groups.created_at','groups.updated_at',
    'groups.version','groups.archived_at','groups.archived_by',
    'group_members.id','group_members.group_id','group_members.user_id','group_members.display_name',
    'group_members.role','group_members.status','group_members.joined_at','group_members.left_at',
    'group_members.added_by','group_members.created_at','group_members.updated_at','group_members.version',
    'group_invites.id','group_invites.group_id','group_invites.created_by','group_invites.code_hash',
    'group_invites.placeholder_member_id','group_invites.max_uses','group_invites.use_count',
    'group_invites.expires_at','group_invites.revoked_at','group_invites.created_at',
    'expenses.id','expenses.group_id','expenses.title','expenses.amount_minor','expenses.currency',
    'expenses.category_key','expenses.spent_at','expenses.split_method','expenses.created_by',
    'expenses.updated_by','expenses.last_mutation_id','expenses.created_at','expenses.updated_at',
    'expenses.version','expenses.deleted_at','expenses.deleted_by',
    'expense_payers.expense_id','expense_payers.group_id','expense_payers.member_id','expense_payers.paid_minor',
    'expense_shares.expense_id','expense_shares.group_id','expense_shares.member_id',
    'expense_shares.owed_minor','expense_shares.share_input',
    'expense_items.id','expense_items.expense_id','expense_items.group_id','expense_items.position',
    'expense_items.kind','expense_items.split',
    'expense_items.name','expense_items.amount_minor','expense_items.category_key',
    'expense_item_shares.item_id','expense_item_shares.expense_id','expense_item_shares.group_id',
    'expense_item_shares.member_id','expense_item_shares.weight','expense_item_shares.exact_minor',
    'expense_item_shares.owed_minor',
    'expense_revisions.id','expense_revisions.expense_id','expense_revisions.group_id',
    'expense_revisions.version','expense_revisions.snapshot','expense_revisions.replaced_by',
    'expense_revisions.replaced_at',
    'settlements.id','settlements.group_id','settlements.kind','settlements.from_member_id',
    'settlements.to_member_id','settlements.amount_minor','settlements.currency','settlements.settled_at',
    'settlements.method','settlements.created_by','settlements.last_mutation_id','settlements.created_at',
    'settlements.updated_at','settlements.version','settlements.deleted_at','settlements.deleted_by',
    'activity.id','activity.group_id','activity.actor_id','activity.kind','activity.entity_id',
    'activity.summary','activity.created_at'
  ],
  'every server column is on the reviewed allowlist');

-- 3. No name that suggests notes, SMS, wallets, budgets or personal transactions
select is_empty($$
  select table_schema, table_name, column_name from information_schema.columns
  where table_schema in ('public','private')
    and column_name ~* '(^|_)(note|notes|memo|description|sms|body|raw|message|wallet|budget|transactions?)($|_)' $$,
  'no column can hold notes, SMS text, wallets, budgets or personal transactions');

-- 4. Free-form JSON only where the server itself builds it from allowlisted columns
select set_eq(
  $$ select c.table_name::text || '.' || c.column_name::text
     from information_schema.columns c
     join information_schema.tables t on t.table_schema = c.table_schema and t.table_name = c.table_name
     where c.table_schema = 'public' and t.table_type = 'BASE TABLE' and c.data_type in ('json','jsonb') $$,
  array['activity.summary','expense_revisions.snapshot'],
  'only server-built JSON columns exist');

-- 5. The write RPC refuses a note field
select throws_ok(
  $$ select public.save_expense('{"id":"00000000-0000-0000-0000-000000000001","note":"x"}'::jsonb, null, gen_random_uuid()) $$,
  '22023', null, 'save_expense rejects a note field');

select * from finish();
rollback;
```
The exact privileges of every API role are tested in `privileges_test.sql` (§5.2). Also tested (in `rls_*` files): an `activity.summary` written by the triggers contains only `title`, `amount_minor`, `currency`, and display names.

**App: Dart test** (`budget/test/privacy/personal_data_never_sent_test.dart`), run by the existing CI workflow (`flutter test`, added to the build job in P2):
1. **Setup:** an in-memory Drift database with Cashew defaults. Insert personal data containing unique **canary strings**:
   - a personal transaction named `CANARY_PERSONAL_NAME` with note `CANARY_NOTE`;
   - an SMS draft whose note is `[sms_draft]\nCANARY_SMS_BODY bal 999,999 RWF`;
   - a wallet `CANARY_WALLET`;
   - a budget `CANARY_BUDGET`;
   - on the SMS draft's bill (30,000), a personal-only item `CANARY_PERSONAL_ITEM` of **6,123** (an amount that appears nowhere else) that I paid for alone.
2. **Gateway:** replace `SupabaseGateway` with a `RecordingGateway` that records every RPC name, parameter, and table call and returns canned responses.
3. **Run a full cycle:** sign in (fake) → create a group → add a placeholder → split the SMS draft with the group → edit it → record a settlement and a forgiveness → flush the outbox → pull.
4. **Assert:**
   - every RPC is on the allowlist (`create_group`, `save_expense`, `save_settlement`, `sync_pull`, …), and there are **no direct table writes**;
   - each `save_expense` payload's keys are **exactly** the `SharedExpensePayload` allowlist, recursively for payers, shares, and items;
   - the JSON-encoded recording contains **none** of the canary strings;
   - it also contains **no** `transactionPk`, local `walletPk`, `budgetPk`, or local `categoryPk` from the local database;
   - **personal-only items are never in the payload:** no item named `CANARY_PERSONAL_ITEM`, no item or share with amount 6,123, no id of a `LocalExpenseItems` row, and the expense's `amount_minor` equals the shared items only (30,000 − 6,123).
6. **Same rules as the server** (`budget/test/split/split_vectors_test.dart`): `split_calculator.dart` reproduces every case in `supabase/tests/fixtures/split_vectors.json` exactly, and its preview for the canary bill equals the shares in the payload.
5. **Architecture check** (same test file): scanning `budget/lib/`, only files under `lib/services/supabase/` import `package:supabase_flutter`, and no file there calls `.toJson()` on a Drift `Transaction`, `TransactionWallet`, or `Budget`.

### 2.5 Backups of personal data

- Personal data lives only on the phone, so a lost or reset phone means lost data unless it's backed up. Protection comes from Cashew's existing **Google Drive backup**, which saves to **the user's own Google Drive**. Gawa's developers have no access to it.
- That backup needs **Gawa's own Google OAuth client IDs** (§13, L4: Android client with the release SHA-1, debug SHA-1s for testing). Until they exist, Drive backup doesn't work in Gawa builds, so friends-phase users should be told to use Cashew's existing export options for now.
- The backup file is the whole local database. It includes the group **cache** (other members' display names and shared expenses the user can already see). That's acceptable because the file sits in the user's own Drive. On restore, the cache is checked against the signed-in account (§8.6).
- The Drive copy is protected by the user's Google account, **not end-to-end encrypted** by Gawa. **End-to-end encrypted cloud backup** (encrypted on the phone with a key or passphrase only the user has) is a **possible later feature**. The trade-off: a forgotten passphrase means an unrecoverable backup.

---

## 3. Accounts

Supabase Auth replaces device-hash identity. `auth.users.id` (a UUID) is the person; `public.profiles` holds the public display data.

### 3.1 Sign-in methods (decided)

**Google sign-in only** (the email one-time-code fallback was dropped with the friends-only scope; the row below is kept for reference). Phone/SMS codes may come later if there's budget: they need a paid SMS provider and SMS-pumping protection.

| Method | What's needed |
|---|---|
| **Google** | An **OAuth client in Gawa's own Google Cloud project** (not upstream Cashew's). On Android, Google identifies the app by **package name + the SHA-1 of the signing certificate**, so register: **(1) the release key's SHA-1** (§12.4) and **(2) each developer PC's debug key SHA-1**, for local testing. Each SHA-1 is a separate *Android* OAuth client in the same project. Also create a **Web** OAuth client: its ID is the `serverClientId` the app passes to `google_sign_in`, and its client ID and secret go into Supabase → Auth → Providers → Google. Flow in the app: `google_sign_in` → `idToken` → `supabase.auth.signInWithIdToken(provider: OAuthProvider.google, idToken: …, accessToken: …)`. This also fills the `TODO_GAWA_GOOGLE_*` placeholders. **🚫 LAUNCH BLOCKER** if any placeholder is still unfilled. |
| **Email code** | `signInWithOtp(email)` → `verifyOTP(type: email)`, with captcha (Cloudflare Turnstile or hCaptcha, both supported by Supabase Auth). **Supabase's built-in email sender is heavily rate-limited and meant for testing only.** For friends-phase testing it's acceptable; before launch, configure **custom SMTP** (e.g. Resend, Brevo, or Amazon SES) sending from a domain we own. **🚫 LAUNCH BLOCKER.** |
| **Phone code** | Not in v1. If added: Twilio, MessageBird, or Vonage via Supabase, a spending cap, a country allowlist, and captcha. Supabase can link a phone identity to an existing account. |

iOS: Apple guideline 4.8 requires **Sign in with Apple** whenever Google sign-in is offered. That only matters if Gawa ships on iOS.

### 3.2 What needs an account

- **Personal tracking (every existing Cashew feature): no account**, same as today. Nothing personal is uploaded.
- **Groups: account required.** The Groups tab shows "Sign in to share expenses" until the user signs in (§3.4).
- Cashew's Google Drive backup sign-in stays separate from Gawa sign-in.

### 3.3 Profiles: display name only (decided)

`profiles` holds `display_name`, `avatar_url`, and `default_currency`. **Email, phone, and Google account details are never copied into `profiles`.** They stay in `auth.users`, which clients can't read. Group members see each other's **display names only**.

### 3.4 Sign-in screen: Terms and Privacy Policy

The sign-in screen (Google button + email field) shows the standard line below the buttons:

> By continuing you agree to the **Terms** and **Privacy Policy**.

Both are links that open in the browser. There's no checkbox, no consent version, and nothing recorded on the server. The Privacy Policy describes the privacy model (§2) in plain language: what's stored on the server (group data only), where (Supabase, Frankfurt), who can see it (group members), what never leaves the phone (personal data), retention, and how to delete the account. Gawa's own Privacy Policy and Terms are launch blockers (§13, L6). During the friends phase the links can point to draft pages.

**Deleting the account** (Settings → Account → Delete account) is described in §11.3.

### 3.5 Old local groups (decided: retire them)

The group feature was never released, so there's nothing to migrate. In schema 51:
- the old `groups`, `group_members`, `shared_expenses`, and `sync_logs` tables are **read-only**;
- the Groups tab shows them under **"Old groups (this device only)"** with an **Export CSV** button (group, member, expense title, amount, date, splits). The export stays on the device and uses Cashew's existing share/save mechanism;
- **schema 52** drops these tables. Before that, the app checks whether old groups exist and the user hasn't exported them, and offers the export one last time.

**Signing out:** the app warns if the outbox has unsent changes, then clears all cloud cache tables and the outbox. Linked personal transactions stay as normal personal transactions (§9.7). **Switching accounts:** the cache is tied to `sync_state.owner_user_id` and is wiped if a different user signs in.

---

## 4. Database schema (Postgres)

Conventions:
- IDs are `uuid`. Clients **generate** the IDs for groups, placeholder members, expenses, items, and settlements, so offline creates and retries are idempotent.
- Every synced table has `created_at`, `updated_at` (set by a trigger with `clock_timestamp()`), and `version bigint` (incremented on every update).
- **Soft delete** (`deleted_at`) on anything a client can delete, so deletions sync. Clients never `DELETE` parent rows.
- `group_id` is copied onto every child row, with composite foreign keys keeping it consistent. RLS then needs only one indexed lookup.
- **No `note`, SMS, sender, balance, reference, or account-number column on any table** (SECURITY_NOTES §3). An automated test enforces this (§11.4).

### 4.1 Money and currency

- Amounts are **`bigint` minor units** plus a **`char(3)` ISO-4217 currency**, with the number of minor units per currency taken from `currencies`. **RWF has 0 minor units**, so amounts are whole francs (`1500` = 1,500 RWF). USD has 2 (`1500` = $15.00).
- Device conversion: `minor = round_half_away_from_zero(amount × 10^minor_unit)`. A 2-decimal RWF wallet value like `1500.40` is rounded to `1500` when shared, and the split sheet shows this.
- **Remainders:** every split method produces whole minor units. Leftover units are handed out by the **largest-remainder rule**, with ties broken by `group_members.id` order, so every device gets the same result (1,000 RWF ÷ 3 → 334 / 333 / 333).
- **One currency per group in v1 (decided).** `groups.currency` is fixed. Every expense and settlement must use the group's currency, enforced by a trigger (§4.4). The group's currency can only change while the group has no live expenses or settlements. The `currency` columns on `expenses` and `settlements` stay, so more than one currency per group can be added later without a data migration. All balance views already group by currency.

```sql
create table public.currencies (
  code        char(3) primary key check (code ~ '^[A-Z]{3}$'),
  minor_unit  smallint not null check (minor_unit between 0 and 4)
);
insert into public.currencies (code, minor_unit) values
  ('RWF',0),('UGX',0),('BIF',0),('KES',2),('TZS',2),('USD',2),('EUR',2),('GBP',2);
```

### 4.2 Shared category keys (decided)

Shared expenses carry a **fixed category key**, not a category name or local ID. Keys are language-neutral, so friends using English, Kinyarwanda, or French all see the same category in their own local categories.

| Key | Default local category on each device (user can change in Settings) |
|---|---|
| `food` | Cashew default "Groceries" (`categoryPk "2"`) |
| `transport` | "Transit" (`"4"`) |
| `rent` | "Bills & Fees" (`"6"`) |
| `utilities` | "Bills & Fees" (`"6"`) |
| `entertainment` | "Entertainment" (`"5"`) |
| `other` | "Group expenses" (`gawa-group-expenses`, created on demand like Settlement) |

If a mapped local category has been deleted, the app falls back to "Group expenses". The mapping is device-local (`SharedCategoryMap`, §8.6). Adding a key later means a migration that updates the check constraint, plus an app update.

```sql
create domain public.shared_category as text
  check (value in ('food','transport','rent','utilities','entertainment','other'));
```

### 4.3 Types and shared trigger functions

```sql
create schema if not exists private;          -- not exposed through the Data API
create type public.member_role     as enum ('owner','admin','member');
create type public.member_status   as enum ('active','left','removed');
create type public.split_method    as enum ('equal','exact','percent','shares','itemized');
create type public.settlement_kind as enum ('payment','forgiveness');

create or replace function private.touch_row() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := clock_timestamp();
  if tg_op = 'UPDATE' then
    new.version    := old.version + 1;
    new.created_at := old.created_at;
    if to_jsonb(new) ? 'group_id' and (to_jsonb(new)->>'group_id') is distinct from (to_jsonb(old)->>'group_id') then
      raise exception 'group_id is immutable' using errcode = '42501';
    end if;
    if to_jsonb(new) ? 'created_by' and (to_jsonb(new)->>'created_by') is distinct from (to_jsonb(old)->>'created_by')
       and (to_jsonb(new)->>'created_by') is not null then   -- a deleted account (on delete set null) may clear it
      raise exception 'created_by is immutable' using errcode = '42501';
    end if;
  end if;
  return new;
end $$;
```

### 4.4 Tables

#### `profiles`
| Column | Type | Notes |
|---|---|---|
| `id` | `uuid` PK, FK `auth.users(id)` on delete cascade | |
| `display_name` | `text` not null, 1–60 chars | |
| `avatar_url` | `text` null | |
| `default_currency` | `char(3)` FK `currencies` default `'RWF'` | |
| `created_at`, `updated_at`, `version` | | |

Created by a trigger on `auth.users` insert (`private.handle_new_user`, security definer). `display_name` comes from Google's `full_name`, or the part of the email before the `@`.

#### `groups`
```sql
create table public.groups (
  id                 uuid primary key,
  name               text not null check (char_length(name) between 1 and 80),
  color_hex          text check (color_hex ~ '^#?[0-9A-Fa-f]{6,8}$'),
  currency           char(3) not null references public.currencies(code),  -- one currency per group (v1)
  simplify_debts     boolean not null default true,
  members_can_invite boolean not null default true,
  created_by         uuid references auth.users(id) on delete set null,
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now(),
  version            bigint not null default 1,
  archived_at        timestamptz,            -- replaces today's disabledAt (soft-disable)
  archived_by        uuid references auth.users(id) on delete set null
);
create index groups_updated_idx on public.groups (updated_at);
```
**Archive** replaces soft-disable. An archived group is read-only for everyone (RLS: `private.group_is_writable`). Only an owner or admin can archive (`archive_group`), and only when every member's net is 0. `unarchive_group` reverses it.

#### `group_members`
```sql
create table public.group_members (
  id            uuid primary key,
  group_id      uuid not null references public.groups(id) on delete cascade,
  user_id       uuid references auth.users(id) on delete set null,  -- NULL = placeholder / deleted account
  display_name  text not null check (char_length(display_name) between 1 and 60),
  role          public.member_role   not null default 'member',
  status        public.member_status not null default 'active',
  joined_at     timestamptz,
  left_at       timestamptz,
  added_by      uuid default auth.uid() references auth.users(id) on delete set null,  -- clients can't set it
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  version       bigint not null default 1,
  unique (id, group_id)
);
create unique index group_members_user_once on public.group_members (group_id, user_id) where user_id is not null;
create index group_members_user_idx  on public.group_members (user_id, group_id);
create index group_members_group_upd on public.group_members (group_id, updated_at);
```
- **Placeholder members** (`user_id is null`) are people who aren't on Gawa yet. An invite can be bound to a placeholder, so whoever accepts it takes over that row and its history.
- Shares, payers, and settlements point at `group_members.id`, **not** `user_id`. History survives a member leaving, being removed, or deleting their account.

#### `group_invites` and `private.invite_attempts`
```sql
create table public.group_invites (
  id                     uuid primary key default gen_random_uuid(),
  group_id               uuid not null references public.groups(id) on delete cascade,
  created_by             uuid references auth.users(id) on delete set null,
  code_hash              bytea not null unique,   -- sha256(normalised 10-char code); code never stored
  placeholder_member_id  uuid,
  max_uses               int check (max_uses is null or max_uses > 0),
  use_count              int not null default 0,
  expires_at             timestamptz not null default now() + interval '7 days',
  revoked_at             timestamptz,
  created_at             timestamptz not null default now(),
  foreign key (placeholder_member_id, group_id) references public.group_members (id, group_id)
);
create index group_invites_group_idx on public.group_invites (group_id);

create table private.invite_attempts (
  user_id      uuid not null,
  attempted_at timestamptz not null default now(),
  success      boolean not null
);
create index invite_attempts_user_time on private.invite_attempts (user_id, attempted_at desc);
alter table private.invite_attempts enable row level security;   -- no policies: only definer RPCs touch it
revoke all on private.invite_attempts from public, anon, authenticated, service_role;
```

#### `expenses`
```sql
create table public.expenses (
  id                uuid primary key,
  group_id          uuid not null references public.groups(id),
  title             text not null check (char_length(title) between 1 and 120),
  amount_minor      bigint not null check (amount_minor > 0),
  currency          char(3) not null references public.currencies(code),   -- must equal groups.currency (v1)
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
  -- deliberately NO note / description / sms / raw text column
);
create index expenses_group_upd  on public.expenses (group_id, updated_at);
create index expenses_group_date on public.expenses (group_id, spent_at desc) where deleted_at is null;
```

#### `expense_payers`, `expense_shares`
```sql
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

create table public.expense_shares (
  expense_id   uuid not null,
  group_id     uuid not null,
  member_id    uuid not null,
  owed_minor   bigint not null check (owed_minor >= 0),   -- authoritative result
  share_input  numeric(12,4),   -- percent (0–100) | shares weight (>0) | null for equal/exact/itemized
  primary key (expense_id, member_id),
  foreign key (expense_id, group_id) references public.expenses (id, group_id) on delete cascade,
  foreign key (member_id,  group_id) references public.group_members (id, group_id)
);
create index expense_shares_group  on public.expense_shares (group_id);
create index expense_shares_member on public.expense_shares (member_id);
```

#### `expense_items`, `expense_item_shares` (itemized bills, D22–D24)
```sql
create type public.item_kind  as enum ('item', 'tax', 'tip', 'service', 'discount');
create type public.item_split as enum ('equal', 'shares', 'exact', 'proportional');

create table public.expense_items (
  id            uuid primary key,
  expense_id    uuid not null,
  group_id      uuid not null,
  position      smallint not null default 0,
  kind          public.item_kind  not null default 'item',    -- 'item' or an adjustment line
  split         public.item_split not null default 'equal',
  name          text not null check (char_length(name) between 1 and 80),
  amount_minor  bigint not null check (amount_minor > 0),     -- a discount is stored positive and subtracted
  category_key  public.shared_category,                       -- items only
  check (kind <> 'item' or split <> 'proportional'),          -- 'proportional' is for adjustment lines
  check (kind = 'item' or category_key is null),
  foreign key (expense_id, group_id) references public.expenses (id, group_id) on delete cascade
);
create index expense_items_expense on public.expense_items (expense_id);

-- one row per participant of a line
create table public.expense_item_shares (
  item_id      uuid not null references public.expense_items(id) on delete cascade,
  expense_id   uuid not null,
  group_id     uuid not null,
  member_id    uuid not null,
  weight       numeric(12,4) check (weight > 0),          -- 'shares' split only ("portions" in the UI)
  exact_minor  bigint        check (exact_minor >= 0),    -- 'exact' split only
  owed_minor   bigint not null check (owed_minor >= 0),   -- computed by save_expense, never taken from the client
  primary key (item_id, member_id),
  foreign key (expense_id, group_id) references public.expenses (id, group_id) on delete cascade,
  foreign key (member_id,  group_id) references public.group_members (id, group_id)
);
create index expense_item_shares_group on public.expense_item_shares (group_id);
```

**Adjustment lines (tax, tip, service charge, discount) are an item `kind`, not a separate table (D22).** They need exactly what items need: an amount, an order, participant rows, a split, the same foreign keys, RLS, allowlist and allocator. A fixed per-person service charge is just an `exact` split, and "split by what each person had" is the `proportional` split. A separate table would duplicate all of that and add a second ordering problem.

**Only shared lines reach the server (D24).** A line is **personal-only** when its only participant is me **and** I'm the only payer of the bill. Personal-only lines stay on my phone (§9.8): not their names, not their amounts. Consequences:
- The server's `expenses.amount_minor` is the shared lines plus their share of tax, tip and service, minus their share of discounts. It is **not** the bill total when I had personal items.
- **If anyone else paid** (alone or with me), nothing is personal-only: an item that's only mine is shared, because I owe the payer for it.
- `save_expense` **rejects** a line whose only participant is the expense's only payer (`22023`). Such a line changes no balance, so if it ever arrives, the app has a bug that leaks personal data. The server refuses it rather than storing it.
- The check runs **after** allocation, on the computed amounts: a line where nobody but the only payer ends up owing anything is personal-only, so padding it with a participant who owes 0 (an `exact` share of 0, or a by-subtotal line including someone with no items) is rejected too.
- Fields a split doesn't use must be empty (`22023`): `share_input` only for `shares`/`percent`, `weight` only on `shares` lines, `exact_minor` only on `exact` lines. Otherwise they could carry arbitrary numbers to the server.

#### `expense_revisions` (undo for edits and deletes)
```sql
create table public.expense_revisions (
  id           bigint generated always as identity primary key,
  expense_id   uuid not null,
  group_id     uuid not null,
  version      bigint not null,             -- the version this snapshot represents
  snapshot     jsonb not null,              -- expense row + payers + shares + items (allowlisted fields only)
  replaced_by  uuid references auth.users(id) on delete set null,
  replaced_at  timestamptz not null default now(),
  foreign key (expense_id, group_id) references public.expenses (id, group_id) on delete cascade
);
create index expense_revisions_expense on public.expense_revisions (expense_id, id desc);
```
`save_expense` and `delete_expense` write the **previous** state here before changing anything. `revert_expense(expense_id, revision_id, base_version, mutation_id)` restores a snapshot as a **new** version: nothing is rewritten, and the revert itself appears in the activity log. The app offers **Undo** in the snackbar after an edit or delete, plus **History** with **Restore this version** on the expense screen.

#### `settlements` (their own records; payments and forgiveness)
```sql
create table public.settlements (
  id              uuid primary key,
  group_id        uuid not null references public.groups(id),
  kind            public.settlement_kind not null default 'payment',
  from_member_id  uuid not null,     -- the debtor (paid, or had the debt forgiven)
  to_member_id    uuid not null,     -- the creditor (received, or forgave)
  amount_minor    bigint not null check (amount_minor > 0),
  currency        char(3) not null references public.currencies(code),   -- = groups.currency (v1)
  settled_at      timestamptz not null,
  method          text check (method in ('cash','mobile_money','bank','other')),  -- null for forgiveness
  created_by      uuid references auth.users(id) on delete set null,
  last_mutation_id uuid,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  version         bigint not null default 1,
  deleted_at      timestamptz,
  deleted_by      uuid references auth.users(id) on delete set null,
  check (from_member_id <> to_member_id),
  check (kind = 'payment' or method is null),
  foreign key (from_member_id, group_id) references public.group_members (id, group_id),
  foreign key (to_member_id,   group_id) references public.group_members (id, group_id)
  -- no reference / transaction-id / note column: MoMo transaction IDs stay on the device
);
create index settlements_group_upd on public.settlements (group_id, updated_at);
```
**Forgiveness (decided):** the member who is owed can **forgive** all or part of a debt. It's recorded as `kind = 'forgiveness'` and appears in the activity log ("Alice forgave Bob 5,000 RWF"). For balances it counts exactly like a payment. In the personal ledger it moves no cash (§9.4). Only the **creditor** can record a forgiveness, or the group **owner or an admin** when the creditor is a placeholder with no account (D19). That case is logged **on behalf of** the placeholder: the `settlement.forgiven` activity row has `actor_id` = the admin and `summary.on_behalf_of` = the placeholder's display name, shown as "Alice forgave Bob 5,000 RWF on behalf of Grandma". `created_by` on the settlement is the admin, so the record always traces to a real account. An admin can't use this to forgive **their own** debt to a placeholder (`42501`). `save_settlement` checks that the amount is no more than what the debtor currently owes the creditor **directly**; the simplified-debts allowance (§4.6) applies to payments only.

#### `activity` (append-only feed, written only by triggers)
```sql
create table public.activity (
  id          bigint generated always as identity primary key,
  group_id    uuid not null references public.groups(id) on delete cascade,
  actor_id    uuid references auth.users(id) on delete set null,
  kind        text not null,
  -- expense.created | expense.updated | expense.deleted | expense.restored | expense.reverted
  -- settlement.created | settlement.forgiven | settlement.updated | settlement.deleted
  -- member.joined | member.added | member.left | member.removed | member.role_changed | member.account_deleted
  -- group.created | group.updated | group.archived | group.unarchived
  entity_id   uuid,
  summary     jsonb not null default '{}'::jsonb,   -- only title, amount_minor, currency, display names (member, from, to, on_behalf_of), role
  created_at  timestamptz not null default now()
);
create index activity_group_id on public.activity (group_id, id desc);
```

### 4.5 Integrity triggers

```sql
create trigger touch before insert or update on public.profiles      for each row execute function private.touch_row();
create trigger touch before insert or update on public.groups        for each row execute function private.touch_row();
create trigger touch before insert or update on public.group_members for each row execute function private.touch_row();
create trigger touch before insert or update on public.expenses      for each row execute function private.touch_row();
create trigger touch before insert or update on public.settlements   for each row execute function private.touch_row();

-- one currency per group (v1)
create or replace function private.enforce_group_currency() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.currency <> (select g.currency from public.groups g where g.id = new.group_id) then
    raise exception 'currency must match the group currency' using errcode = '23514';
  end if;
  return new;
end $$;
create trigger group_currency before insert or update on public.expenses    for each row execute function private.enforce_group_currency();
create trigger group_currency before insert or update on public.settlements for each row execute function private.enforce_group_currency();

create or replace function private.lock_group_currency() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.currency <> old.currency and (
       exists (select 1 from public.expenses    e where e.group_id = new.id and e.deleted_at is null) or
       exists (select 1 from public.settlements s where s.group_id = new.id and s.deleted_at is null)) then
    raise exception 'group currency cannot change once it has expenses or settlements' using errcode = '23514';
  end if;
  return new;
end $$;
create trigger lock_currency before update of currency on public.groups for each row execute function private.lock_group_currency();

-- Σ payers = Σ shares = amount, checked at COMMIT
create or replace function private.assert_expense_balanced(p_expense_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare v_amount bigint; v_paid bigint; v_owed bigint;
begin
  select amount_minor into v_amount from public.expenses where id = p_expense_id;
  if not found then return; end if;
  select coalesce(sum(paid_minor),0) into v_paid from public.expense_payers where expense_id = p_expense_id;
  select coalesce(sum(owed_minor),0) into v_owed from public.expense_shares where expense_id = p_expense_id;
  if v_paid <> v_amount or v_owed <> v_amount then
    raise exception 'expense % does not balance (amount %, paid %, owed %)', p_expense_id, v_amount, v_paid, v_owed
      using errcode = '23514';
  end if;
end $$;

create or replace function private.check_expense_totals() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_table_name = 'expenses' then
    perform private.assert_expense_balanced(coalesce(new.id, old.id));
  else
    perform private.assert_expense_balanced(coalesce(new.expense_id, old.expense_id));
  end if;
  return null;
end $$;
create constraint trigger expense_totals after insert or update on public.expenses
  deferrable initially deferred for each row execute function private.check_expense_totals();
create constraint trigger expense_totals after insert or update or delete on public.expense_payers
  deferrable initially deferred for each row execute function private.check_expense_totals();
create constraint trigger expense_totals after insert or update or delete on public.expense_shares
  deferrable initially deferred for each row execute function private.check_expense_totals();

-- Defensive: any child change bumps the parent, so it gets synced. The gawa.saving_expense flag
-- only skips a redundant update inside save_expense. It is NOT a security check: clients can't
-- write these tables at all (no grants, §5.2), so every change comes through a definer RPC.
create or replace function private.bump_parent_expense() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if coalesce(current_setting('gawa.saving_expense', true), '') <> 'on' then
    update public.expenses set updated_at = clock_timestamp()
     where id = coalesce(new.expense_id, old.expense_id);
  end if;
  return null;
end $$;
create trigger bump_parent after insert or update or delete on public.expense_payers      for each row execute function private.bump_parent_expense();
create trigger bump_parent after insert or update or delete on public.expense_shares      for each row execute function private.bump_parent_expense();
create trigger bump_parent after insert or update or delete on public.expense_items       for each row execute function private.bump_parent_expense();
create trigger bump_parent after insert or update or delete on public.expense_item_shares for each row execute function private.bump_parent_expense();
```
Rules that depend on the split method are checked in `save_expense` (with the computation in §4.7):
- `equal`: owed amounts are within 1 minor unit of each other.
- `percent`: `Σ share_input = 100`.
- `shares`: every `share_input > 0`.
- `itemized`: `Σ items ≤ amount`.

### 4.6 Write RPC for expenses (atomic, version-checked, with a revision)

```sql
create or replace function public.save_expense(
  p_expense      jsonb,   -- {id, group_id, title, amount_minor, currency, category_key, spent_at, split_method,
                          --  payers:[{member_id, paid_minor}], shares:[{member_id, owed_minor, share_input}],
                          --  items:[{id, position, kind, split, name, amount_minor, category_key,
                          --          shares:[{member_id, weight, exact_minor}]}]}   (shared lines only, D24)
  p_base_version bigint,  -- null for a create
  p_mutation_id  uuid     -- outbox entry id; makes retries idempotent
) returns jsonb
language plpgsql security definer set search_path = '' as $$   -- definer: RLS does NOT apply below
declare
  v_uid     uuid := auth.uid();
  v_exists  boolean;
  v_id      uuid := (p_expense->>'id')::uuid;
  v_group   uuid := (p_expense->>'group_id')::uuid;
  v_cur     public.expenses%rowtype;
  v_version bigint;
  v_key     text;     -- not "k": it would clash with the kk(k) column alias below
begin
  for v_key in select jsonb_object_keys(p_expense) loop        -- allowlist: e.g. "note" is rejected
    if v_key not in ('id','group_id','title','amount_minor','currency','category_key','spent_at',
                 'split_method','payers','shares','items') then
      raise exception 'field % is not allowed', v_key using errcode = '22023';
    end if;
  end loop;
  -- nested allowlists too, so nothing (e.g. a "note") can hide inside a payer, share or item
  if exists (select 1 from jsonb_array_elements(coalesce(p_expense->'payers','[]')) x, jsonb_object_keys(x) as kk(k)
             where k not in ('member_id','paid_minor'))
  or exists (select 1 from jsonb_array_elements(coalesce(p_expense->'shares','[]')) x, jsonb_object_keys(x) as kk(k)
             where k not in ('member_id','owed_minor','share_input'))
  or exists (select 1 from jsonb_array_elements(coalesce(p_expense->'items','[]')) x, jsonb_object_keys(x) as kk(k)
             where k not in ('id','position','kind','split','name','amount_minor','category_key','shares'))
  or exists (select 1 from jsonb_array_elements(coalesce(p_expense->'items','[]')) i,
                           jsonb_array_elements(coalesce(i->'shares','[]')) x, jsonb_object_keys(x) as kk(k)
             where k not in ('member_id','weight','exact_minor')) then
    raise exception 'nested field not allowed' using errcode = '22023';
  end if;

  -- Explicit checks, because a definer function bypasses RLS:
  if v_uid is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  select * into v_cur from public.expenses where id = v_id for update;
  v_exists := found;
  if v_exists and v_cur.group_id is distinct from v_group then
    raise exception 'group_id is immutable' using errcode = '42501';
  end if;
  if not private.can_write(v_group) then      -- caller is an active member of a non-archived group
    raise exception 'not an active member of this group' using errcode = '42501';
  end if;
  -- Every member_id in payers, shares and item shares must belong to v_group. The composite
  -- foreign keys (member_id, group_id) -> group_members (id, group_id) enforce it (23503).

  perform set_config('gawa.saving_expense', 'on', true);

  if v_exists then
    if v_cur.last_mutation_id = p_mutation_id then
      return jsonb_build_object('status','ok','version',v_cur.version);       -- retry of a save that already succeeded
    end if;
    if v_cur.version is distinct from p_base_version then
      return jsonb_build_object('status','conflict','server', private.expense_snapshot(v_id));
    end if;
    perform private.write_expense_revision(v_id);      -- definer: snapshot built server-side
    update public.expenses set
      title = p_expense->>'title', amount_minor = (p_expense->>'amount_minor')::bigint,
      currency = p_expense->>'currency', category_key = p_expense->>'category_key',
      spent_at = (p_expense->>'spent_at')::timestamptz,
      split_method = (p_expense->>'split_method')::public.split_method,
      updated_by = auth.uid(), last_mutation_id = p_mutation_id
    where id = v_id returning version into v_version;
  else
    insert into public.expenses (id, group_id, title, amount_minor, currency, category_key, spent_at,
                                 split_method, created_by, updated_by, last_mutation_id)
    values (v_id, v_group, p_expense->>'title', (p_expense->>'amount_minor')::bigint, p_expense->>'currency',
            coalesce(p_expense->>'category_key','other'), (p_expense->>'spent_at')::timestamptz,
            (p_expense->>'split_method')::public.split_method, auth.uid(), auth.uid(), p_mutation_id)
    returning version into v_version;
  end if;

  delete from public.expense_payers where expense_id = v_id;
  delete from public.expense_shares where expense_id = v_id;
  delete from public.expense_items  where expense_id = v_id;     -- cascades to item shares

  insert into public.expense_payers (expense_id, group_id, member_id, paid_minor)
  select v_id, v_group, (p->>'member_id')::uuid, (p->>'paid_minor')::bigint
  from jsonb_array_elements(p_expense->'payers') p;

  insert into public.expense_shares (expense_id, group_id, member_id, owed_minor, share_input)
  select v_id, v_group, (s->>'member_id')::uuid, (s->>'owed_minor')::bigint, (s->>'share_input')::numeric
  from jsonb_array_elements(p_expense->'shares') s;

  insert into public.expense_items (id, expense_id, group_id, position, kind, split, name, amount_minor, category_key)
  select (i->>'id')::uuid, v_id, v_group, coalesce((i->>'position')::smallint,0),
         coalesce(i->>'kind','item')::public.item_kind, coalesce(i->>'split','equal')::public.item_split,
         i->>'name', (i->>'amount_minor')::bigint, i->>'category_key'
  from jsonb_array_elements(coalesce(p_expense->'items','[]'::jsonb)) i;

  insert into public.expense_item_shares (item_id, expense_id, group_id, member_id, weight, exact_minor, owed_minor)
  select (i->>'id')::uuid, v_id, v_group, (s->>'member_id')::uuid,
         (s->>'weight')::numeric, (s->>'exact_minor')::bigint, 0          -- owed_minor is computed next
  from jsonb_array_elements(coalesce(p_expense->'items','[]'::jsonb)) i,
       jsonb_array_elements(i->'shares') s;

  -- The server computes every owed_minor itself (§4.7): item shares, adjustments, member totals.
  -- The client's `shares` are only its preview: any difference is rejected (22023, the server's
  -- result in the error detail), so the app's preview and the stored split can never disagree.
  -- Also rejects personal-only lines (D24) and totals that don't add up (23514).
  perform private.compute_expense_shares(v_id);
  return jsonb_build_object('status','ok','version',v_version);
end $$;
```
`private.expense_snapshot(id)` builds the expense, payers, shares, and items as JSON from **allowlisted columns only**. `private.compute_expense_shares` computes and checks the split (§4.7), including the rules listed at the end of §4.5.

`private.write_expense_revision(id)` builds the snapshot with `private.expense_snapshot` and inserts the `expense_revisions` row with `replaced_by = auth.uid()`. It's an **internal** helper: only the definer RPCs call it, and `authenticated` has no EXECUTE on it and no INSERT on `expense_revisions` (§5.2). A client can never write its own JSON into `snapshot`, which keeps the privacy rule that JSON columns are only built by the server (§2.4).

**Why the write RPCs are `security definer` (D21).** If clients could also write `expenses`, `settlements` and the expense child tables directly through the Data API, they could skip everything this function enforces: the version check, the revision (so undo and history), mutation-id idempotency, the split-method rules, and in `save_settlement` the "no more than the current debt" check. A trigger can't reliably tell an RPC write from a direct one: a marker like `gawa.saving_expense` can be set by any SQL running as the user. So `authenticated` has **no INSERT, UPDATE or DELETE** on those tables (§5.2), and the write RPCs run as the table owner instead.

Other RPCs:

| RPC | Mode | Notes |
|---|---|---|
| `create_group(id, name, color_hex, currency, my_display_name)` | definer | inserts the group plus the caller's `owner` membership |
| `delete_expense(id, base_version, mutation_id)` / `restore_expense(…)` / `revert_expense(id, revision_id, base_version, mutation_id)` | definer | soft delete, undo, and restoring a revision (writes a revision first, via `private.write_expense_revision`). Group taken from the stored expense; `private.can_write` |
| `save_settlement(payload, base_version, mutation_id)` / `delete_settlement(id, base_version, mutation_id)` | definer | payload allowlist; version check; `private.can_write`. **Kind rules:** a payment is recorded by the payer, the receiver, or an admin; a forgiveness only by the creditor, or by the owner/an admin when the creditor is a placeholder (logged "on behalf of", D19). The amount must be **≤ what the debtor currently owes the creditor** (`23514`). With `simplify_debts` on, a suggested **payment** can go between two people with no direct debt, so for payments the limit is the larger of the pair debt and min(what the debtor owes overall, what the creditor is owed overall); a forgiveness is always limited to the direct pair debt. An admin can't forgive their own debt on a placeholder's behalf. Edits and soft deletes: the creator or an admin |
| `leave_group(group_id)` | definer | **refused unless my net balance is 0** (§5.4); the owner must hand over ownership first, unless nobody else with an account is left, in which case the group is **archived**. My role drops to `member` and my unrevoked invites to the group are revoked |
| `remove_member(member_id)` | definer | admins only; **refused unless that member's net is 0**. Their role drops to `member` (a returning member is never re-admitted with an old role) and their invites are revoked |
| `set_member_role(member_id, role)` | definer | owner/admin rules |
| `archive_group` / `unarchive_group` | definer | archiving requires every member's net to be 0 |
| `create_invite(group_id, placeholder_member_id?, max_uses?, expires_in?)` / `preview_invite(code)` / `accept_invite(code, display_name)` / `revoke_invite(invite_id)` | definer | §7 |
| `sync_pull(since?, last_activity_id?, group_id?)` / `sync_pull_group(group_id)` | invoker | §8 (activity in pages of 1,000 with `activity_has_more`) |
| `delete_my_account()` | definer | **Step 1 of account deletion** (§11.3), called by the `delete-account` Edge Function with the user's own JWT. Group cleanup only: ownership passes to an admin (else the longest-standing active member with an account); every group the user was active in with **no other active member who has an account is archived**, not left ownerless; memberships become "Deleted user", `user_id` null, status `left` (so no invite can take them over, and nobody can rename them); the user's invites are revoked and the invite-attempt log is deleted. Idempotent. It does **not** delete the auth user |
| `keepalive()` | invoker | development only, §10.5 |

**Rules for every `security definer` function that `authenticated` can execute** (RLS doesn't apply inside them):
1. `set search_path = ''`, fully qualified names (tested: every definer function in `public` and `private` has it).
2. Refuse when `auth.uid()` is null (`42501`).
3. Derive the group from the **stored** row when one exists (never trust the payload's `group_id` for an existing row; a mismatch is `42501`), then check `private.can_write(group)` or, for admin actions, `private.is_group_admin(group)`.
4. Validate every referenced id against that group: composite foreign keys for member ids, explicit checks otherwise.
5. Return only data the caller could read through RLS anyway.

**Balance rules shared by every write that moves money** (`save_expense`, `delete_expense`, `restore_expense`, `revert_expense`, `save_settlement`, `delete_settlement`, `leave_group`, `remove_member`, `archive_group`):
- **One writer per group at a time:** each takes `private.lock_group(group)` (`for no key update` on the group row) before reading balances, so a "net is 0" check can't race with a concurrent expense or settlement.
- **Former members' balances are frozen.** Someone who left or was removed did so at net 0 (or, for a deleted account, with whatever was left). Nobody can add them to an expense they weren't already on (`22023`), and no write may move a former member's net **away from 0** (`private.assert_inactive_nets`, `23514`). Moving it toward 0 (e.g. forgiving a deleted account's debt) is allowed.

### 4.7 How shares are computed (the server and the app use the same rules)

`private.compute_expense_shares(expense_id)` runs inside `save_expense` (definer, not granted to anyone). The app runs the same algorithm in `budget/lib/services/split_calculator.dart` to show the preview. **The server never trusts client-sent amounts:** it recomputes them and rejects the save if the client's `shares` differ.

**Order of computation (itemized expenses):**
1. **Each `item` line** is divided among its participants:
   - `equal` (default): weight 1 each;
   - `shares`: by `weight` ("portions" in the UI);
   - `exact`: `exact_minor` per participant, which must add up to the line amount (`22023` otherwise).
2. **Each member's subtotal** = the sum of their `item` amounts.
3. **Each adjustment line** (tax, tip, service, discount, in `position` order):
   - `proportional` (default): divided among its participants **in proportion to their subtotals** (`22023` if those subtotals are all 0);
   - `equal`, `shares` or `exact`: as in step 1 (e.g. a fixed service charge per person).
4. **Member total** = items + tax + tip + service − discount. A member's total can't go below 0, and the discounts can't exceed the items total (`22023`).
5. **Checks:**
   - `expenses.amount_minor` = Σ items + Σ tax/tip/service − Σ discounts (`23514`);
   - Σ payers = amount (`23514`);
   - no personal-only line (D24, `22023`);
   - the client's `shares` equal the computed totals for every member (`22023`).
   Then `expense_shares.owed_minor` and `expense_item_shares.owed_minor` are written from the server's result.

The non-itemized methods use the same allocator: `equal` (weight 1), `shares` and `percent` (`share_input` as the weight). For `exact`, the amounts must add up to the total.

**Rounding: largest remainder, ties broken by member id (D23).** For an amount `A ≥ 0` and participants with weights `wᵢ > 0`:
1. Scale every weight to an integer (`wᵢ × 10⁴`; weights have at most 4 decimals), so all arithmetic is exact. Use **no floating point**: `numeric` in Postgres and `BigInt` in Dart.
2. `W = Σ wᵢ`. Each participant gets `qᵢ = ⌊A·wᵢ / W⌋`, with remainder `rᵢ = A·wᵢ mod W`.
3. `L = A − Σ qᵢ` units are left over (`0 ≤ L < n`). They go one each to the `L` participants with the **largest `rᵢ`**; on equal `rᵢ`, the **smaller member id** wins. Member ids compare as lowercase canonical UUID strings, which is the same as Postgres's `uuid` order.

```sql
create or replace function private.allocate(p_amount bigint, p_members uuid[], p_weights numeric[])
returns table (member_id uuid, owed_minor bigint)
language sql immutable set search_path = '' as $$
  with w as (
    select u.m as member_id, round(u.wt * 10000)::numeric as w
    from unnest(p_members, p_weights) as u(m, wt)
  ), tot as (select sum(w) as total from w),
  q as (
    select w.member_id, div(p_amount * w.w, tot.total) as base, mod(p_amount * w.w, tot.total) as rem
    from w, tot
  ), lo as (select p_amount - sum(base) as left_over from q)
  select q.member_id,
         (q.base + case when row_number() over (order by q.rem desc, q.member_id) <= lo.left_over
                        then 1 else 0 end)::bigint
  from q, lo;
$$;
-- Callers validate first: same array lengths, distinct members, every weight > 0.
```

**Shared test vectors.** `supabase/tests/fixtures/split_vectors.json` is the single source. The Dart unit test reads it directly. `tool/gen_split_vector_tests.dart` turns it into `supabase/tests/split_vectors_test.sql`, and CI regenerates that file and fails if it differs (`git diff --exit-code`). Vectors (A, B, C are member ids with A < B < C):

| Case | Amount | Weights | Result (A, B, C) |
|---|---|---|---|
| equal, remainder 1 | 100 | 1, 1, 1 | 34, 33, 33 |
| equal, remainder 1 | 10 | 1, 1, 1 | 4, 3, 3 |
| equal, tie broken by id (input order C, A, B) | 2 | 1, 1, 1 | 1, 1, 0 |
| equal, exact | 24,000 | 1, 1, 1 | 8,000, 8,000, 8,000 |
| portions 1.5 / 1 / 0.5 (extra unit to C, not A) | 1,000 | 1.5, 1, 0.5 | 500, 333, 167 |
| tax by subtotal | 1,000 | 8,000, 8,000, 8,000 | 334, 333, 333 |
| tip by subtotal (extra units to C and B) | 999 | 5,000, 3,000, 2,000 | 499, 300, 200 |
| tax by subtotal, exact | 2,400 | 8,000, 8,000, 8,000 | 800, 800, 800 |
| zero amount | 0 | 1, 1 (A, B) | 0, 0 |
| one participant | 777 | 2.5 (B only) | B 777 |

### 4.8 Size limits

Every list a client can grow has a cap, so one member can't bloat a group, its sync payload or the database. The caps live in one function, `private.cap(key)` (migration 1). Going over one raises **`54000`** (`program_limit_exceeded`) with the message `limit reached: <key> (max <n>)` and the key as the `HINT`; the app maps the hint to a friendly message. Tested in `limits_test.sql`.

| Key | Cap | Enforced by |
|---|---|---|
| `active_members_per_group` | 50 (accounts + placeholders) | trigger on `group_members` insert and on re-activation (rejoin), so it covers `accept_invite`, placeholder inserts and any future path |
| `member_rows_per_group` | 200 (every row ever, incl. left/removed/deleted) | same trigger |
| `payers_per_expense` | 50 | `save_expense`, on the payload before anything is parsed |
| `shares_per_expense` | 50 | `save_expense` |
| `items_per_expense` | 100 (items + tax/tip/service/discount lines) | `save_expense` |
| `item_shares_per_expense` | 1,000 (participants summed over all lines) | `save_expense` |
| `groups_created_per_day` | 20 per user, rolling 24 h | trigger on `groups` insert (a retried `create_group` inserts nothing and doesn't count) |
| `open_invites_per_group` | 20 (not revoked, expired or used up) | trigger on `group_invites` insert |
| `invites_created_per_group_per_day` | 50, rolling 24 h (so create + revoke can't grow the table) | same trigger |

The triggers take the group lock (or a per-user advisory lock for groups) before counting, so two concurrent writes can't both slip under a cap. Payers, shares and item participants are also bounded by the member cap, because each must be a member of the group. Expenses and settlements per group are **not** capped; the sync payload they produce is handled by paging (§8.2, L11).


---

## 5. Row Level Security

### 5.1 Membership helpers and why they avoid recursion

A policy on `group_members` that queries `group_members` makes Postgres evaluate that same policy again for the inner query. The result is **`infinite recursion detected in policy for relation "group_members"`** (`42P17`). The same thing happens indirectly when the `expenses` policies read `group_members`.

The fix is to do the membership lookup inside **`security definer`** functions owned by `postgres`, the table owner. RLS isn't `FORCE`d, so these functions bypass RLS and can't recurse. Rules for these functions:
- `set search_path = ''` with fully qualified names;
- kept in the **`private`** schema, which the Data API doesn't expose;
- marked `stable`, with `(select auth.uid())` so it's evaluated once per statement;
- backed by the `group_members (user_id, group_id)` index.

```sql
create or replace function private.my_member(p_group_id uuid)
returns public.group_members language sql stable security definer set search_path = '' as $$
  select gm.* from public.group_members gm
  where gm.group_id = p_group_id and gm.user_id = (select auth.uid())
$$;

-- "is member of group": the main check used by almost every policy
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
                   and gm.status = 'active' and gm.role in ('owner','admin'))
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

-- writes need: active member + writable (not archived) group
create or replace function private.can_write(p_group_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select private.is_active_member(p_group_id) and private.group_is_writable(p_group_id)
$$;

-- Policies and invoker RPCs run as the caller, so `authenticated` needs USAGE on `private`
-- and EXECUTE on exactly the helpers they call. Nothing else in `private` (trigger functions
-- need no EXECUTE grant: Postgres doesn't check it when a trigger fires).
revoke all on schema private from public, anon, authenticated, service_role;
grant usage on schema private to authenticated;
revoke all on all functions in schema private from public, anon, authenticated, service_role;
grant execute on function
  private.my_member(uuid), private.is_active_member(uuid), private.is_any_member(uuid),
  private.is_group_admin(uuid), private.group_is_writable(uuid), private.involved_in_expense(uuid),
  private.my_left_at(uuid), private.shares_group_with(uuid), private.can_write(uuid)
  to authenticated;
-- Not granted: expense_snapshot, compute_expense_shares, allocate, write_expense_revision and every
-- trigger function. Only the definer RPCs call them, running as the function owner.
```

**Every definer helper that `authenticated` can execute checks membership itself, and answers only about the caller.** None of them takes a user id and returns another user's data:

| Helper | Membership check inside |
|---|---|
| `my_member`, `my_left_at` | filters on `user_id = auth.uid()`: returns the caller's own row or nothing |
| `is_active_member`, `is_any_member`, `is_group_admin` | filters on `user_id = auth.uid()` |
| `group_is_writable` | requires `is_any_member(group)`, so it says nothing about other groups |
| `can_write` | `is_active_member` and `group_is_writable` |
| `involved_in_expense` | only the caller's member rows (`user_id = auth.uid()`) |
| `shares_group_with(user)` | only groups the caller is in (`a.user_id = auth.uid()`) |

### 5.2 Privileges: explicit grants only

**Project settings (dev, and the same for prod):** "Grant API access to new tables automatically" is **OFF**; "Enable RLS on new tables automatically" is **ON**. Migrations **don't rely on either setting**: the local stack (`supabase start`) and a re-created project may have different defaults, and the tests must pass in all of them. So every migration states its privileges itself:

1. **RLS:** every table gets `alter table … enable row level security` in the migration that creates it, including `private` tables (§5.3).
2. **Tables and views:** `revoke all on <object> from public, anon, authenticated, service_role`, then `grant` exactly the privileges listed below, **to `authenticated` only**. Use column-level grants where only some columns may change. **Expenses, their child tables, settlements, revisions and activity get no INSERT, UPDATE or DELETE at all:** they change only through the definer RPCs (§4.6, D21).
3. **`anon` gets nothing**, except EXECUTE on `keepalive()` (§10.5), which the design requires.
4. **`service_role` gets nothing.** It bypasses RLS but still needs grants, and no server code needs table access in v1. Account deletion uses the Auth admin API, and `profiles` goes through `on delete cascade`. If server code ever needs a grant, add it explicitly, with a comment, and to the grants test.
5. **Functions:** Postgres grants EXECUTE on every new function to `PUBLIC` by default, **whatever the Supabase setting says**. Every migration that creates a function revokes it from `public, anon, authenticated, service_role` and then grants EXECUTE by name (§5.1, below).
6. **Sequences:** no grants. Identity columns (`activity.id`, `expense_revisions.id`) are filled only by `security definer` code: the activity triggers (`private.log_*`, definer) and `private.write_expense_revision`.
7. **Default privileges:** the first migration also removes the defaults for objects that `postgres` creates, as a backstop:

```sql
-- 0001: backstop. Objects created later by `postgres` (our migrations) get nothing automatically.
alter default privileges for role postgres in schema public, private
  revoke all on tables    from public, anon, authenticated, service_role;
alter default privileges for role postgres in schema public, private
  revoke all on sequences from public, anon, authenticated, service_role;
alter default privileges for role postgres in schema public, private
  revoke all on functions from public, anon, authenticated, service_role;
```

The complete set of grants (each table's grants live in the migration that creates the table):

```sql
revoke all on all tables    in schema public from public, anon, authenticated, service_role;
revoke all on all sequences in schema public from public, anon, authenticated, service_role;
revoke all on all functions in schema public from public, anon, authenticated, service_role;

-- read access (RLS decides which rows)
grant select on public.currencies to authenticated;
grant select on public.profiles, public.groups, public.group_members, public.group_invites,
                public.expenses, public.expense_payers, public.expense_shares, public.expense_items,
                public.expense_item_shares, public.expense_revisions, public.settlements,
                public.activity to authenticated;
grant select on public.group_member_balances, public.group_pair_balances to authenticated;  -- security_invoker views (§6)

-- Direct writes only where RLS alone is enough (simple fields, checked by the policies in §5.3).
-- NO insert/update/delete on expenses, expense_payers, expense_shares, expense_items,
-- expense_item_shares, settlements, expense_revisions or activity: the definer RPCs (§4.6) are the
-- only write path, so versions, revisions, idempotency and amount checks can't be skipped.
grant update (display_name, avatar_url, default_currency) on public.profiles to authenticated;
grant update (name, color_hex, currency, simplify_debts, members_can_invite) on public.groups to authenticated;
grant insert (id, group_id, display_name), update (display_name) on public.group_members to authenticated;

grant execute on function
  public.save_expense, public.delete_expense, public.restore_expense,
  public.revert_expense, public.save_settlement, public.delete_settlement, public.create_group,
  public.leave_group, public.remove_member, public.set_member_role, public.archive_group,
  public.unarchive_group, public.create_invite, public.revoke_invite, public.preview_invite,
  public.accept_invite, public.sync_pull, public.sync_pull_group, public.delete_my_account
  to authenticated;
grant execute on function public.keepalive to anon;     -- dev keepalive only (§10.5); returns 'ok', reads nothing
```
Column-level grants mean `archived_at`, `role`, `status`, `user_id`, `version`, and `created_by` can only change through the RPCs.

#### Grants test (pgTAP, `supabase/tests/privileges_test.sql`, run in CI)

It compares **every** privilege that `public` (the pseudo-role), `anon`, `authenticated` and `service_role` hold in the `public` and `private` schemas against an exact list, at table, view, sequence, column and function level. A grant that's added, removed or widened without updating this file fails CI. A function with no ACL counts as "EXECUTE for PUBLIC", so a forgotten `revoke` shows up as a failure.

```sql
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
```
Two separate assertions repeat what `set_eq` already covers for `anon` and `service_role`, so a failure names the role directly. Functions are compared by name: an overload with a different grant still shows up, since it adds a `name():role:privilege` entry that isn't on the list.

#### Drift check on hosted projects (read-only, `supabase/checks/api_privileges.sql`)

The pgTAP test only sees the local database built from our migrations. A hosted project can also hold objects **we didn't create** (dashboard settings, platform features), so the same list is checked against it with a single read-only query: no temp objects, run in a read-only transaction, safe on any project.

```bash
supabase db query --remote --read-only -f supabase/checks/api_privileges.sql   # the linked project
```

It returns one row per privilege an API role holds in `public`/`private`, plus one per broken invariant, with a `status`: `ok` (reviewed and present), **`NOT_REVIEWED`** (drift: an API role holds something not on the list), **`MISSING`** (a reviewed privilege is absent: a migration wasn't applied) or **`PROBLEM`** (a definer function without a pinned `search_path`, a table without RLS, or a privilege on the `private` schema beyond `authenticated` USAGE). Clean = only `ok` rows. CI runs it on the fresh local database after the pgTAP tests and fails on any other row, so its list can't drift from `privileges_test.sql`'s. **Run it after every `db push`, after changing project settings in the dashboard, and before launch on prod (L8).**

**Objects we don't create.** The dashboard setting "Enable RLS on new tables automatically" adds `public.rls_auto_enable()` (`SECURITY DEFINER`, owned by `postgres`, returning `event_trigger`) and the event trigger `ensure_rls` (`ddl_command_end` on `CREATE TABLE`, `CREATE TABLE AS`, `SELECT INTO`). With its default ACL, PUBLIC (so `anon` and `authenticated`) could execute it, and the API listed it as `/rest/v1/rpc/rls_auto_enable`. A direct call already failed ("trigger functions can only be called as triggers"), but migration 13 (`20261205000100_platform_function_grants.sql`) revokes EXECUTE anyway, guarded so it does nothing where the function doesn't exist (the local stack). Revoking doesn't stop the event trigger: Postgres checks EXECUTE only on direct calls, never when a function fires as a trigger (verified locally: with EXECUTE revoked, a table created by a role without EXECUTE still got RLS). If the setting is toggled and the function recreated, the drift check flags it again.

**Security Advisor: expected warnings.** The Advisor warns that `authenticated` can execute `SECURITY DEFINER` functions for **our own reviewed RPCs and policy helpers**: the `public.*` RPCs (`save_expense` … `delete_my_account`) and the `private.*` helpers on the list above. That is by design (D21: every write goes through a definer RPC that checks `auth.uid()`, membership and the stored group itself, §4.6), and each one is on the reviewed list. Treat as real only a warning for a function **not** on that list; the drift check shows the same thing as `NOT_REVIEWED`.


### 5.3 Policies (every table)

```sql
alter table public.currencies          enable row level security;
alter table public.profiles            enable row level security;
alter table public.groups              enable row level security;
alter table public.group_members       enable row level security;
alter table public.group_invites       enable row level security;
alter table public.expenses            enable row level security;
alter table public.expense_payers      enable row level security;
alter table public.expense_shares      enable row level security;
alter table public.expense_items       enable row level security;
alter table public.expense_item_shares enable row level security;
alter table public.expense_revisions   enable row level security;
alter table public.settlements         enable row level security;
alter table public.activity            enable row level security;
alter table private.invite_attempts    enable row level security;   -- no policies (§4.4)

create policy currencies_read on public.currencies for select to authenticated using (true);

-- profiles
create policy profiles_select on public.profiles for select to authenticated
  using (id = (select auth.uid()) or private.shares_group_with(id));
create policy profiles_update on public.profiles for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

-- groups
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

-- group_invites (create/revoke/accept via RPC); only active members, and code_hash is
-- not granted at all (column grants, §5.2)
create policy invites_select on public.group_invites for select to authenticated
  using (private.is_active_member(group_id)
         and (private.is_group_admin(group_id) or created_by = (select auth.uid())));

-- expenses: active members read all; former members read only their own
create policy expenses_select on public.expenses for select to authenticated
  using (private.is_active_member(group_id)
         or (private.is_any_member(group_id) and private.involved_in_expense(id)));
-- No INSERT/UPDATE/DELETE policies: clients have no write grants on expenses, its child tables,
-- revisions or settlements (§5.2, D21). Any active member may edit or delete (D4), checked
-- in the definer RPCs with private.can_write. Deletes are soft deletes.

-- expense children (identical read rules for all four tables; written only by save_expense)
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

-- revisions: same visibility as the expense; written only by private.write_expense_revision
create policy revisions_select on public.expense_revisions for select to authenticated
  using (private.is_active_member(group_id)
         or (private.is_any_member(group_id) and private.involved_in_expense(expense_id)));

-- settlements
create policy settlements_select on public.settlements for select to authenticated
  using (private.is_active_member(group_id)
         or (private.is_any_member(group_id)
             and (private.my_member(group_id)).id in (from_member_id, to_member_id)));
-- No write policies: settlements are written only by save_settlement / delete_settlement (definer),
-- which apply the payment and forgiveness rules and the amount check (§4.6).

-- activity: active members see all; former members until they left
create policy activity_select on public.activity for select to authenticated
  using (private.is_active_member(group_id)
         or (private.is_any_member(group_id) and created_at <= private.my_left_at(group_id)));
```

### 5.4 Who can do what

| Action | Owner | Admin | Member | Former member | Non-member |
|---|---|---|---|---|---|
| See group, member list | ✅ | ✅ | ✅ | ✅ read-only | ❌ |
| See expenses / settlements | all | all | all | **only their own** (decided) | ❌ |
| See activity | all | all | all | up to `left_at` | ❌ |
| Add / edit / delete / undo / restore expense | ✅ | ✅ | ✅ (decided) | ❌ | ❌ |
| Record a payment | any | any | one they paid or received | ❌ | ❌ |
| **Forgive** a debt | owed to them, or for a placeholder | owed to them, or for a placeholder | **owed to them** | ❌ | ❌ |
| Edit / delete a settlement | ✅ | ✅ | ones they created | ❌ | ❌ |
| Add placeholder member | ✅ | ✅ | ✅ | ❌ | ❌ |
| Create invite | ✅ | ✅ | if `members_can_invite` | ❌ | ❌ |
| Remove member / change roles | ✅ | ✅ (not the owner) | ❌ | ❌ | ❌ |
| Archive / unarchive / settings | ✅ | ✅ | ❌ | ❌ | ❌ |
| Leave | after handing over ownership, balance 0 | balance 0 | balance 0 | n/a | n/a |
| Anything in an archived group | read-only for everyone | | | | |

**Leaving or removal with a non-zero balance (decided): blocked.** The app explains why and offers ways to clear the balance:
- **Settle up:** record a payment, made by the debtor or by the creditor confirming they received it.
- **Forgive:** the creditor writes off the debt.

Both are logged in the activity feed. Once the member's net is 0, leaving or removal works.

---

## 6. Balances

### 6.1 Per-member net (the source of truth)

**net = Σ paid − Σ owed + Σ settlements made − Σ settlements received.** Forgiveness counts as a settlement. Positive means the group owes you.

```sql
create or replace view public.group_member_balances with (security_invoker = true) as
select group_id, currency, member_id, sum(amt)::bigint as net_minor
from (
  select e.group_id, e.currency, p.member_id,  p.paid_minor  as amt
    from public.expense_payers p join public.expenses e on e.id = p.expense_id where e.deleted_at is null
  union all
  select e.group_id, e.currency, s.member_id, -s.owed_minor
    from public.expense_shares s join public.expenses e on e.id = s.expense_id where e.deleted_at is null
  union all
  select group_id, currency, from_member_id,  amount_minor from public.settlements where deleted_at is null
  union all
  select group_id, currency, to_member_id,   -amount_minor from public.settlements where deleted_at is null
) t
group by group_id, currency, member_id;
```
`security_invoker = true` makes the view run with the caller's permissions, so RLS applies. Without it, the view would leak every group's data. The `leave_group`, `remove_member`, and `archive_group` RPCs compute the same sums inside the definer function, so former-member visibility doesn't affect them. A former member's own balance shown in the app comes from the device cache.

### 6.2 Per-pair balances

Within each expense, whoever paid less than their share owes whoever paid more, in proportion to how much more each paid. Settlements and forgiveness reduce the debt directly between the two people.

```sql
create or replace view public.group_pair_balances with (security_invoker = true) as
with live as (
  select id, group_id, currency from public.expenses where deleted_at is null
),
nets as (
  select x.expense_id, x.member_id, sum(x.amt) as net
  from (select expense_id, member_id, paid_minor as amt from public.expense_payers
        union all
        select expense_id, member_id, -owed_minor from public.expense_shares) x
  group by x.expense_id, x.member_id
),
pos as (select expense_id, sum(net) as total_pos from nets where net > 0 group by expense_id),
flows as (
  select l.group_id, l.currency, d.member_id as debtor, c.member_id as creditor,
         (-d.net)::numeric * c.net / p.total_pos as amt
  from nets d
  join nets c on c.expense_id = d.expense_id and c.net > 0
  join pos  p on p.expense_id = d.expense_id
  join live l on l.id = d.expense_id
  where d.net < 0
  union all
  select group_id, currency, to_member_id, from_member_id, amount_minor::numeric
  from public.settlements where deleted_at is null
)
select group_id, currency,
       least(debtor, creditor)    as member_a,
       greatest(debtor, creditor) as member_b,
       round(sum(case when debtor < creditor then amt else -amt end))::bigint as a_owes_b_minor  -- <0 ⇒ b owes a
from flows
group by 1, 2, 3, 4
having round(sum(case when debtor < creditor then amt else -amt end)) <> 0;
```
Pair amounts are rounded once at the end and can be off by a minor unit (1 RWF at most). The per-member net is what counts.

### 6.3 Simplifying debts across the group

Runs **on the device** in a pure Dart `DebtSimplifier`, so it works offline and includes unsent changes:
- **Input:** per-member nets for the group's currency.
- **Algorithm:** greedy minimum cash flow. Match the largest debtor with the largest creditor and transfer `min(|debt|, credit)`. Ties are broken by `member_id`, so every device agrees. This gives at most *n − 1* transfers.
- **Output:** when `simplify_debts` is on, "Settle up" suggests these transfers; otherwise it uses the pair balances from §6.2.

Recording a suggestion creates an ordinary `settlements` row. A SQL version can be added later for a web client.

---

## 7. Invites (codes + share message in v1; App Links later)

All invite logic is **Postgres RPCs** (`security definer`). No Edge Function is needed until we email or text invites to people.

- **Code format:** 10 characters, Crockford base32 (no `I L O U`), shown as `XXXXX-XXXXX`. That's 50 random bits, made with `extensions.gen_random_bytes`. Only `sha256(normalised code)` is stored. The code is shown **once**, to the person who created it.
- **Sharing:** the app shares a text message (WhatsApp, SMS, …): *"Join my group 'Flat' on Gawa: code ABCDE-FGHJK (expires 9 Dec)."* App Links come later, once we own a domain (`https://<domain>/j/<code>` + `assetlinks.json`, with the release key's SHA-256).
- **Expiry:** 7 days by default (allowed range 1 hour to 30 days). **Uses:** `max_uses = 1` for a personal or placeholder-bound invite; `null` = unlimited until expiry, for a group chat.
- **Defences against guessing:**
  - 50-bit codes, **and** at most **10 failed attempts per user per hour** (`private.invite_attempts`);
  - captcha at sign-in;
  - only hashes stored;
  - the same "invalid" answer for unknown, expired, revoked, and used-up codes;
  - revocable;
  - a **removed** member can't rejoin with an invite created before their removal;
  - an invite only works while its creator is still an active member **allowed to invite** (owner/admin, or any member while `members_can_invite` is on). Leaving, removal and account deletion also revoke the person's invites;
  - `code_hash` isn't readable through the API (column grants): a 50-bit hash could be brute-forced offline;
  - a returning member always rejoins as a plain `member`.
- Invalid attempts **return** a status instead of raising an error, because an exception would roll back the logged attempt and the rate limit wouldn't work.
- `preview_invite(code)` returns only `{group_name, member_count, inviter_display_name, placeholder_name?}`. It's rate-limited in the same way.
- **Normalisation:** upper case, no dashes or spaces, and Crockford's look-alikes `O → 0`, `I`/`L → 1`, so a misread character still matches.
- **Already a member:** accepting returns `already_member` and doesn't use up the invite. Archived groups' invites are `invalid`. A placeholder-bound invite is always single-use.
- The SQL below is the design sketch; the migration (`20261204000900_invites.sql`) also serialises each user's attempts with an advisory lock (so parallel requests can't all slip under the failure limit) and re-checks the whole invite under the row lock.

```sql
create or replace function public.accept_invite(p_code text, p_display_name text)
returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  v_uid    uuid := auth.uid();
  v_hash   bytea := extensions.digest(convert_to(upper(replace(replace(trim(p_code),'-',''),' ','')), 'UTF8'), 'sha256');
  v_inv    public.group_invites%rowtype;
  v_member public.group_members%rowtype;
  v_fails  int;
begin
  if v_uid is null then raise exception 'not authenticated' using errcode = '42501'; end if;

  select count(*) into v_fails from private.invite_attempts
   where user_id = v_uid and not success and attempted_at > now() - interval '1 hour';
  if v_fails >= 10 then return jsonb_build_object('status','rate_limited'); end if;

  select * into v_inv from public.group_invites where code_hash = v_hash for update;
  if not found or v_inv.revoked_at is not null or v_inv.expires_at < now()
     or (v_inv.max_uses is not null and v_inv.use_count >= v_inv.max_uses) then
    insert into private.invite_attempts (user_id, success) values (v_uid, false);
    return jsonb_build_object('status','invalid');
  end if;

  select * into v_member from public.group_members where group_id = v_inv.group_id and user_id = v_uid;
  if found then
    if v_member.status = 'removed' and v_inv.created_at <= v_member.left_at then
      insert into private.invite_attempts (user_id, success) values (v_uid, false);
      return jsonb_build_object('status','invalid');
    end if;
    update public.group_members set status = 'active', left_at = null where id = v_member.id;
  elsif v_inv.placeholder_member_id is not null then
    update public.group_members
       set user_id = v_uid, joined_at = now(),
           display_name = coalesce(nullif(trim(p_display_name), ''), display_name)
     where id = v_inv.placeholder_member_id and user_id is null
     returning * into v_member;
  end if;

  if v_member.id is null then
    insert into public.group_members (id, group_id, user_id, display_name, role, status, joined_at, added_by)
    values (gen_random_uuid(), v_inv.group_id, v_uid, coalesce(nullif(trim(p_display_name), ''), 'Member'),
            'member', 'active', now(), v_inv.created_by);
  end if;

  update public.group_invites set use_count = use_count + 1 where id = v_inv.id;
  insert into private.invite_attempts (user_id, success) values (v_uid, true);
  return jsonb_build_object('status','joined','group_id', v_inv.group_id);
end $$;
```

---

## 8. Device sync

### 8.1 Principles
- **The server is the source of truth for shared data.** The Drift tables are a **cache** plus an **outbox**.
- **The UI reads only from Drift**, with unsent outbox changes shown on top (§8.5).
- **Writes go to Drift and the outbox first.** Client-generated UUIDs plus `mutation_id` make every push safe to retry.

### 8.2 Pull
- **Paging (done in P2, migration `20270101000100_sync_paging.sql`):** `sync_pull(p_since, p_last_activity_id, p_group_id, p_after jsonb, p_limit)` pages every entity with a keyset cursor on `(updated_at, id)` (activity on `id`), `p_limit` 200 by default (clamped 1–1000). Each response has `next` (one cursor per entity) and `has_more`. The client repeats the call with the **same** `p_since` and `p_after = next` until `has_more` is false; an entity missing from `p_after` on a later page is already complete and is skipped. `sync_pull_group(p_group_id, p_after, p_limit)` pages the same way.
- **`sync_pull(p_since timestamptz)`** (`security invoker`, so RLS applies) returns `server_time`, `memberships` (all of my `group_members` rows), plus every visible `groups`, `group_members`, `expenses` (with payers, shares, items, and revisions metadata), and `settlements` row whose `updated_at > p_since − 30 s`, and `activity` with `id > last_activity_id`.
- **Cursor:** `sync_state.pull_cursor = server_time` **of the first page**, once every page is applied. The 30-second overlap catches late commits. Upserts are idempotent (skipped when `version ≤ cached`).
- **Newly visible groups** (in `memberships` but not in the cache): `sync_pull_group(group_id)` fetches the whole group.
- **Left or removed:** the group stays cached as read-only with a banner. Nothing is deleted locally.
- **When to pull:** on start and when returning to the foreground, after every successful push, on pull-to-refresh, and on a Realtime ping.
- **Realtime is only a ping:** subscribe to `postgres_changes` `INSERT` on `activity` filtered to my groups. The payload is **never applied**; it only triggers `sync_pull`. A missed ping is harmless.
- **No push notifications in v1 (decided).** After a pull, the app may show a **local** notification ("Alice added 'Groceries' in Flat"), using the existing `flutter_local_notifications`.

- **Another account on this phone:** if `sync_state.owner_user_id` isn't the signed-in user, the group cache and outbox are wiped before the first pull. Sign-out wipes them too, after warning if changes are unsent.

### 8.3 Push and retries
- The outbox is processed **in order, one entry at a time**, whenever the device is online. A later edit to the same entity **replaces** an earlier one that hasn't been sent yet.
- **Results:**
  - `ok`: update the cached version and remove the entry.
  - `conflict`: see §8.4.
  - Network error or `5xx`: **exponential backoff with jitter** (2 s … 15 min), and keep going with entries for other entities.
  - **Permanent errors** (`42501`, `23514`, `22023`, archived group): mark the entry `failed` and show "Couldn't sync. Tap to review."
  - Session expired: pause and ask the user to sign in again.

### 8.4 Conflicts
- **The server wins.** Optimistic concurrency is checked **per expense** (with its payers, shares, and items) and **per settlement**.
- **On conflict:** replace the cache with the server copy, mark the outbox entry `conflict`, and show "Alice changed this expense while you were offline", with both versions side by side and two options: **Re-apply mine** or **Keep theirs**. Nothing is lost either way, because the server keeps a revision of every version (§4.4).
- Creates never conflict. Delete vs. edit: the user can **restore**, then re-apply. Membership, roles, and archiving are online-only RPCs.

### 8.5 Offline behaviour

| Works offline | Needs a connection |
|---|---|
| Browse groups, expenses, balances, activity, history | Sign-in |
| Add, edit, delete, undo, or restore expenses; record payments or forgiveness ("Pending") | Create, preview, accept, or revoke invites |
| Add or rename placeholder members | Create a group (the server creates my membership); leave, remove, change roles, archive |
| Personal-ledger updates (§9) | First sync of a newly joined group; account deletion |

### 8.6 Drift schema 50 → 51

**Prerequisite:** proper schema snapshots for v47–v50 (§10.4, P2-b).

New tables (money as `IntColumn` minor units, prefixed `Cloud` to avoid clashing with the legacy tables):

```dart
// Cache of server rows: server is the source of truth. SYNC-SENSITIVE (cleared on sign-out / account switch).
class CloudGroups extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get colorHex => text().nullable()();
  TextColumn get currency => text()();
  BoolColumn get simplifyDebts => boolean().withDefault(const Constant(true))();
  BoolColumn get membersCanInvite => boolean().withDefault(const Constant(true))();
  DateTimeColumn get archivedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get version => integer()();
  TextColumn get myMemberId => text().nullable()();
  TextColumn get myStatus => text()();                       // active | left | removed
  TextColumn get myRole => text()();
  @override Set<Column> get primaryKey => {id};
}

class CloudGroupMembers extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get userId => text().nullable()();              // null = placeholder
  TextColumn get displayName => text()();
  TextColumn get role => text()();
  TextColumn get status => text()();
  IntColumn get version => integer()();
  DateTimeColumn get updatedAt => dateTime()();
  @override Set<Column> get primaryKey => {id};
}

class CloudExpenses extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get title => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get currency => text()();
  TextColumn get categoryKey => text()();                    // food | transport | rent | utilities | entertainment | other
  DateTimeColumn get spentAt => dateTime()();
  TextColumn get splitMethod => text()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get version => integer()();                      // 0 = local create not yet synced
  @override Set<Column> get primaryKey => {id};
}

class CloudExpensePayers extends Table {
  TextColumn get expenseId => text()();
  TextColumn get memberId => text()();
  IntColumn get paidMinor => integer()();
  @override Set<Column> get primaryKey => {expenseId, memberId};
}

class CloudExpenseShares extends Table {
  TextColumn get expenseId => text()();
  TextColumn get memberId => text()();
  IntColumn get owedMinor => integer()();
  RealColumn get shareInput => real().nullable()();
  @override Set<Column> get primaryKey => {expenseId, memberId};
}

class CloudExpenseItems extends Table {
  TextColumn get id => text()();
  TextColumn get expenseId => text()();
  IntColumn get position => integer()();
  TextColumn get name => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get categoryKey => text().nullable()();
  TextColumn get sharesJson => text()();                     // [{memberId, weight, exactMinor, owedMinor}] (owedMinor from the server)
  @override Set<Column> get primaryKey => {id};
}

class CloudSettlements extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get kind => text()();                           // payment | forgiveness
  TextColumn get fromMemberId => text()();
  TextColumn get toMemberId => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get currency => text()();
  DateTimeColumn get settledAt => dateTime()();
  TextColumn get method => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get version => integer()();
  @override Set<Column> get primaryKey => {id};
}

class CloudActivity extends Table {
  IntColumn get id => integer()();
  TextColumn get groupId => text()();
  TextColumn get actorId => text().nullable()();
  TextColumn get kind => text()();
  TextColumn get entityId => text().nullable()();
  TextColumn get summaryJson => text()();
  DateTimeColumn get createdAt => dateTime()();
  @override Set<Column> get primaryKey => {id};
}

class SyncOutbox extends Table {
  TextColumn get id => text()();                             // = mutation_id
  TextColumn get op => text()();
  TextColumn get entityId => text()();
  TextColumn get groupId => text().nullable()();
  TextColumn get payloadJson => text()();                    // exactly the RPC payload (allowlisted fields only)
  IntColumn get baseVersion => integer().nullable()();
  TextColumn get status => text().withDefault(const Constant('pending'))(); // pending|inflight|failed|conflict
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  @override Set<Column> get primaryKey => {id};
}

class SyncState extends Table {                              // single row
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get ownerUserId => text().nullable()();
  DateTimeColumn get pullCursor => dateTime().nullable()();
  IntColumn get lastActivityId => integer().withDefault(const Constant(0))();
  @override Set<Column> get primaryKey => {id};
}

// Device-local: which local category each shared key maps to (§4.2). Not synced.
class SharedCategoryMap extends Table {
  TextColumn get categoryKey => text()();
  TextColumn get localCategoryPk => text().references(Categories, #categoryPk)();
  @override Set<Column> get primaryKey => {categoryKey};
}

// Personal ↔ shared link (§9). The personal Transactions table is NOT changed.
class SharedLedgerLinks extends Table {
  TextColumn get transactionPk => text().references(Transactions, #transactionPk)();
  TextColumn get sourceType => text()();                     // expense | settlement
  TextColumn get sourceId => text()();
  TextColumn get role => text()();                           // share | clearing | settlement | forgiveness_offset
  IntColumn get appliedVersion => integer()();
  BoolColumn get hiddenByUser => boolean().withDefault(const Constant(false))();
  @override Set<Column> get primaryKey => {transactionPk};
}
```
Indexes: `CloudExpenses(groupId, spentAt)`, `CloudExpenseShares(memberId)`, `CloudSettlements(groupId)`, `SyncOutbox(status, nextAttemptAt)`, `SharedLedgerLinks(sourceType, sourceId)`.

```dart
from50To51: (m, schema) async {
  for (final t in [cloudGroups, cloudGroupMembers, cloudExpenses, cloudExpensePayers,
                   cloudExpenseShares, cloudExpenseItems, cloudSettlements, cloudActivity,
                   syncOutbox, syncState, sharedCategoryMap, sharedLedgerLinks]) {
    await m.createTable(t);
  }
  // indexes; seed SharedCategoryMap defaults (§4.2) where those local categories exist.
  // Legacy group tables are left as they are (read-only in the UI, §3.5).
},
```
**As built:** schema 52 added `local_expense_items.kind/base_amount_minor`; **schema 53** adds `shared_ledger_links.original_amount` (a transaction I already had is never deleted by the group logic, §9.6) and `sms_processed` (SMS de-duplication keys, local only). The legacy tables `groups`, `group_members`, `shared_expenses` and `sync_logs` are read-only ("Old groups on this phone", CSV export) and are dropped in a later schema, after the final export offer (§3.5). After any table change: `flutter pub run build_runner build`.

**Backups:** Cashew's Google Drive backup copies the whole SQLite file. On restore, if `SyncState.ownerUserId` doesn't match the signed-in user, clear the `Cloud*` tables and the outbox and do a full pull. Links to sources that no longer exist are dropped.

---

## 9. Personal ↔ shared link (share + clearing, decided)

### 9.1 Model

For each shared expense, let **S** be my share (`owed_minor`) and **P** what I paid (`paid_minor`, often 0). It creates **at most two** linked personal transactions **for me**:

| Linked transaction | Amount | Category | Purpose |
|---|---|---|---|
| **Share** | **−S** | the local category mapped from `category_key` (§4.2) | My real spending; this is what reports and budgets count |
| **Clearing** | **S − P** (only when ≠ 0) | **Settlement** (`gawa-settlement`) | Keeps the wallet matching real cash: negative = I lent to the group, positive = the group paid for me |

Wallet effect: −S + (S − P) = **−P**, the real cash that left my wallet. Spending effect: **−S**, my fair share. The total of my Settlement-category transactions for a group always equals **minus my outstanding balance**, and it reaches zero once I'm settled.

This depends on **P2-a** (§10.4): the Settlement category must be excluded from income and spending totals in the same way category `"0"` is.

### 9.2 Settlements

- **Payment I made:** −X, Settlement category (cash leaves my wallet).
- **Payment I received:** +X, Settlement category.

### 9.3 Creating and updating linked transactions

`SharedLedgerService` runs after every pull and every local save:
1. Compute S and P (or X) from the cache.
2. **No link yet:** create the transactions.
   - Wallet: the "Group expenses wallet" setting (default: the selected wallet), or a wallet in the group's currency if one exists.
   - Date: `spent_at`. Name: `title`. Note: empty (local only).
3. **Server `version` > `appliedVersion`:** update amount, date, and title. **Keep the user's own fields** (wallet, category once changed, note, budget exclusions).
4. **I'm no longer in the expense,** or it was deleted: delete my linked transactions. If it's restored or reverted, recreate them.

Linked transactions show a "Shared · <group>" chip. **Their amount is read-only;** tapping opens the shared expense editor.

### 9.4 Forgiveness in the personal ledger (no cash moves)

When creditor C forgives debtor D an amount X, each side gets two linked transactions, so the wallet doesn't change and the Settlement total returns to zero:

| | Settlement-category transaction | Offset transaction (`role = forgiveness_offset`) | Wallet |
|---|---|---|---|
| **Creditor C** | **+X** (clears the receivable) | **−X** expense, category mapped from `other`, title "Forgave D (group)" | 0 |
| **Debtor D** | **−X** (clears the payable) | **+X** income, category mapped from `other`, title "C forgave debt (group)" | 0 |

### 9.5 Edits, deletes, and undo

| Server change | Effect on my ledger |
|---|---|
| Amount, shares, or payers changed | Share and clearing recalculated; user-owned fields kept |
| Title, date, or category key changed | Updated (category only if the user hasn't recategorised locally) |
| Soft-deleted | Linked transactions deleted; activity: "Alice deleted 'Groceries'" (Undo available) |
| Restored or reverted | Linked transactions recreated or updated |
| Settlement or forgiveness deleted | Its linked transactions deleted |

### 9.6 SMS draft → shared expense (the SMS never leaves the phone)

1. `SmsService` creates a **local** draft (note = `[sms_draft]\n<body>`), the same as today.
2. **Split with group:** the sheet is pre-filled with amount, date, the group's currency (a mismatch with the wallet is shown as an error), `category_key` (reverse-mapped from the local category, or `other`), payer = me, and an **editable title** pre-filled from the transaction **name**. The title is **never** taken from the note or the SMS body (decided).
3. The app builds a **`SharedExpensePayload`** from an allowlist: `id, group_id, title, amount_minor, currency, category_key, spent_at, split_method, payers, shares, items`. A unit test asserts that the keys are exactly that list. The server enforces the same allowlist (§4.6).
4. Guard: the save is refused if the title contains `[sms_draft]`, equals the note, or is longer than 120 characters.
5. **The draft becomes my share transaction** (−P → −S) and a clearing transaction (S − P) is added. The wallet total doesn't change, and the SMS note stays on that local transaction. **With personal-only items** (§9.8) the draft instead becomes the **personal part** (it keeps the SMS note), and the share and clearing transactions are added next to it. The wallet total still equals the SMS amount.

### 9.7 Local deletes and sign-out

- **Deleting a linked transaction** asks: **Delete for everyone** (queues `delete_expense`, which can be undone), or **Hide from my ledger** (`hiddenByUser`, not recreated).
- **Sign-out or a different account:** links are removed; the transactions stay as ordinary personal transactions.
- Other members' transactions are never created on my device.

### 9.8 Itemized bills in the personal ledger

Personal-only items (D24) are stored only in a local Drift table, next to the cache:

```dart
class LocalExpenseItems extends Table {               // never synced, never in a payload
  TextColumn get id => text()();                      // local uuid
  TextColumn get expenseId => text()();               // the shared expense it belongs to
  TextColumn get name => text()();
  IntColumn  get amountMinor => integer()();          // includes its share of tax, tip and discount
  TextColumn get categoryFk => text().nullable()();   // local category
  IntColumn  get position => integer()();
  @override Set<Column> get primaryKey => {id};
}
```

**Tax, tip and discounts on a bill with personal items.** The user enters them for the whole bill. On the phone, each adjustment is first split between a **personal part** and a **shared part** in proportion to the personal and shared item totals, using the same allocator (§4.7; on a tie the shared part gets the extra unit). Only the shared part is sent, as the adjustment line's amount. The server can then work out the tax *rate*, but never the personal amount.

**Example 1: I paid 30,000.** 6,000 of items are just mine; 24,000 is shared equally by me, Alice and Bob. The server expense is **24,000**: paid by me, shares 8,000 / 8,000 / 8,000. My phone keeps:

| Local transaction | Amount | Category | Why |
|---|---|---|---|
| Personal part ("Dinner — just me") | **−6,000** | the items' local category | my spending, never shared |
| Share (linked) | **−8,000** | mapped from `category_key` | my share of the shared part |
| Clearing (linked) | **−16,000** | Settlement | money I fronted for Alice and Bob |
| **Wallet** | **−30,000** | | matches the real payment |

**Spending = 14,000** (6,000 personal + 8,000 share). The clearing line is a −16,000 transaction because the cash left my wallet. The group shows it as **"you get back 16,000"** (Settlement total −16,000 = minus my +16,000 balance, §9.1). When Alice and Bob pay me back (+8,000 each, Settlement category), the clearing total returns to 0 and the wallet ends at −14,000 = my real spending.

**Example 2: the same bill with 10% tax (3,000), paid by me.** The tax is split 600 personal / 2,400 shared. The server gets a `tax` line of 2,400, split by subtotal (800 each). Server expense 26,400; my share 8,800. Locally: personal −6,600, share −8,800, clearing −17,600; wallet −33,000.

**Example 3: Alice paid 30,000.** Nothing is personal-only, so my 6,000 of items **are sent** (Alice paid for them). Server expense **30,000**: paid by Alice; shares me 14,000 (6,000 + 8,000), Alice 8,000, Bob 8,000. My phone:

| Local transaction | Amount | Category |
|---|---|---|
| Share (linked) | **−14,000** | mapped from `category_key` |
| Clearing (linked) | **+14,000** | Settlement (Alice paid for me) |
| **Wallet** | **0** | no cash left my wallet yet |

When I pay Alice 14,000: −14,000 in Settlement, so the wallet is −14,000 and the clearing total is 0.

**Rules:**
- Personal items show only on my phone, on the expense screen under "Only on your phone". Other members see the server expense and its shared items.
- If the payer changes from me to someone else, my personal items **become shared** and are uploaded, but only after the review screen shows the change (§9.9, Edit).
- Deleting the shared expense deletes its `LocalExpenseItems` and the personal-part transaction asks "Keep as a personal expense?" (default: keep).

### 9.9 UI flow: adding and editing a shared expense (screen by screen)

**Principles applied to every screen:**
- The common case is fast: **"paid by me, split equally with everyone" is 1 tap after the amount** (the primary button).
- Smart defaults: paid by me, everyone in the group, split equally. Itemizing, portions, exact amounts, several payers and tax/tip/discount are **hidden until asked for**.
- One main decision per screen or sheet. Secondary choices sit behind a **"More options"** row (`AnimatedExpanded`), never inline.
- **One persistent summary bar** and **one primary button** per screen. The button stays disabled with the reason as its label ("3,000 left to assign") instead of error dialogs.
- Plain words: "Who paid?", "Who's in?", "Just me", "Everyone", "Portions", "Exact amounts". Never "allocation", "weights" or "itemized split".
- Cashew's own components: `openBottomSheet` + `PopupFramework` for sheets, `SelectAmount` (number pad), `SelectChips`, `CheckItems`, `SettingsContainer` rows, `Button`, `TextFont`, `TappableTextEntry`, `AnimatedExpanded`.
- Accessibility:
  - touch targets ≥ 48 dp; amounts in large type;
  - rows wrap (amount under name) instead of truncating at large font sizes;
  - every avatar, chip and amount has a semantics label ("Alice, Bob and you", "You owe Alice 8,000 Rwandan francs");
  - the summary bar is announced politely when it changes.

---

**Screen 1: Add expense** (from a group's ➕, or from a transaction's "Split with group")

```
┌──────────────────────────────────┐
│ ←  Add expense          [Flat ▾] │  group chip (current or last used)
│                                  │
│           RWF 30,000             │  large amount (SelectAmount pad)
│  [ Dinner at Heaven          ]   │  title (prefilled from the name)
│                                  │
│  Who paid?        You         ›  │  SettingsContainer rows
│  Split            Equally · 3 ›  │
│  ▸ More options                  │  date, category, itemize
├──────────────────────────────────┤
│  You get back 20,000             │  summary bar
│  [        Save                 ] │  primary
└──────────────────────────────────┘
```
- **Visible:** group, amount, title, "Who paid?" (You), "Split" (Equally · everyone), summary, **Save**. With the defaults, Save is the only tap needed after the amount.
- **Hidden under "More options":** date (default today, or the SMS date), category, and **"Itemize the bill"** (opens Screen 3).
- Title empty → the button reads "Add a title" (disabled).

**Sheet 2: Split** (tap "Split")

```
┌──────────────────────────────────┐
│  Who's in?                       │
│  (●) Everyone (3)                │
│  ( ) Some people                 │  → member checklist (CheckItems)
│  ▸ More options                  │
│      How to split: Equally ▾     │  Equally · Portions · Exact amounts · Percent
│  [ Itemize the bill instead ]    │  text button
│              [ Done ]            │
└──────────────────────────────────┘
```
- **Visible:** Who's in (Everyone / Some people), **Done**.
- **Hidden:** how to split (Portions, Exact amounts and Percent open inline per-person fields with a "left to assign" counter), "Itemize the bill instead".

**Screen 3: Items** (itemizing)

```
┌──────────────────────────────────┐
│ ←  Items                         │
│  ┌────────────────────────────┐  │
│  │ 6,000 left to assign       │  │  summary bar (sticky)
│  └────────────────────────────┘  │
│  Brochettes      9,000   (A)(B)(Y)│  name · amount · avatars
│  Wine            6,000   (A)(Y)   │
│  Salad           3,000   🔒 Just me│
│  [ + Add item ]                  │
│  Tax, tip & discount    None   › │  collapsed row
├──────────────────────────────────┤
│  [ 6,000 left to assign        ] │  primary, disabled until 0
└──────────────────────────────────┘
```
- **Visible:** "left to assign" bar, item rows (name, amount, up to 3 avatars + "+2"; "Just me" with a lock), **+ Add item**, the collapsed "Tax, tip & discount" row, primary button (reads **Next** when nothing is left).
- **Row actions:** tap = open Sheet 4; swipe = delete with an Undo snackbar. Nothing else on the row.
- **Add item:** an inline name + amount line with the number pad. Who's in defaults to the previous item's people (the first item: everyone).
- If items add up to more than the bill: the bar reads "2,000 over the total" and offers "Update total to 32,000".

**Sheet 4: Item** (tap an item)

```
┌──────────────────────────────────┐
│  Wine                    6,000   │
│  Who's in?                       │
│  [Everyone] [Some people] [Just me]│ SelectChips
│   (A) Alice ✓  (B) Bob  (Y) You ✓ │ (when "Some people")
│  ▸ More options                  │
│      Split this item: Equally ▾  │  Equally · Portions · Exact amounts
│              [ Done ]            │
└──────────────────────────────────┘
```
- **Visible:** name, amount, Who's in (Everyone / Some people / Just me), **Done**.
- **Hidden:** split method for this item. Portions and exact amounts show per-person fields with their own "left" counter.
- **"Just me" when I paid:** helper text "Stays on your phone. The group won't see this item."
- **"Just me" when someone else paid:** "Alice paid, so this goes on your tab with Alice." (It's shared, D24.)

**Sheet 5: Tax, tip & discount**

```
┌──────────────────────────────────┐
│  Add:  [Tax] [Tip] [Service] [Discount] │
│  Tax          [ 10 % | 3,000 ]   │  % of items or an amount
│  Split by what each person had ✓ │  default (proportional)
│  ▸ More options                  │  same amount for each person · choose who
│  Alice +900 · Bob +900 · You +1,200 │ live preview
│              [ Done ]            │
└──────────────────────────────────┘
```
- **Visible:** line type chips, amount or %, the default "Split by what each person had", live per-person preview, **Done**.
- **Hidden:** "Same amount for each person" (exact per person), "Choose who".

**Sheet 6: Who paid?**

```
┌──────────────────────────────────┐
│  Who paid?                       │
│  (●) You                         │
│  ( ) Alice                       │
│  ( ) Bob                         │
│  ▸ More options → Several people │  amounts per payer + "left" counter
│              [ Done ]            │
└──────────────────────────────────┘
```
- **Visible:** one choice per member (you first), **Done**.
- **Hidden:** "Several people paid".
- Switching from you to someone else while there are "Just me" items: an inline note "Your 1 item just for you (3,000) will be added to the split." The review screen shows it moving.

**Screen 7: Review** (only after itemizing, several payers or tax/tip; the fast path saves from Screen 1)

```
┌──────────────────────────────────┐
│ ←  Review                        │
│  You paid 30,000                 │
│  Alice owes you          8,000   │
│  Bob owes you            8,000   │
│  Your share              8,000   │
│  ┌ What the group sees ───────┐  │
│  │ Dinner at Heaven   24,000  │  │
│  │ Brochettes 9,000 · Wine…   │  │  shared items + their tax
│  └────────────────────────────┘  │
│  ┌ 🔒 Only on your phone ─────┐  │
│  │ Salad               6,000  │  │  greyed, lock icon
│  │ Not shared with the group  │  │
│  └────────────────────────────┘  │
├──────────────────────────────────┤
│  [            Save             ] │
└──────────────────────────────────┘
```
- **Visible:** per-person results in plain sentences, the exact preview of the group's view (built from the same `SharedExpensePayload` that will be sent), the personal items card, **Save**.
- **Hidden:** nothing. This screen exists to be explicit. "Edit items" is the back arrow.

**Starting from an SMS draft:** the draft's "Split with group" action opens Screen 1 with the amount, date, group (last used) and a title taken from the transaction **name** (never the SMS text, §9.6). The flow is the same. On save, the draft becomes the personal part (if any) and the share and clearing transactions are added (§9.8).

**Editing after saving:**
- Tapping the expense (in the group, or the "Shared · Flat" chip on a linked transaction) opens Screen 1 in edit mode. My personal items come back from `LocalExpenseItems`; other members' phones show only the shared items.
- Saving an edit uses the same review rules. If an edit turns a personal item into a shared one (who's in, or who paid), the review screen shows it moving into "What the group sees" before anything is sent.
- If someone else changed the expense meanwhile, the conflict flow applies (§8.4). My personal items are never part of a conflict, because the server doesn't have them.
- Undo and history work on the server expense as before (§4.4). Personal items have their own local undo (snackbar).


---

## 10. Code plan

### 10.1 Removed (P4)

| Item | Notes |
|---|---|
| `budget/lib/services/firestore_sync_service.dart` | whole file |
| `budget/lib/firebase_options.dart`, `budget/android/app/google-services.json`, `firestore.rules` | |
| `budget/android/build.gradle` (`classpath 'com.google.gms:google-services:4.4.1'`), `budget/android/app/build.gradle` (`apply plugin: 'com.google.gms.google-services'`) | |
| `pubspec.yaml`: `firebase_core`, `cloud_firestore`, `firebase_auth` | |
| `budget/lib/main.dart`: Firebase init + `FirestoreSyncService` calls | |
| `budget/lib/services/group_member_crypto.dart` + `crypto` dependency | `device_info_plus` stays (`functions.dart` uses it) |
| `tables.dart`: `upsertTransactionFromGroupSync`, `migrateGroupRowIdsToMatchGroupKeys`, Firestore import; legacy tables (schema 52) | |
| `budget/lib/services/group_balance_logic.dart` + re-export | replaced by §6 and the pure services below |
| translation keys `gawa-firestore-sync-status`, `gawa-join-invalid-uuid`, … | |

### 10.2 New

| File | Responsibility |
|---|---|
| `supabase/migrations/*.sql`, `supabase/tests/*.sql`, `supabase/config.toml` | schema, RLS, RPCs, pgTAP tests |
| `.github/workflows/supabase-keepalive.yml` | development-only keepalive (§10.5) |
| `budget/lib/services/supabase/supabase_config.dart` | reads `SUPABASE_URL` / `SUPABASE_ANON_KEY` via `String.fromEnvironment` (from `--dart-define-from-file`, §11.1). If they're missing (e.g. CI debug builds), groups show "Not configured" instead of crashing. |
| `budget/lib/services/supabase/auth_service.dart` | Google + email-code sign-in, session, account-switch wipe, account deletion |
| `budget/lib/services/supabase/cloud_sync_service.dart` | pull, Realtime ping, applies results to the cache |
| `budget/lib/services/supabase/outbox_service.dart` | queue, merging edits, push, backoff, conflict/failed |
| `budget/lib/services/shared_ledger_service.dart` | §9 |
| `budget/lib/services/split_calculator.dart`, `debt_simplifier.dart`, `money.dart`, `shared_category.dart` | pure logic, with unit tests. `split_calculator.dart` implements §4.7 exactly (BigInt, largest remainder, ties by member id) |
| `supabase/tests/fixtures/split_vectors.json`, `tool/gen_split_vector_tests.dart` | shared rounding vectors (§4.7); the generator writes `supabase/tests/split_vectors_test.sql`, and CI fails if it's stale |
| `budget/lib/pages/cloud_groups/expense/` (`addSharedExpensePage.dart`, `splitSheet.dart`, `itemsPage.dart`, `itemSheet.dart`, `adjustmentsSheet.dart`, `whoPaidSheet.dart`, `reviewPage.dart`) | the flow in §9.9 |
| `LocalExpenseItems` (Drift, v51; v52 adds `kind` and `baseAmountMinor` so my items and my part of each tax/tip come back exactly as entered) | personal-only items, never synced (§9.8) |
| `budget/lib/pages/cloud_groups/` | the new group screens (§9.9); they replace the old device-only group screens, which stay reachable from the groups list until Phase 4 |
| `budget/lib/services/legacy_groups_export.dart` | §3.5 CSV export |
| `budget/lib/pages/account/signInPage.dart`, `accountPage.dart` | sign-in (with the Terms / Privacy Policy line, §3.4), profile, sign-out, **delete account** |
| `budget/lib/pages/groups/settleUpSheet.dart` (payment + forgive), `groupActivityPage.dart`, `expenseHistoryPage.dart`, `conflictReviewSheet.dart`, `sharedCategoryMappingPage.dart` | |

### 10.3 Changed

| File | Change |
|---|---|
| `groupsListPage.dart` | `CloudGroups`; sign-in prompt; "Old groups (this device only)" section |
| `groupEditPage.dart` | `create_group` (currency chosen once); no device hash |
| `groupDetailPage.dart` | members (placeholders, roles), invite code sheet, leave/remove (with the balance block and settle/forgive options), archive; **remove** "Add this device" and device-hash logic |
| `joinGroupPage.dart` | code → `preview_invite` → `accept_invite` |
| `split_expense_sheet.dart` | all split methods, several payers, minor units, category key, `SharedExpensePayload` |
| `groupBalancePage.dart` | pair or simplified view; settle-up and forgive via `settlements` |
| `addTransactionPage.dart` (~L676–720) | outbox + `SharedLedgerService` instead of Firestore |
| `homePage/homePageGawaGroupBalances.dart` | from the cache |
| `widgets/transactionEntry/transactionEntry.dart` | "Shared · group" chip |
| `tables.dart` | v51 tables; Settlement excluded from totals (P2-a) |
| `budget/android/app/build.gradle` | new `applicationId` `io.github.codez47.gawa` (§12.1), in P0 |

### 10.4 Phases (each one leaves the app building and working)

| Phase | Contents |
|---|---|
| **P0: Distribution setup** (now, before any release APK goes to testers) | **Code part (in the repo):** `applicationId` and iOS bundle ID changed to `io.github.codez47.gawa` (§12.1); hard-coded package names updated; the `google-services` Gradle plugin and `google-services.json` removed, with Firebase initialization failing gracefully. **Your part:** create the release keystore and back it up (§12.3), and build the first release APK locally. Testers uninstall the old build once and install the new one; Gawa can now be installed next to Cashew. |
| **P1: Server** (built locally on `supabase-migration`, not yet pushed to the dev project: review the migrations first, then `supabase db push`) | `supabase/` migrations (§4–7) + pgTAP tests passing locally (`supabase start`, `supabase test db`), **including the server-side privacy tests (§2.4) and the exact-grants test (§5.2)**, plus a CI job that runs them. Every migration revokes, grants and enables RLS explicitly (§5.2). Frankfurt **dev** project. Keepalive workflow (§10.5). No app changes. |
| **Flutter upgrade** (own branch, after P1, before P2) — **done on `flutter-upgrade`:** Flutter 3.50.1 (Dart 3.14.0) locally and in CI; Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20 (Flutter 3.50.1's minimums are Gradle 9.3.1, AGP 9.1.1, KGP 2.4.10); `home_widget` 0.10.0 (fixed Glance 1.2.0 / WorkManager 2.11.2, so the Glance pin and WorkManager JVM override are gone); `pubspec.lock` regenerated within the existing constraints; 16 KB alignment re-measured (§10.6). Still open: plugins that apply the Kotlin Gradle plugin (Flutter warns that a future version will require Built-in Kotlin) and the plugins kept at old major versions by the `compileSdk` floor in `android/build.gradle`. | Upgrade to the **latest stable Flutter ≥ 3.41.0**. Flutter < 3.41.0 is affected by **CVE-2026-27704**, a zip-slip in pub package extraction: a malicious package archive can write files outside the pub cache. Update the CI pin (`FLUTTER_VERSION` in `.github/workflows/android-build.yml`) to the same version, regenerate `pubspec.lock` with it, and fix any analyzer errors or build breakages. Merge before P2 starts, so P2 adds `supabase_flutter` on the new SDK. Local SDK, CI pin and lockfile must always match. **16 KB page size (§10.6, L10):** keep AGP ≥ 8.5.1 (already 8.11.1); `sqlite3_flutter_libs` ≥ 0.5.25 (0.5.42 resolves today and can go in earlier, see §10.6); re-check DataStore (1.1.7 via `shared_preferences_android` and Glance, already 16 KB); confirm `libVkLayer_khronos_validation.so` is still debug-only; add the `native-alignment` CI job. |
| **P2: Foundation** | **Prerequisites first:** **(a)** add `isExcludedFromTotals(categoryPk)` = `{"0", SettlementCategory.categoryPk}`. Audit the 33 `"0"` checks (`tables.dart` ×6, `addCategoryPage.dart` ×10, `addTransactionPage.dart` ×6, `homePageLineGraph.dart` ×2, `upcomingTransactionsFunctions.dart` ×3, `selectedTransactionsAppBar.dart` ×3, `editCategoriesPage.dart`, `transactionEntries.dart`, `transactionEntryAmount.dart`). Switch **only the ones that compute spending or income totals** (budgets, home graphs, wallet summaries, category totals). Settlement stays a normal, visible, editable category; it doesn't get "0"'s balance-correction UI. Add tests for the totals. **(b)** Generate proper Drift schema snapshots for **v47–v50** (`dart run drift_dev schema dump` per version, then `schema steps`) and fix `schema_versions.dart`, which reuses `Schema46` for steps 47–50. Add migration tests. **Then:** `supabase_flutter`; config via `--dart-define-from-file`; auth (sign-in screen with the Terms / Privacy Policy line) + account pages; Drift **v51**; sync/outbox/pure services with unit tests, **including the "personal data never sent" Dart test (§2.4)**; hidden debug screen showing the cache. **`sync_pull` / `sync_pull_group` paging** for every entity, built with the sync client (§8.2, L11). **End-to-end account-deletion test** with a real sign-in against gawa-dev (§11.3): delete through the Edge Function; check the auth user and profile are gone, groups are handed over or archived, memberships read "Deleted user", the user's invites are revoked; that a retry after success still answers `deleted`; that a request with no token, the anon key, or another user's id in the body or query can't delete anyone else. Old group screens are untouched. |
| **P3: New groups** | Rebuild the group screens on the cache; invites; settle-up, forgive, undo, history; `SharedLedgerService`; SMS → split flow; category mapping. Behind the setting `useCloudGroups`, which becomes the default when P3 is done. Friends start using it. |
| **P4: Remove Firebase & legacy** | Everything in §10.1; legacy groups read-only with CSV export (done); account deletion finished. Dropping the legacy tables is a later schema. |
| **SMS (after P3)** | Live receiver + a native queue for messages received while the app is closed; "Track messages from" start date; Import past messages (READ_SMS asked for only there or for the catch-up switch; preview count, then drafts); catch-up scan on start; one key per message (transaction id, else sender + sent time + amount + payee) recorded with its draft, so nothing is drafted twice. The SMS text stays in the draft's note on the phone. |
| **P5: Launch readiness** — **skipped** (friends-only scope) | Clear every item in §13; Play Console setup (§12.6). |

### 10.5 Development keepalive (development only; delete it on the paid plan)

Free-tier projects pause after about a week without activity. While developing, a scheduled workflow calls a trivial RPC every 3 days. It will be added in **P1**, once the dev project and its secrets exist; it isn't added now because there's nothing to ping yet.

```sql
create or replace function public.keepalive() returns text
language sql stable security invoker set search_path = '' as $$ select 'ok'::text $$;
revoke all on function public.keepalive() from public;
grant execute on function public.keepalive() to anon;
```

```yaml
# .github/workflows/supabase-keepalive.yml  (DEVELOPMENT ONLY: remove once on a paid plan)
name: Supabase dev keepalive
on:
  schedule:
    - cron: "17 6 */3 * *"     # every 3rd day 06:17 UTC; at month end the gap is at most 4 days
  workflow_dispatch:
permissions: {}
jobs:
  ping:
    runs-on: ubuntu-latest
    timeout-minutes: 5
    steps:
      - name: Ping dev project
        env:
          SUPABASE_URL: ${{ secrets.SUPABASE_DEV_URL }}
          SUPABASE_ANON_KEY: ${{ secrets.SUPABASE_DEV_ANON_KEY }}
        run: |
          curl -sSf -X POST "$SUPABASE_URL/rest/v1/rpc/keepalive" \
            -H "apikey: $SUPABASE_ANON_KEY" \
            -H "Content-Type: application/json" \
            -d '{}' -o /dev/null
```
Notes:
- Only the `apikey` header is sent: it works with both the legacy anon JWT and the newer publishable key (`sb_publishable_…`), which isn't a JWT and mustn't be sent as a Bearer token.
- The anon key comes from **GitHub Actions secrets** (`SUPABASE_DEV_URL`, `SUPABASE_DEV_ANON_KEY`), not the repo. It is public by design, but keeping it out of the repo keeps the rules simple.
- **Scheduled workflows only run from the default branch (`main`)**, so this does nothing until merged there.
- GitHub **disables scheduled workflows in public repos after 60 days without repository activity**. Re-enable it in the Actions tab if that happens.
- `keepalive()` reads no data. It's the only function `anon` can call.

---

### 10.6 16 KB page size (native libraries)

**Re-measured after the Flutter upgrade** (Flutter 3.50.1, AGP 9.3.1, Gradle 9.5.0, branch `flutter-upgrade`), on the unsigned release APK built exactly as the `native-alignment` CI job builds it, with that job's script: `zipalign -c -P 16` passes and every `arm64-v8a` / `x86_64` library is 16 KB-aligned or more.

| Library (`arm64-v8a`, `x86_64`) | From | ELF alignment |
|---|---|---|
| `libapp.so`, `libflutter.so` | the app's AOT code, Flutter engine | 64 KB |
| `libdartjni.so` | **new:** `package:jni` 1.2.1, used by `path_provider_android` 2.3.1 | 16 KB |
| `libdatastore_shared_counter.so` | `androidx.datastore` 1.2.1 | 16 KB |
| `libsqlite3.so` | `sqlite3_flutter_libs` 0.5.42 (`sqlite3-native-library` 3.52.0) | 16 KB |

`libVkLayer_khronos_validation.so` is still debug-only. The measurement below is the original one, from before the fix.

**Measured on the debug APK before the fix** (Flutter 3.38.0, AGP 8.11.1, commit `93fed3f4`), with `llvm-readelf -lW` (ELF `LOAD` `p_align`) and `zipalign -c -P 16 -v 4`:

| Library (`arm64-v8a`, `x86_64`) | From | ELF alignment | In the release APK? | Status |
|---|---|---|---|---|
| `libflutter.so` | Flutter engine | 64 KB (release engine too) | yes | ✅ |
| `libVkLayer_khronos_validation.so` | Flutter **debug** engine only (the `*_release` engine jars contain only `libflutter.so`) | 64 KB | **no** | ✅ debug-only |
| `libdatastore_shared_counter.so` | `androidx.datastore` **1.1.7**: requested by `shared_preferences_android` and (as 1.0.0, raised to 1.1.7) by Glance via `home_widget` | 16 KB | yes | ✅ |
| `libsqlite3.so` | `sqlite3_flutter_libs` **0.5.15** | **4 KB** | yes | ❌ |

- `zipalign -c -P 16` **passed for every library, including the 4 KB `libsqlite3.so`**. It only checks where an uncompressed `.so` starts inside the ZIP, not the ELF segments. The CI check must test both.
- The phone's warning also listed `libflutter.so` and `libdatastore_shared_counter.so`, which are 16 KB-aligned in the current build. That APK was most likely an older build (older DataStore or engine). Re-check with a fresh build.
- **AGP ≥ 8.5.1:** already met (8.11.1). AGP stores uncompressed `.so` files 16 KB-aligned in the APK.
- **Fix for `libsqlite3.so`:** `sqlite3_flutter_libs` 0.5.42 (within the existing `^0.5.0` constraint) uses `eu.simonbinder:sqlite3-native-library:3.52.0`, whose `arm64-v8a` and `x86_64` libraries are 16 KB-aligned. It needs no newer toolchain (AAR metadata: no minimum compileSdk or AGP; the plugin compiles against SDK 35). Raise the constraint to `^0.5.25` so it can't fall back.

**CI job** (add to `android-build.yml`). CI builds an **unsigned** release APK; it never sees the release key:

```groovy
// budget/android/app/build.gradle: only CI sets GAWA_UNSIGNED_RELEASE, so a local release
// build without key.properties still fails (§12.5).
buildTypes {
    release {
        signingConfig System.getenv("GAWA_UNSIGNED_RELEASE") == "true" ? null : signingConfigs.release
    }
}
```

```yaml
  native-alignment:
    name: 16 KB page size (unsigned release APK)
    runs-on: ubuntu-latest
    timeout-minutes: 45
    defaults:
      run:
        working-directory: budget
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with: { distribution: temurin, java-version: "17", cache: gradle }
      - uses: subosito/flutter-action@v2
        with: { channel: stable, flutter-version: "${{ env.FLUTTER_VERSION }}", cache: true }
      - run: flutter pub get
      - run: flutter build apk --release --config-only
      - name: Build unsigned release APK
        working-directory: budget/android
        env: { GAWA_UNSIGNED_RELEASE: "true" }
        run: ./gradlew --no-daemon :app:assembleRelease
      - name: Check 16 KB alignment (ZIP offsets and ELF segments)
        run: |
          set -euo pipefail
          apk=build/app/outputs/apk/release/app-release-unsigned.apk
          bt=$(ls -d "$ANDROID_HOME"/build-tools/* | sort -V | tail -1)
          "$bt/zipalign" -c -P 16 -v 4 "$apk"
          readelf=$(ls "$ANDROID_HOME"/ndk/*/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-readelf | sort -V | tail -1)
          tmp=$(mktemp -d)
          unzip -q "$apk" 'lib/arm64-v8a/*' 'lib/x86_64/*' -d "$tmp"
          fail=0
          for so in "$tmp"/lib/*/*.so; do
            for a in $("$readelf" -lW "$so" | awk '$1=="LOAD"{print $NF}'); do
              if (( a < 0x4000 )); then
                echo "::error::${so#$tmp/}: LOAD segment aligned to $a (< 16 KB)"; fail=1
              fi
            done
          done
          exit $fail
```
The readelf loop does what Android's `check_elf_alignment.sh` does, without downloading a script. Debug APKs aren't checked: they contain debug-only libraries and never ship.

**Can anything be fixed before the Flutter upgrade?** Yes, two things, both independent of the SDK version:
1. Bump `sqlite3_flutter_libs` to 0.5.42 (one lockfile change; SQLite itself goes to 3.52.0, which reads existing databases). Smoke-test the app on a phone and run the Drift migration tests.
2. Add the `native-alignment` job and the `GAWA_UNSIGNED_RELEASE` switch.
Everything else on the list is already compliant, and needs re-checking after the upgrade, not fixing.

## 11. Security checklist

### 11.1 Keys and configuration
- [ ] The app contains **only** `SUPABASE_URL` and the **anon** key. RLS is the protection.
- [ ] **`service_role` is never** in the app, `.env`, the repo, CI logs, or screenshots. If server code ever needs it, it goes in Edge Function secrets.
- [ ] Config: `flutter run --dart-define-from-file=.env` and `flutter build apk --release --dart-define-from-file=.env.prod`, run from `budget/`. Both files are gitignored; `.env.example` documents them. Values are compiled into the APK, which is fine for the URL and anon key and never acceptable for anything secret. Check that the installed Flutter accepts a `.env` file for this flag; otherwise use a gitignored JSON file.
- [x] ~~Separate **dev** and **prod** projects~~: friends-only scope, **gawa-dev is the only project**; release APKs use it.

### 11.2 Database
- [ ] RLS enabled on every table in the migration that creates it; Supabase Security Advisor shows no warnings except the expected "authenticated can execute SECURITY DEFINER" ones for our reviewed RPCs and helpers (§5.2); the drift check (`supabase/checks/api_privileges.sql`) returns only `ok` rows against the project.
- [ ] Project settings: automatic API grants **OFF**, automatic RLS **ON**; migrations still revoke, grant and enable RLS explicitly (§5.2).
- [ ] `anon` has no table access and can execute only `keepalive()`; `service_role` holds no grants; exact privileges per object tested (`privileges_test.sql`, §5.2).
- [ ] Views use `security_invoker = true`. Every definer function has `search_path = ''` and an explicit `auth.uid()` check.
- [ ] No direct INSERT/UPDATE/DELETE on expenses, expense children, settlements, revisions or activity; every write goes through a definer RPC that checks `auth.uid()` and group membership itself (D21, tested in `direct_writes_test.sql`).
- [ ] No `note`, SMS, or raw-text columns, and no tables or columns outside the reviewed allowlist (tested, §2.4).

### 11.3 Auth and account deletion
- [ ] Captcha on email codes; OTP expiry ≤ 10 min; Auth rate limits reviewed.
- [ ] **Custom SMTP** on a domain we own. **🚫 LAUNCH BLOCKER**
- [ ] Google OAuth clients in Gawa's Google Cloud project with the **release** SHA-1 and each **debug** SHA-1; `TODO_GAWA_GOOGLE_*` filled in. **🚫 LAUNCH BLOCKER**
- [ ] Sign-in screen shows "By continuing you agree to the Terms and Privacy Policy" with working links to Gawa's own pages (§3.4). **🚫 LAUNCH BLOCKER** (the line ships in P2; final pages before launch)
- [ ] **Account deletion** in the app (Settings → Account → Delete account) **and** on a web page reachable without the app (a Play requirement for apps that create accounts). Deleting calls the **Edge Function `delete-account`** (`supabase/functions/delete-account/index.ts`, `POST /functions/v1/delete-account` with the user's access token), which:
  1. verifies the JWT twice: the platform gateway checks its signature before the function runs (`verify_jwt = true`, set explicitly in `supabase/config.jsonc`; never deploy with `--no-verify-jwt`), and `auth.getUser(token)` asks Supabase Auth for the user. The user id comes **only** from that answer; the function never reads the request body or query string, so a user can only delete themselves;
  2. calls `public.delete_my_account()` **as the user** (their JWT): ownership handover, archiving groups nobody with an account is left in, memberships turned into "Deleted user" with `user_id = null` (balances keep working), `member.account_deleted` logged with no personal data;
  3. deletes the `auth.users` row with the **Auth admin API** (`auth.admin.deleteUser`). `profiles` cascades; `created_by`/`*_by` columns become null. The service role key is read only from the Edge Function environment (`SUPABASE_SERVICE_ROLE_KEY`, a built-in Edge secret): never in the app, the repo or CI, and `service_role` still has **no** database grants (§5.2).

  Hosted projects may not let `postgres` delete from `auth.users`, which is why step 3 isn't SQL. **No failure leaves a state a retry can't finish; the app calls again until it gets 200:**
  - step 2 fails: its transaction rolls back, nothing has changed;
  - step 3 fails after step 2 committed: the account still exists with its groups already cleaned up, and the user can still sign in. A retry re-runs step 2 (idempotent: it finds nothing, or cleans up a group rejoined in between), then step 3;
  - step 3 succeeds but the response is lost: on retry, Auth answers `user_not_found` for the (gateway-verified) token, so the function answers 200 `deleted` again.
  The auth user is never deleted before the group cleanup has committed. Deploy with `supabase functions deploy delete-account` (it needs no extra secrets: `SUPABASE_URL`, `SUPABASE_ANON_KEY` and `SUPABASE_SERVICE_ROLE_KEY` are built in). End-to-end check (P2): `bash supabase/checks/delete_account_negative.sh` sends only requests that must be refused (no token, the anon key, a forged JWT, another user's id in the body or query) and prints status codes; then delete a test account in the app and run the read-only `supabase/checks/deleted_account.sql` with its user id.

  **🚫 LAUNCH BLOCKER** (the in-app part ships in P4)

### 11.4 RLS tests (pgTAP, `supabase test db`, run in CI)

```sql
-- supabase/tests/rls_groups_test.sql
begin;
create extension if not exists pgtap with schema extensions;
select plan(7);

insert into auth.users (id, email, aud, role) values
  ('11111111-1111-1111-1111-111111111111', 'alice@test.local', 'authenticated', 'authenticated'),
  ('22222222-2222-2222-2222-222222222222', 'bob@test.local',   'authenticated', 'authenticated');

set local role authenticated;

-- Alice: group, expense
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select lives_ok($$ select public.create_group('aaaaaaaa-0000-0000-0000-000000000001', 'Flat', '#B3522E', 'RWF', 'Alice') $$,
  'Alice creates a group');
select is((public.save_expense(
  jsonb_build_object(
    'id','eeeeeeee-0000-0000-0000-000000000001','group_id','aaaaaaaa-0000-0000-0000-000000000001',
    'title','Rent','amount_minor',300000,'currency','RWF','category_key','rent','spent_at', now(),'split_method','exact',
    'payers', jsonb_build_array(jsonb_build_object('member_id',(select id from public.group_members where user_id = auth.uid()),'paid_minor',300000)),
    'shares', jsonb_build_array(jsonb_build_object('member_id',(select id from public.group_members where user_id = auth.uid()),'owed_minor',300000))),
  null, gen_random_uuid()))->>'status', 'ok', 'Alice adds an expense');

-- Bob: not a member
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select is_empty($$ select * from public.groups   where id = 'aaaaaaaa-0000-0000-0000-000000000001' $$,
  'non-member cannot read the group');
select is_empty($$ select * from public.expenses where group_id = 'aaaaaaaa-0000-0000-0000-000000000001' $$,
  'non-member cannot read its expenses');
select is_empty($$ select * from public.group_member_balances where group_id = 'aaaaaaaa-0000-0000-0000-000000000001' $$,
  'balances view does not leak to non-members');
select throws_ok($$ insert into public.expenses (id, group_id, title, amount_minor, currency, spent_at, split_method, created_by)
                    values (gen_random_uuid(), 'aaaaaaaa-0000-0000-0000-000000000001', 'x', 1, 'RWF', now(), 'equal', auth.uid()) $$,
  '42501', null, 'non-member cannot insert an expense');

reset role;
select is_empty($$ select table_name, column_name from information_schema.columns
                   where table_schema = 'public' and column_name ~* '(note|sms|body|raw|message)' $$,
  'no note / SMS columns exist on the server');

select * from finish();
rollback;
```
The full privacy schema tests (table and column allowlists) are in §2.4; the exact-grants test is in §5.2.

```sql
-- supabase/tests/direct_writes_test.sql: a group MEMBER can't write the RPC-only tables directly,
-- and the definer RPCs do their own membership and amount checks (D21).
begin;
create extension if not exists pgtap with schema extensions;
select plan(25);

insert into auth.users (id, email, aud, role) values
  ('11111111-1111-1111-1111-111111111111', 'alice@test.local', 'authenticated', 'authenticated'),
  ('22222222-2222-2222-2222-222222222222', 'bob@test.local',   'authenticated', 'authenticated');

set local role authenticated;

-- Bob: his own group, so he has a member id outside Alice's group
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select public.create_group('bbbbbbbb-0000-0000-0000-000000000001', 'Bob''s', '#482319', 'RWF', 'Bob');
create temp table ids on commit drop as
  select (select id from public.group_members where user_id = auth.uid()) as bob_member;

-- Alice: group, a placeholder, and one expense through the RPC (she paid 3,000; split 1,500 / 1,500)
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select public.create_group('aaaaaaaa-0000-0000-0000-000000000001', 'Flat', '#B3522E', 'RWF', 'Alice');
insert into public.group_members (id, group_id, display_name)
  values ('cccccccc-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'Grandma');
select is((public.save_expense(jsonb_build_object(
    'id','eeeeeeee-0000-0000-0000-000000000001','group_id','aaaaaaaa-0000-0000-0000-000000000001',
    'title','Food','amount_minor',3000,'currency','RWF','category_key','food','spent_at',now(),'split_method','equal',
    'payers', jsonb_build_array(jsonb_build_object('member_id',(select id from public.group_members where user_id = auth.uid()),'paid_minor',3000)),
    'shares', jsonb_build_array(
      jsonb_build_object('member_id',(select id from public.group_members where user_id = auth.uid()),'owed_minor',1500),
      jsonb_build_object('member_id','cccccccc-0000-0000-0000-000000000001','owed_minor',1500))),
  null, gen_random_uuid()))->>'status', 'ok', 'a member saves an expense through the RPC');

-- 1. Direct writes by the member are refused (no privilege: 42501), for every RPC-only table
select throws_ok($$ insert into public.expenses (id, group_id, title, amount_minor, currency, spent_at, split_method, created_by)
  values (gen_random_uuid(), 'aaaaaaaa-0000-0000-0000-000000000001', 'x', 1, 'RWF', now(), 'equal', auth.uid()) $$,
  '42501', null, 'member: direct INSERT on expenses fails');
select throws_ok($$ update public.expenses set title = 'y' where id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct UPDATE on expenses fails');
select throws_ok($$ delete from public.expenses where id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct DELETE on expenses fails');

select throws_ok($$ insert into public.expense_payers (expense_id, group_id, member_id, paid_minor)
  values ('eeeeeeee-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000001', 1) $$,
  '42501', null, 'member: direct INSERT on expense_payers fails');
select throws_ok($$ update public.expense_payers set paid_minor = 1 where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct UPDATE on expense_payers fails');
select throws_ok($$ delete from public.expense_payers where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct DELETE on expense_payers fails');

select throws_ok($$ insert into public.expense_shares (expense_id, group_id, member_id, owed_minor)
  values ('eeeeeeee-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000001', 1) $$,
  '42501', null, 'member: direct INSERT on expense_shares fails');
select throws_ok($$ update public.expense_shares set owed_minor = 1 where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct UPDATE on expense_shares fails');
select throws_ok($$ delete from public.expense_shares where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct DELETE on expense_shares fails');

select throws_ok($$ insert into public.expense_items (id, expense_id, group_id, position, name, amount_minor)
  values (gen_random_uuid(), 'eeeeeeee-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 0, 'x', 1) $$,
  '42501', null, 'member: direct INSERT on expense_items fails');
select throws_ok($$ update public.expense_items set name = 'y' where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct UPDATE on expense_items fails');
select throws_ok($$ delete from public.expense_items where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct DELETE on expense_items fails');

select throws_ok($$ insert into public.expense_item_shares (item_id, expense_id, group_id, member_id, weight)
  values (gen_random_uuid(), 'eeeeeeee-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000001', 1) $$,
  '42501', null, 'member: direct INSERT on expense_item_shares fails');
select throws_ok($$ update public.expense_item_shares set weight = 2 where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct UPDATE on expense_item_shares fails');
select throws_ok($$ delete from public.expense_item_shares where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' $$,
  '42501', null, 'member: direct DELETE on expense_item_shares fails');

select throws_ok($$ insert into public.settlements (id, group_id, kind, from_member_id, to_member_id, amount_minor, currency, settled_at, created_by)
  values (gen_random_uuid(), 'aaaaaaaa-0000-0000-0000-000000000001', 'forgiveness', 'cccccccc-0000-0000-0000-000000000001',
          (select id from public.group_members where user_id = auth.uid() and group_id = 'aaaaaaaa-0000-0000-0000-000000000001'),
          999999, 'RWF', now(), auth.uid()) $$,
  '42501', null, 'member: direct INSERT on settlements fails (would skip the amount check)');
select throws_ok($$ update public.settlements set amount_minor = 1 $$,
  '42501', null, 'member: direct UPDATE on settlements fails');
select throws_ok($$ delete from public.settlements $$,
  '42501', null, 'member: direct DELETE on settlements fails');

select throws_ok($$ insert into public.expense_revisions (expense_id, group_id, version, snapshot)
  values ('eeeeeeee-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 1, '{"note":"x"}') $$,
  '42501', null, 'member: direct INSERT on expense_revisions fails (no client-built snapshot JSON)');
select throws_ok($$ insert into public.activity (group_id, kind) values ('aaaaaaaa-0000-0000-0000-000000000001', 'expense.created') $$,
  '42501', null, 'member: direct INSERT on activity fails');

-- 2. The definer RPCs check membership, foreign member ids and amounts themselves
select throws_ok($$ select public.save_expense(jsonb_build_object(
    'id','eeeeeeee-0000-0000-0000-000000000002','group_id','aaaaaaaa-0000-0000-0000-000000000001',
    'title','x','amount_minor',100,'currency','RWF','category_key','food','spent_at',now(),'split_method','exact',
    'payers', jsonb_build_array(jsonb_build_object('member_id',(select bob_member from ids),'paid_minor',100)),
    'shares', jsonb_build_array(jsonb_build_object('member_id',(select bob_member from ids),'owed_minor',100))),
  null, gen_random_uuid()) $$,
  '23503', null, 'save_expense rejects a member id from another group');
select throws_ok($$ select public.save_settlement(jsonb_build_object(
    'id','dddddddd-0000-0000-0000-000000000001','group_id','aaaaaaaa-0000-0000-0000-000000000001','kind','forgiveness',
    'from_member_id','cccccccc-0000-0000-0000-000000000001',
    'to_member_id',(select id from public.group_members where user_id = auth.uid() and group_id = 'aaaaaaaa-0000-0000-0000-000000000001'),
    'amount_minor',2000,'currency','RWF','settled_at',now()), null, gen_random_uuid()) $$,
  '23514', null, 'save_settlement rejects forgiving more than the debt (owed 1,500)');

-- Bob is not a member of Alice's group
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select throws_ok($$ select public.save_expense(jsonb_build_object(
    'id','eeeeeeee-0000-0000-0000-000000000001','group_id','aaaaaaaa-0000-0000-0000-000000000001',
    'title','hijack','amount_minor',3000,'currency','RWF','category_key','food','spent_at',now(),'split_method','equal',
    'payers','[]'::jsonb,'shares','[]'::jsonb), 1, gen_random_uuid()) $$,
  '42501', null, 'non-member: save_expense on another group''s expense fails');
select throws_ok($$ select public.save_expense(jsonb_build_object(
    'id','eeeeeeee-0000-0000-0000-000000000001','group_id','bbbbbbbb-0000-0000-0000-000000000001',
    'title','move','amount_minor',3000,'currency','RWF','category_key','food','spent_at',now(),'split_method','equal',
    'payers','[]'::jsonb,'shares','[]'::jsonb), 1, gen_random_uuid()) $$,
  '42501', null, 'an expense can''t be moved into a group the caller controls');

select * from finish();
rollback;
```

Further test files (all in `supabase/tests/`, run by `.github/workflows/supabase-tests.yml`): `rls_membership_test.sql`, `settlements_test.sql`, `invites_test.sql`, `expense_rpcs_test.sql`, `anon_test.sql`, `sync_account_test.sql`, `review_fixes_test.sql` (one or more tests per fixed finding of the pre-launch security review), `limits_test.sql` (§4.8). They cover:
- a former member seeing only their own expenses;
- an archived group rejecting writes;
- a member being unable to change `role`, `status`, `archived_at`, or `currency` once the group has expenses;
- a settlement by someone who neither paid nor received it being rejected;
- **forgiveness only by the creditor** (or the owner/an admin for a placeholder creditor, with `summary.on_behalf_of` set in the activity row), and never more than the debt; an admin forgiving on behalf of a member **with** an account is rejected;
- **leave/remove refused while the balance isn't 0**;
- invite rate limiting, expiry, and single use, and a removed member being unable to reuse an old invite;
- `save_expense` rejecting a `note` key, unbalanced totals, a currency mismatch, and an unknown category key;
- `delete_expense`, `restore_expense`, `revert_expense` and `delete_settlement` refusing non-members and former members (each definer RPC, D21);
- `revert_expense` restoring a revision;
- **itemized splitting** (`supabase/tests/itemized_test.sql`, below) and the generated **rounding vectors** (`split_vectors_test.sql`, §4.7);
- `anon` being unable to read anything and only able to call `keepalive()`.
- former members' balances staying frozen, roles resetting on rejoin, invites dying with their creator's right to invite, padded personal-only lines and unused split fields being rejected, and `code_hash` being unreadable (`review_fixes_test.sql`).

```sql
-- supabase/tests/itemized_test.sql: the server computes itemized shares itself (§4.7, D23/D24).
begin;
create extension if not exists pgtap with schema extensions;
select plan(7);

insert into auth.users (id, email, aud, role) values
  ('11111111-1111-1111-1111-111111111111', 'alice@test.local', 'authenticated', 'authenticated');
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select public.create_group('aaaaaaaa-0000-0000-0000-000000000001', 'Flat', '#B3522E', 'RWF', 'Alice');
insert into public.group_members (id, group_id, display_name) values
  ('bbbbbbbb-0000-0000-0000-000000000002', 'aaaaaaaa-0000-0000-0000-000000000001', 'Bob'),
  ('cccccccc-0000-0000-0000-000000000003', 'aaaaaaaa-0000-0000-0000-000000000001', 'Carol');

-- helper: Alice's member id, and a payload builder for "Alice paid; items + 10% tax on the shared part"
create temp table me on commit drop as
  select id from public.group_members where user_id = auth.uid();
create or replace function pg_temp.bill(p_shares jsonb, p_items jsonb, p_amount bigint) returns jsonb
language sql as $$
  select jsonb_build_object(
    'id','eeeeeeee-0000-0000-0000-000000000001','group_id','aaaaaaaa-0000-0000-0000-000000000001',
    'title','Dinner','amount_minor',p_amount,'currency','RWF','category_key','food','spent_at',now(),
    'split_method','itemized',
    'payers', jsonb_build_array(jsonb_build_object('member_id',(select id from me),'paid_minor',p_amount)),
    'shares', p_shares, 'items', p_items)
$$;

-- shared part of the 30,000 example: 24,000 of items for 3 people + 2,400 tax by subtotal
create temp table good on commit drop as select
  jsonb_build_array(
    jsonb_build_object('id','11110000-0000-0000-0000-000000000001','position',0,'name','Brochettes','amount_minor',15000,
      'shares', jsonb_build_array(jsonb_build_object('member_id',(select id from me)),
                                  jsonb_build_object('member_id','bbbbbbbb-0000-0000-0000-000000000002'),
                                  jsonb_build_object('member_id','cccccccc-0000-0000-0000-000000000003'))),
    jsonb_build_object('id','11110000-0000-0000-0000-000000000002','position',1,'name','Wine','amount_minor',9000,
      'shares', jsonb_build_array(jsonb_build_object('member_id',(select id from me)),
                                  jsonb_build_object('member_id','bbbbbbbb-0000-0000-0000-000000000002'),
                                  jsonb_build_object('member_id','cccccccc-0000-0000-0000-000000000003'))),
    jsonb_build_object('id','11110000-0000-0000-0000-000000000003','position',2,'kind','tax','split','proportional',
      'name','Tax','amount_minor',2400,
      'shares', jsonb_build_array(jsonb_build_object('member_id',(select id from me)),
                                  jsonb_build_object('member_id','bbbbbbbb-0000-0000-0000-000000000002'),
                                  jsonb_build_object('member_id','cccccccc-0000-0000-0000-000000000003')))
  ) as items,
  jsonb_build_array(
    jsonb_build_object('member_id',(select id from me),'owed_minor',8800),
    jsonb_build_object('member_id','bbbbbbbb-0000-0000-0000-000000000002','owed_minor',8800),
    jsonb_build_object('member_id','cccccccc-0000-0000-0000-000000000003','owed_minor',8800)) as shares;

-- 1. a correct itemized expense is accepted
select is((public.save_expense(pg_temp.bill((select shares from good), (select items from good), 26400),
           null, gen_random_uuid()))->>'status', 'ok', 'itemized expense with tax is accepted');

-- 2. item totals add up: item shares = item amounts, member totals = expense amount
select is_empty($$ select i.id from public.expense_items i
                   join public.expense_item_shares s on s.item_id = i.id
                   where i.expense_id = 'eeeeeeee-0000-0000-0000-000000000001'
                   group by i.id, i.amount_minor having sum(s.owed_minor) <> i.amount_minor $$,
  'every line''s participant amounts add up to the line amount');
select is((select sum(owed_minor) from public.expense_shares where expense_id = 'eeeeeeee-0000-0000-0000-000000000001'),
  26400::numeric, 'member totals add up to the expense amount');
select results_eq($$ select owed_minor from public.expense_shares
                     where expense_id = 'eeeeeeee-0000-0000-0000-000000000001' order by member_id $$,
  $$ values (8800::bigint), (8800::bigint), (8800::bigint) $$,
  'server-computed shares: 5,000 + 3,000 + 800 tax each');

-- 3. client shares that don't match the server's computation are rejected
select throws_ok($$ select public.save_expense(pg_temp.bill(
    jsonb_build_array(
      jsonb_build_object('member_id',(select id from me),'owed_minor',8801),
      jsonb_build_object('member_id','bbbbbbbb-0000-0000-0000-000000000002','owed_minor',8800),
      jsonb_build_object('member_id','cccccccc-0000-0000-0000-000000000003','owed_minor',8799)),
    (select items from good), 26400), 1, gen_random_uuid()) $$,
  '22023', null, 'shares that differ from the server''s own computation are rejected');

-- 4. an item with only me as participant, when I'm the only payer, is rejected (must stay on the phone)
select throws_ok($$ select public.save_expense(pg_temp.bill(
    jsonb_build_array(jsonb_build_object('member_id',(select id from me),'owed_minor',6000)),
    jsonb_build_array(jsonb_build_object('id','11110000-0000-0000-0000-000000000009','position',0,'name','Salad',
      'amount_minor',6000,'shares', jsonb_build_array(jsonb_build_object('member_id',(select id from me))))),
    6000), 1, gen_random_uuid()) $$,
  '22023', null, 'a personal-only item (only me, paid by me) is never accepted');

-- 5. a "note" hidden inside an item is rejected by the nested allowlist
select throws_ok($$ select public.save_expense(pg_temp.bill((select shares from good),
    jsonb_set((select items from good), '{0,note}', '"x"'), 26400), 1, gen_random_uuid()) $$,
  '22023', null, 'unknown keys inside items are rejected');

select * from finish();
rollback;
```

### 11.5 Rate limits and abuse
- Invites: §7. Auth: built-in limits + captcha. Data API: no per-user request limit by default, and abuse is limited to the user's own groups by RLS. Size limits on members, lines, groups and invites: §4.8.
- Length checks on every text column.

### 11.6 Plan, region, and operations
- **Development: free tier, Frankfurt, with the keepalive.** Free projects pause after about a week without activity; a paused project looks "offline" to the app, which keeps working from its cache.
- **Before launch: a paid plan** (no pausing, daily backups, point-in-time recovery available) and a separate **prod** project, also in **Frankfurt**. **🚫 LAUNCH BLOCKER**

---

## 12. Distribution & signing

### 12.1 Before the first release APK: a final application ID

Android identifies an app by its **application ID** (package name), and updates only install over an app with the **same ID and the same signing key**. Gawa currently uses **`com.budget.tracker_app`, which is upstream Cashew's published Play Store ID.** Consequences:
- Gawa can never be published on Play under that ID.
- A friend who also has Cashew installed can't install Gawa (same ID, different key).

**Decided (D18): `io.github.codez47.gawa`**, for both the Android `applicationId` and the iOS bundle ID. It is changed in P0, before any release-signed APK is shared, and **never changes again**: changing it later would force every tester to uninstall and lose their local data. The Kotlin `namespace`/package stays `com.budget.tracker_app`; it's only the code's package, not the installed app's identity. A domain bought later for email and App Links doesn't need to match the ID.

### 12.2 Why the release key must never change

- Android installs an update **only if it's signed with the same key** as the installed app. An APK signed with a different key is refused ("App not installed" or a signature conflict). The user would have to **uninstall first, which deletes all local Cashew data** (personal transactions, wallets, budgets) unless they made a backup.
- **Google sign-in** for Android is tied to package name + **SHA-1 of the signing certificate** (§3.1). A different key means a different SHA-1, so sign-in fails until a new OAuth client is registered.
- App Links (later) are also verified against the key's SHA-256.
- **Losing the key** has the same effect as changing it, so it has to be backed up. Before Play App Signing exists, a lost key can't be recovered.

### 12.3 Now: one release keystore, built and signed locally

- **One** release keystore, created **once** by you (§12.5), and **backed up offline**: an encrypted USB drive or similar, ideally two copies in different places, **not only on this PC**. Store the passwords separately, in a password manager.
- **Never committed.** `.gitignore` already blocks `*.jks`, `*.keystore`, `*.p12`, and `key.properties` (`budget/.gitignore`, `budget/android/.gitignore`, root `.gitignore`). Keep the keystore **outside the repo folder** entirely.
- **Release APKs** are built on your PC (Android Studio, or `flutter build apk --release --dart-define-from-file=.env` from `budget/`) and shared with testers directly. Every release must have a **higher `versionCode`**: the `+N` in `pubspec.yaml`'s `version: 5.4.3+416`. Android refuses to install a lower one over a higher one.
- **CI only builds debug APKs** for testing and **never receives the release key**. Debug APKs from CI use a new random key each run, so they won't install over a release build. Testers should use only your release APKs.

### 12.4 Getting the SHA-1 fingerprints (for Google sign-in) — don't run these yet

`keytool` comes with Android Studio (`"C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe"`) and with the JDK 17 already on this PC.

- **Release key:**
  `keytool -list -v -keystore "D:\path\to\gawa-release.jks" -alias gawa-release`
  (It asks for the store password. Copy the `SHA1:` line, and `SHA256:` for App Links later.)
- **Debug key (one per PC):**
  `keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android`
  (In PowerShell use `"$env:USERPROFILE\.android\debug.keystore"`.)
- **Both at once, via Gradle:** from `budget\android`, run `.\gradlew signingReport`. This lists `debug` and `release` (release only when `key.properties` is present).

### 12.5 Creating the keystore and wiring it up — steps for you, don't run yet

**A. Create the keystore in Android Studio**
1. In Android Studio, **File → Open** → select **`budget/android`** (not the repo root). The signing wizard is only offered for the Android project. Wait for Gradle sync.
2. **Build → Generate Signed App Bundle / APK…** → choose **APK** (or Android App Bundle; either works for creating the key) → **Next**.
3. Under *Key store path*, click **Create new…**:
   - **Key store path:** a folder **outside the repo**, e.g. `D:\keys\gawa\gawa-release.jks`.
   - **Password / Confirm:** a strong password.
   - **Key → Alias:** `gawa-release`. **Password:** use the **same** password as the store (Android Studio creates a PKCS12 keystore, which uses one password for both).
   - **Validity (years):** `30`. Play requires the certificate to be valid until after 22 Oct 2033; 30 years is comfortably beyond that.
   - **Certificate:** your name and/or organisation, and **Country code `RW`**. This information is visible to anyone who inspects the APK.
   - **OK.**
4. Optionally finish the wizard (release build) or **Cancel**: the keystore file has already been created.
5. **Back it up offline immediately** (§12.3) and note the alias and passwords in a password manager.

Equivalent command line (instead of steps 1–4):
`keytool -genkeypair -v -keystore D:\keys\gawa\gawa-release.jks -storetype PKCS12 -keyalg RSA -keysize 2048 -validity 10950 -alias gawa-release`

**B. `budget/android/key.properties`** (gitignored; never commit)
```properties
storePassword=<the store password>
keyPassword=<the same password>
keyAlias=gawa-release
storeFile=D:/keys/gawa/gawa-release.jks
```
Use **forward slashes** (or `\\`) in `storeFile` on Windows; single backslashes are treated as escape characters.

**C. `signingConfig` in `budget/android/app/build.gradle`.** **This is already in place.** The project already contains the standard Flutter setup, so no change is needed:
```groovy
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')   // = budget/android/key.properties
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}
android {
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```
Without `key.properties`, a **release** build fails instead of quietly using the debug key. Keep it that way. Debug builds and CI are unaffected.

**D. Build:** from `budget/`, run `flutter build apk --release --dart-define-from-file=.env`. The output is `budget/build/app/outputs/flutter-apk/app-release.apk`. Check that it's signed with your key using `keytool -printcert -jarfile app-release.apk` (the SHA-1 must match §12.4).

### 12.6 At launch: Play App Signing with this same key

The goal is that testers who sideloaded release APKs can **update through the Play Store** without reinstalling. For that, Play's **app signing key must be your existing key**:
1. Play Console → create the app with the **same application ID** (§12.1).
2. **App integrity → App signing →** choose to **use your existing key**: "Export and upload a key from Java keystore", using Google's **PEPK** tool and the encryption key Play provides. Do **not** let Google generate a new app signing key; that would break updates for every sideloaded install.
3. **Upload key (decided, D20): create a separate upload key** at launch, as a second keystore backed up the same way. Register it in Play Console as the upload key and sign every Play upload (`.aab`) with it; Google can reset it if it's ever lost. **The app signing key stays your original key**, held by Play from then on.
4. **Check before the first release:**
   - [ ] Play Console's *App signing key certificate* **SHA-1 equals your keystore's SHA-1** (§12.4).
   - [ ] The application ID is identical, and `versionCode` is **higher** than every APK given to testers.
   - [ ] Google OAuth Android client(s) include the **app signing key SHA-1** (unchanged) and, if you use a separate upload key, that key's SHA-1 for locally built test APKs.
   - [ ] From then on, **stop sideloading release builds signed with a separate upload key**: they won't install over Play-installed copies. Testers move to Play (internal testing track).
   - [ ] Data safety form, privacy policy URL, and account-deletion URL filled in (§13).

---

## 13. Launch blockers (🚫 must be done before a public Play Store launch)

> Out of scope (friends-only, see the note at the top). Kept for reference in case Gawa is ever launched publicly.

| # | Blocker | Notes |
|---|---|---|
| L1 | **Real support email on a domain we own** | `support@gawa` is a placeholder with no mailbox (`GawaBranding.supportEmail`, README, issue templates). Needed for the Privacy Policy, Terms, and Play listing. |
| L2 | **Custom SMTP** for auth emails | The built-in Supabase sender is rate-limited and for testing only. Send from the same owned domain, with SPF, DKIM, and DMARC set up. |
| L3 | **Paid Supabase plan** for prod | No pausing; backups. Remove the keepalive workflow. |
| L4 | **Google client IDs** | Gawa's own OAuth clients (Android release + debug SHA-1s, Web), replacing every `TODO_GAWA_GOOGLE_*` placeholder. Needed for Google sign-in **and** for the Google Drive backup that protects personal data (§2.5). Sign in with Apple too if iOS ships. |
| L5 | **Play Store account deletion** | In-app deletion **and** a public web page/URL to request deletion; listed in the Data safety form (§11.3). Required by Google Play for apps that create accounts. |
| L6 | **Privacy Policy and Terms** | Gawa's own pages (the app still links to Cashew's `cashewapp.web.app/policy.html`). The Privacy Policy describes the privacy model (§2) accurately: group data on Supabase in Frankfurt, visible to group members; personal data local only; Google Drive backup in the user's own account; the processors (Supabase, Google, SMTP provider); retention; account deletion; contact. Linked from the sign-in screen (§3.4), the About page, and the Play listing; Data safety form consistent with it. Required by Google Play. |
| L7 | **Play App Signing with the existing key + separate upload key** | §12.6. The application ID (`io.github.codez47.gawa`) was fixed in P0 (§12.1). |
| L8 | **Prod project & config** | Separate prod Supabase project (Frankfurt); prod `.env`; RLS and privacy tests passing against it; the read-only drift check (§5.2) clean against it; Security Advisor clean apart from the expected definer-RPC warnings. |
| L9 | **Upstream links** | The "open source" link should point to **Gawa's** repository (GPL-3.0 requires offering Gawa's source to APK recipients). FAQ and other `cashewapp.web.app` links replaced. |
| L10 | **16 KB page size** | Google Play requires 16 KB page-size support for new apps and updates that target Android 15+. Every `arm64-v8a` and `x86_64` `.so` in the **release** build must have ELF `LOAD` segments aligned to ≥ 16 KB and be 16 KB-aligned in the APK. Enforced by the `native-alignment` CI job (§10.6). |
| L11 | **`sync_pull` paging** | Every entity paged (keyset on `updated_at, id`), not only `activity`, so a large group can't produce an unbounded response (§8.2). Built with the sync client in P2. |

---

## 14. Decisions (recorded)

| # | Decision |
|---|---|
| D1 | Personal ledger: **share + clearing** (§9.1) |
| D2 | Sign-in: **Google + email code**; custom SMTP before launch; phone later if there's budget (§3.1) |
| D3 | Old local groups: **retire as read-only with CSV export**; drop in schema 52 (§3.5) |
| D4 | **Any active member** can edit or delete expenses; activity log + undo/history (§4.4, §5.4) |
| D5 | **One currency per group** in v1; `currency` columns kept for later (§4.1) |
| D6 | Removed or departed members see **their own** expenses read-only (§5.3) |
| D7 | Leave/remove **blocked until net = 0**; the creditor can record a payment or **forgive** (logged) (§4.4, §5.4) |
| D8 | **Invite codes + share message**; App Links once we own a domain (§7) |
| D9 | **No push** in v1; local notifications after a pull (§8.2) |
| D10 | **Backend is final: Supabase, Frankfurt** (dev and prod) |
| D11 | **Free tier** for dev with a 3-day keepalive; **paid plan** before launch (§10.5, L3) |
| D16 | No consent checkbox or consent records: a standard "By continuing you agree to the Terms and Privacy Policy" line on the sign-in screen (§3.4) |
| D17 | **Privacy model:** group data on the server (members only); personal data local only, never uploaded; my share becomes a local transaction (§2) |
| D12 | Config via **`--dart-define-from-file`** (§11.1) |
| D13 | Members see **display names only** (§3.3) |
| D14 | **Fixed shared category keys** mapped to local categories per device (§4.2) |
| D15 | Title **pre-filled and editable**, never SMS text (§9.6) |
| D18 | Application ID and iOS bundle ID: **`io.github.codez47.gawa`**; Kotlin namespace unchanged (§12.1) |
| D19 | The group **owner or an admin** can forgive on behalf of a **placeholder** creditor, logged "on behalf of" (§4.4, §5.3) |
| D20 | **Separate upload key** at launch; the original key stays the app signing key (§12.6) |
| D21 | Expenses, their child tables, settlements, revisions and activity are **written only by `security definer` RPCs** that check `auth.uid()` and membership themselves; `authenticated` has no direct write grants on them (§4.6, §5.2) |
| D22 | Tax, tip, service charge and discount are **item kinds** (`expense_items.kind`), not a separate table; split by subtotal by default, or fixed per person (§4.4) |
| D23 | **The server computes every share** from the items and rejects client shares that differ; rounding is **largest remainder, ties by member id**, with shared test vectors for Dart and SQL (§4.7) |
| D24 | **Personal-only items never reach the server**: only lines with another member involved are sent; if someone else paid, my items are shared (§4.4, §9.8) |

---

## 15. Open questions

None open. Q1–Q3 were decided as D18–D20.
