# Security notes

Rules for anyone working on this repo, people and coding agents alike. They apply in particular to the move of group sync from Firebase to Supabase. Treat them as requirements: a change that breaks one of them shouldn't be merged.

This repository is **public**. Assume anything committed, including in history, is visible to everyone.

## 1. Supabase: Row Level Security on every table

- **Turn on RLS for every table** in the `public` schema (and any other exposed schema) when you create it, in the same migration. A table without RLS is readable and writable by anyone who has the anon key, and the anon key ships inside the app.
- **Only group members get access.** Policies must check that `auth.uid()` is a member of the row's group, for example via a `group_members (group_id, user_id)` table. This applies to `SELECT`, `INSERT`, `UPDATE` and `DELETE`.
  - Users can read only the groups they belong to, and those groups' members, expenses, shares and settlements.
  - Writes must check membership in `WITH CHECK` as well, so nobody can insert rows into a group they're not in.
  - Don't write policies that are just `using (true)` or `auth.role() = 'authenticated'`.
- Membership changes (invites, joins, removals) go through a controlled path, such as an RPC or Edge Function that validates the invite. Clients must not insert themselves into arbitrary groups.
- Test every policy with at least two users: a member and a non-member must get different results.

## 2. Shared expenses carry only what the group needs

A shared expense row (and anything synced to other members) may contain **only**:

- title
- amount
- date
- currency
- category **name** (not the local category ID)
- payer(s)
- each member's share

It must **never** include:

- the transaction `note`
- raw SMS text, including `[sms_draft]` bodies, sender, balances, account or reference numbers
- local wallet / account IDs, local category IDs, or any other personal-ledger fields

Personal (non-shared) transactions, SMS rules, and SMS-derived drafts stay **on the device only**. Build the shared payload field by field. Never serialize a whole local row (`toJson()`) and upload it.

## 3. No secrets in the repo

- Configuration comes from `budget/.env`, which is gitignored. `budget/.env.example` documents the variables with placeholder values only.
- The app may contain only the Supabase **URL** and **anon key**.
- The Supabase **`service_role` key must never be in the app, in `.env`, or anywhere in this repo.** It bypasses RLS. Use it only in server-side code, such as Edge Function secrets.
- Never commit keystores, `key.properties`, `.p12`/`.pem` files, service-account JSON, OAuth client secrets, database files, or logs. `.gitignore` covers these, so don't override it with `git add -f`.
- If a secret is committed by mistake, **rotate it first**, then clean up. Removing it in a later commit doesn't un-expose it.

## 4. Local-only files

- `SECURITY_AUDIT.md` (the audit report) stays **uncommitted**. It's in `.gitignore`.
- `agentshandoff/` (agent session notes) stays **uncommitted**. It's in `.gitignore`.
- `budget/logs/` (debug logs) may contain group names and IDs. Don't commit or share them.

## 5. Placeholders still to fill in

Upstream Cashew identities were removed and replaced with clearly marked placeholders. Search for `TODO_GAWA_` (and `TODO-GAWA-` in `Info.plist`):

- Support email `support@gawa` (placeholder, **not a working mailbox**): `budget/lib/branding.dart` (`GawaBranding.supportEmail`), `README.md`, `.github/ISSUE_TEMPLATE/*.md`
- `TODO_GAWA_GOOGLE_IOS_CLIENT_ID`: `budget/lib/google_sign_in_config.dart`, `budget/ios/Runner/Info.plist`
- `TODO_GAWA_GOOGLE_WEB_CLIENT_ID`: `budget/web/index.html`
