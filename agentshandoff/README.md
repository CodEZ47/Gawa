# Agent handoff

This folder is **gitignored**. Each agent should **append or edit** this file before ending a session so the next agent has working context.

## How to use

1. Add a new **session log** block at the **top** (below this section), newest first.
2. Keep entries factual: what changed, file paths, commands run, what is left undone.
3. Do not put secrets, API keys, or personal data here.

---

## Session log (newest first)

### 2026-04-23 — Firestore member doc IDs + group padding

**Goal:** Stop **wrong member names** when syncing (Firestore `members` docs keyed by `deviceIdHash` collided for multiple `pending` rows / ambiguous ids); align **horizontal padding** with `PageFramework` on group screens.

**Done:**
- **`budget/lib/services/firestore_sync_service.dart`**: Member writes use **`members/{member.id}`** (SQLite UUID) with payload fields **`deviceIdHash`**, **`name`**, **`dateJoined`**; **`pushAllGroupMembers`**, **`pushSingleMember`**; **`subscribeToGroup`** ends with **`pushAllGroupMembers`**; snapshot handler accepts **UUID doc ids** (insert with `id: Value(docId)`) and **legacy 64-hex** doc ids (hash-as-id) for one-off migration.
- **`budget/lib/pages/groups/groupEditPage.dart`** / **`joinGroupPage.dart`** / **`groupDetailPage.dart`**: Call **`pushAllGroupMembers`** where appropriate after local changes; manual member insert uses **explicit UUID** + **`pushSingleMember`**.
- **`budget/lib/pages/groups/groups_layout.dart`**: Shared **`GawaGroupsLayout.emptyStatePadding`** (vertical inset; horizontal from framework).
- **`budget/lib/pages/groups/groupDetailPage.dart`**: Removed **duplicate** inner horizontal **22** so content uses the same inset as other group pages; empty state uses **`GawaGroupsLayout`**.
- **`budget/lib/pages/groups/groupBalancePage.dart`**: Empty / no-member states use **`GawaGroupsLayout.emptyStatePadding`**.

**Follow-ups:** Full **transaction history replication** for joiners (all group-linked txs on their transaction list) is **not** in this change — needs product + schema design.

---

### 2026-04-23 — Firestore init order: `main.dart` only

**Goal:** Run **`FirestoreSyncService.instance.initialize()`** and **`subscribeToAllLocalGroups()`** only after **`Firebase.initializeApp`** (in **`main.dart`**, before **`runApp`**), not from **`initializeDefaultDatabase`**.

**Done:**
- **`budget/lib/main.dart`**: After the Android `Firebase.initializeApp` try/catch, **`await FirestoreSyncService.instance.initialize()`**, **`await …subscribeToAllLocalGroups()`**, **`debugPrint('FirestoreSyncService: ready')`**; import **`firestore_sync_service.dart`**.
- **`budget/lib/database/initializeDefaultDatabase.dart`**: Removed Firestore init/subscribe calls and the unused import.

---

### 2026-04-23 — Firestore real-time group sync (replaces Wi‑Fi Direct)

**Goal:** Replace Wi‑Fi Direct P2P group sync with **Firebase** (**Firestore** + **anonymous Auth**), mirroring local SQLite groups/members/shared expenses to the cloud and merging incoming snapshots.

**Done:**
- **`budget/pubspec.yaml`**: `firebase_core`, `cloud_firestore`, `firebase_auth` (^3 / ^5 as requested; resolver picked newer minors).
- **`budget/android/build.gradle`**: `buildscript` classpath `com.google.gms:google-services:4.4.1`.
- **`budget/android/app/build.gradle`**: `apply plugin: 'com.google.gms.google-services'` at bottom.
- **`budget/lib/firebase_options.dart`**: Android `FirebaseOptions` derived from existing `google-services.json` (no `flutterfire configure`).
- **`budget/lib/main.dart`**: `Firebase.initializeApp` before `runApp` (Android + non-web); Firestore sync bootstrap ordering is documented in the **newest** 2026-04-23 session above.
- **`budget/lib/services/firestore_sync_service.dart`**: Singleton — anonymous sign-in on `initialize()`; `pushGroup` / `pushMember` (Firestore always `isCurrentDevice: false`) / `pushExpense`; `subscribeToGroup` + `subscribeToAllLocalGroups` with merge rules aligned to former Wi‑Fi payload (member by `deviceIdHash`, expense by id + newer `dateTimeModified`); `dispose()` cancels subs.
- **`budget/lib/database/initializeDefaultDatabase.dart`**: Default categories, settlement category, default wallet, prune/migrate groups (no Firestore — see newest session).
- **`budget/lib/pages/groups/groupEditPage.dart`**: After local group insert, `pushGroup` + `pushMember`.
- **`budget/lib/pages/groups/joinGroupPage.dart`**: After join, `pushMember` + `subscribeToGroup`.
- **`budget/lib/pages/groups/groupDetailPage.dart`**: Removed **Sync** UI; **real-time** status row (green dot + `gawa-firestore-sync-status`); `pushMember` after **Add this device** flows.
- **`budget/lib/pages/groups/groupBalancePage.dart`**: Removed sync **FAB**; same real-time status row on balance content.
- **`budget/lib/pages/addTransactionPage.dart`**: After `upsertSharedExpenseForTransaction`, `pushExpense` (split sheet only returns a draft — doc comment added in **`split_expense_sheet.dart`**).
- **`budget/assets/translations/generated/en.json`**: `gawa-firestore-sync-status`.
- **`firestore.rules`** (repo root): anonymous-auth read/write for `groups/{groupKey}` and subcollections `members`, `expenses`.
- **Removed:** `wifi_direct_service.dart`, `syncPage.dart`, `WifiDirectManager.kt`; **AndroidManifest**: Wi‑Fi Direct / P2P permissions + feature; **MainActivity.kt**: Wi‑Fi Direct manager wiring.

**Commands:** `flutter pub get` (from `budget/`).

**Next steps:** Deploy **`firestore.rules`** in Firebase console (or CI); enable **Anonymous** auth in Firebase; mirror **`gawa-firestore-sync-status`** in other locale JSONs; consider **remapping** remote `payerId` / `splits_json` member UUIDs across devices (same limitation as legacy Wi‑Fi full-row sync); optional **`pushGroup`** when joiner creates shell group so owner metadata merges; **`FirestoreSyncService.dispose()`** if you add a sign-out lifecycle.

---

### 2026-04-22 — Group id / `groupKey` alignment + sync payload canonical `groupKey`

**Goal:** Fix Wi‑Fi sync **groupId mismatch** between group creator (`id` ≠ `groupKey`) and joiner (`id` == invite == `groupKey`); unify identity on disk and on the wire.

**Done:**
- **`budget/lib/pages/groups/groupEditPage.dart`**: New groups use **one UUID** for both **`groups.id`** and **`groups.groupKey`**.
- **`budget/lib/services/wifi_direct_service.dart`**: Sync JSON root uses **`groupKey`** (legacy payloads still read **`groupId`** via `_syncPayloadRootGroupKey`); **`buildSyncPayload` / `applySyncPayload` / `computeIncomingSyncPreview`** resolve the row by **`groupKey`**, use **`localRowId`** for FK queries/writes, normalize nested **`groupId`** to **`wireKey`** on build, **`copyWith(groupId: localRowId)`** on insert; **`syncWithDevice`** no longer takes a separate `groupId` argument.
- **`budget/lib/pages/groups/syncPage.dart`**: **`SyncPage(groupKey:)`** only; all sync service calls use **`widget.groupKey`**.
- **`budget/lib/pages/groups/groupDetailPage.dart`** / **`groupBalancePage.dart`**: Open **`SyncPage`** with **`groupKey`** only.
- **`budget/lib/database/tables.dart`**: **`migrateGroupRowIdsToMatchGroupKeys()`** — for each group with **`id != group_key`**, updates **`group_members`**, **`shared_expenses`**, **`sync_logs`**, then **`groups.id`**, inside a transaction.
- **`budget/lib/database/initializeDefaultDatabase.dart`**: Calls migration after **`pruneOrphanedSharedExpenses`**.
- **`budget/lib/pages/groups/joinGroupPage.dart`**: Doc comment updated for the new invariant.

**Files:** `budget/lib/pages/groups/groupEditPage.dart`, `budget/lib/services/wifi_direct_service.dart`, `budget/lib/pages/groups/syncPage.dart`, `budget/lib/pages/groups/groupDetailPage.dart`, `budget/lib/pages/groups/groupBalancePage.dart`, `budget/lib/database/tables.dart`, `budget/lib/database/initializeDefaultDatabase.dart`, `budget/lib/pages/groups/joinGroupPage.dart`, `agentshandoff/README.md`

**Next steps:** Optional **payload version bump** + stricter rejection of legacy `groupId`-only payloads; mirror any new user-facing strings if added; verify **`UPDATE groups SET id`** on all SQLite targets you ship (FK `ON UPDATE` is not assumed — child tables are updated first).

---

### 2026-04-22 — Wi‑Fi Direct Sync UI (`SyncPage`)

**Goal:** Full-screen sync flow: Android permissions → P2P discovery → connect → TCP + HMAC handshake → exchange `GAWA_SYNC:` JSON → **preview** (no DB writes) → user confirm → `applySyncPayload` → teardown; entry points from group detail and group balance FAB.

**Done:**
- **`budget/lib/pages/groups/syncPage.dart`** (new): Phased UI (`_SyncUiPhase`) with detailed file-level comments on async/event ordering; `permission_handler` + **`DeviceInfoPlugin`** (SDK ≥ 33) for **`NEARBY_WIFI_DEVICES`**; **`WifiDirectService`** discovery stream + **`getPeers`** refresh; connect + **`_waitForGroupFormed`** subscription-before-`connect` pattern; GO vs client **`startServer` / `startClient`**, **`performHandshake(isInitiator: !isGo)`**; payload order matches **`syncWithDevice`**; **`computeIncomingSyncPreview`** for summary + scrollable detail; **Confirm** / **Cancel**; success copy with counts; handshake-failure card + **Retry**; non-Android short-circuit; **`go-back`** for error/unsupported.
- **`budget/lib/services/wifi_direct_service.dart`**: **`WifiSyncIncomingPreview`** + **`computeIncomingSyncPreview`** (dry-run counts vs **`applySyncPayload`** rules); public **`wrapSyncPayload` / `unwrapSyncPayload`** for the UI exchange.
- **`budget/lib/pages/groups/groupDetailPage.dart`**: **Sync with nearby device** button → **`SyncPage(groupId, groupKey)`**.
- **`budget/lib/pages/groups/groupBalancePage.dart`**: **`FloatingActionButton.extended`** **Sync** → loads **`Group`** row for **`groupKey`** then **`SyncPage`**.
- **`budget/assets/translations/generated/en.json`**: **`gawa-sync-*`** strings (status, errors, preview rows, FAB short label).

**Files:** `budget/lib/pages/groups/syncPage.dart`, `budget/lib/services/wifi_direct_service.dart`, `budget/lib/pages/groups/groupDetailPage.dart`, `budget/lib/pages/groups/groupBalancePage.dart`, `budget/assets/translations/generated/en.json`, `agentshandoff/README.md`

**Next steps:** Mirror **`gawa-sync-*`** in other locale JSONs; optional **symmetric** “outgoing” summary on preview; **chunked** socket lines if payloads grow. (**Resolved:** owner/joiner **`groupKey`** wire identity — see newer session log.)

---

### 2026-04-22 — Join group flow + share invite

**Goal:** Second device joins via invite UUID; list entry to open join UI; share invite from group detail.

**Done:**
- **`budget/lib/pages/groups/joinGroupPage.dart`** (new): Fields invite key (UUID regex), local group name, member name; **Join** inserts **`Group`** with **`id` = `groupKey` = trimmed invite** (matches owner **`groupKey`** for HMAC), default color hex; inserts **`GroupMember`** with **`hmacSha256HexForDevice(invite, rawDeviceId)`**, **`isCurrentDevice: true`**; success snackbar **`gawa-join-success`**; navigates to **`GroupDetailPage`**; duplicate-id and validation errors.
- **`budget/lib/pages/groups/groupsListPage.dart`**: Secondary **Join a group** control above the FAB (`pushRoute` → **`JoinGroupPage`**).
- **`budget/lib/pages/groups/groupDetailPage.dart`**: **Share invite key** **`Button`** → **`Share.share`** with **`gawa-share-invite-text`** (`share_plus` already in **`pubspec.yaml`**).
- **`budget/assets/translations/generated/en.json`**: **`gawa-join-*`**, **`gawa-share-invite-*`**, **`gawa-join-groups-list-button`**.

**Files:** `budget/lib/pages/groups/joinGroupPage.dart`, `budget/lib/pages/groups/groupsListPage.dart`, `budget/lib/pages/groups/groupDetailPage.dart`, `budget/assets/translations/generated/en.json`, `agentshandoff/README.md`

**Next steps:** Clarify UX copy: invite is **`groupKey`**, not creator **`group.id`**; optional deep link `gawa://join?key=`; mirror strings in other locales; after Wi‑Fi sync, consider **deduping** if owner `id` ≠ `groupKey` vs joiner shell row.

---

### 2026-04-22 — Dart `WifiDirectService` (WiFi Direct sync façade)

**Goal:** Flutter service on MethodChannel `com.gawa.app/wifidirect` + EventChannel `com.gawa.app/wifidirect/events`, with HMAC handshake, JSON sync payload build/apply, and orchestrated `syncWithDevice`.

**Done:**
- **`budget/lib/services/wifi_direct_service.dart`** (new): Singleton **`WifiDirectService.instance`** wrapping **`initialize` / `startDiscovery` / `stopDiscovery` / `getPeers` / `connect` / `disconnect` / `startServer` / `startClient` / `sendMessage` / `receiveMessage` / `cleanup`**; **`events`** → **`Stream<WifiDirectEvent>`** (`PeersChangedEvent`, `ConnectionChangedEvent`, `ThisDeviceChangedEvent`); **`performHandshake`** (initiator vs responder per spec, **HMAC-SHA256** via `crypto`, nonce+1||groupKey second message); **`buildSyncPayload`** / **`applySyncPayload`** (Drift `SharedExpense` / `GroupMember` / `itemsJson` merge for `isGroupItem` only, **`SyncLogs`** upsert); **`syncWithDevice`** (P2P connect → GO=`startServer`+responder handshake+recv-then-send payload / client=`startClient`+initiator send-then-recv → **`SyncResult`**); **`lastKnownGroupOwnerHost`** from connection events; Base64 line wrapper **`GAWA_SYNC:`** for JSON on socket; Android-only guards (`Platform.isAndroid`). Extensive comments for WiFi P2P / TCP / auth flow.

**Files:** `budget/lib/services/wifi_direct_service.dart`, `agentshandoff/README.md`

**Next steps:** Runtime **location / nearby** permissions UI before discovery; resolve **P2P connect vs TCP host** ordering (ensure `ConnectionChanged` before `startClient`); **chunked** payloads if JSON exceeds practical line size; **iOS** stub or alternate transport; wire **`syncWithDevice`** from a group settings / “Sync nearby” UI; consider **transaction-level** sync beyond line items + shared expenses.

---

### 2026-04-22 — Android WiFi Direct native bridge (MethodChannel + EventChannel)

**Goal:** Kotlin wrapper around `WifiP2pManager` for Gawa, exposed to Flutter on `com.gawa.app/wifidirect` and `com.gawa.app/wifidirect/events`.

**Done:**
- **`budget/android/app/src/main/kotlin/com/budget/tracker_app/WifiDirectManager.kt`** (new): Implements **MethodChannel** `com.gawa.app/wifidirect` — `initialize`, `startDiscovery`, `stopDiscovery`, `getPeers`, `connect`, `disconnect`, `startServer` (port **8988**), `startClient`, `sendMessage`, `receiveMessage`, `cleanup`. Implements **EventChannel** `com.gawa.app/wifidirect/events` — emits **`peersChanged`** (with peer maps), **`connectionChanged`** (group formed, GO flag, owner address), **`thisDeviceChanged`**. BroadcastReceiver for `WIFI_P2P_*` actions; peer list via `requestPeers`; sockets on a background executor; heavy Kotlin file comments for WiFi P2P concepts.
- **`budget/android/app/src/main/kotlin/com/example/budget/MainActivity.kt`**: Constructs **`WifiDirectManager(this, flutterEngine.dartExecutor.binaryMessenger)`** in **`configureFlutterEngine`** (replaces prior instance if engine reconfigured); **`dispose()`** on **`onDestroy`**.
- **`budget/android/app/src/main/AndroidManifest.xml`**: **`ACCESS_WIFI_STATE`**, **`CHANGE_WIFI_STATE`**, **`ACCESS_FINE_LOCATION`**, **`NEARBY_WIFI_DEVICES`** (`neverForLocation`, `tools:targetApi="33"`); optional **`uses-feature` wifi.direct** `required=false`.

**Commands:** `./gradlew :app:compileDebugKotlin` (or full `flutter build apk`) when the Android toolchain is available — project may emit unrelated plugin warnings during Flutter compile steps.

**Next steps:** Dart service class + **runtime permission** flows (`ACCESS_FINE_LOCATION` / `NEARBY_WIFI_DEVICES`); group-owner vs client role for **which side calls `startServer` vs `startClient`** after `connectionChanged`; consider **Foreground Service** if long-running P2P sessions are required on newer Android; iOS has no WiFi Direct equivalent (document or stub).

---

### 2026-04-22 — Itemization over-cap UI, split amount from group lines, group detail padding

**Fixed:**
1. **`transaction_items_editor.dart`**: When line-item sum exceeds the transaction amount, show a red **`transaction-items-exceed-total`** message under the list; **Add item** uses **`Button(disabled: …)`**.
2. **`addTransactionPage.dart`**: **`_lineItemsExceedTransactionTotal()`** + early return in **`addTransactionLocked`**; main save, duplicate, and transaction-action buttons **`disabled`** when over cap. Split save validation uses **`_expectedSplitTotalForTransaction`** (group-tagged item sum when items exist and that sum is positive, else full **`abs(amount)`**) vs **`pendingSplitExpense.totalAmount`**.
3. **`split_expense_sheet.dart`**: **`_splitTotal`** = **`sumGroupTaggedItemAmounts(_lineItems)`** when items exist and group sum exceeds a small epsilon, else **`totalAmountAbs`**; equal split, running total, confirm, and draft **`totalAmount`** use **`_splitTotal`**. Hint **`split-expense-transaction-total-hint`** when split total ≠ full transaction. Toggling group/personal calls **`_redistributeEqual()`** in equal mode. **`split-expense-total`** English string set to **“Amount to split”**.
4. **`group_detail_page.dart`**: Horizontal **22** padding on main content (and not-found), matching common in-app form/list insets when **`PageFramework`** horizontal padding is 0 on narrow widths.

**Files:** `budget/lib/widgets/transaction_items_editor.dart`, `budget/lib/pages/addTransactionPage.dart`, `budget/lib/pages/groups/split_expense_sheet.dart`, `budget/lib/pages/groups/groupDetailPage.dart`, `budget/assets/translations/generated/en.json`, `agentshandoff/README.md`

**Next steps:** Optional snackbar when save blocked by line-item cap; duplicate **`en.json`** keys to other locales; revisit **initial split draft** from DB if old **`totalAmount`** was full tx but items now imply a smaller group split.

---

### 2026-04-22 — Transaction line items (`itemsJson`)

**Goal:** Optional itemization on transactions: JSON on `transactions.items_json`, model + add/edit UI, list-row hint + expand, split sheet toggles for group vs personal with sum of group-tagged amounts.

**Done:**
- Schema **49**: nullable `itemsJson` on `Transactions`, migration `from48To49` (see `lib/database/tables.dart`, `schema_versions.dart`); `lib/models/transaction_item.dart` (`parseTransactionItemsJson`, `transactionItemsToJson`, group sum helper).
- `lib/widgets/transaction_items_editor.dart`: collapsed **Items** section, list + delete, add bottom sheet (name, amount, optional category, group toggle), itemized vs unallocated summary.
- `lib/widgets/transactionEntry/transaction_entry_line_items.dart` + `transactionEntry.dart`: **“N items”** row with expand for bullet list.
- `lib/pages/addTransactionPage.dart`: `_transactionLineItems` load/save via `createTransaction()` → `itemsJson`; editor below notes; split sheet receives items + `onTransactionLineItemsChanged`.
- `lib/pages/groups/split_expense_sheet.dart`: when items exist, list with **Group** switch per row + **Tagged for group: {amount}** line; `openSplitExpenseSheet` optional `transactionLineItems` / callback.
- `assets/translations/generated/en.json`: `transaction-items-*`, `split-expense-line-items-*`.

**Commands:** `dart run build_runner build --delete-conflicting-outputs` (after schema) if you change `tables.dart` again.

**Follow-ups / next steps:**
- **Phase 3:** sync `itemsJson` / group flags for shared budgets as designed.
- Optional: enforce item sum vs transaction total (currently informational in editor only; split validation still uses full transaction amount).
- Mirror new translation keys in other locale JSONs if maintained.

---

### 2026-04-22 — Groups default tab, shortcut sheet fix, shared expense cleanup

**Goal:** (1) Show **Groups** on the bottom bar by default and fix **long-press shortcut picker** showing a blank sheet; (2) remove **ghost group balances** when a transaction is deleted but its `shared_expenses` row remained.

**Done:**
- `lib/struct/defaultPreferences.dart`: default **`customNavBarShortcut2`** is **`"groups"`** (third slot) instead of `"budgets"`.
- `lib/struct/settings.dart`: **one-time migration** — if shortcuts are still the legacy triple `home` / `transactions` / `budgets`, set slot 2 to **`groups`**; after settings load, **`navBarIconsData = getNavBarIconsData()`** so icon map matches current code (e.g. new keys like `groups`).
- `lib/widgets/openBottomSheet.dart`: new parameter **`useRootNavigator`** (default `false`), passed through to **`showSlidingBottomSheet`**.
- `lib/widgets/bottomNavBar.dart`: shortcut picker **`openBottomSheet(..., useRootNavigator: true)`** so the sheet uses the **root** `Navigator` (nested shell `Navigator` was leaving an empty / wrong overlay); **`NavBarShortcutSelection`** skips unknown **`navBarIconDataKey`** instead of throwing.
- `lib/database/tables.dart`: **`deleteTransaction`** / **`deleteTransactions`** now remove matching **`shared_expenses`** rows first; new **`pruneOrphanedSharedExpenses()`** (`DELETE … WHERE transaction_id NOT IN (SELECT transaction_pk FROM transactions)`); **`watchSharedExpensesForGroupId`**, **`getSharedExpensesForGroupId`**, **`watchAllSharedExpenses`** use **`innerJoin` to `transactions`** so balances never include orphans.
- `lib/database/initializeDefaultDatabase.dart`: calls **`pruneOrphanedSharedExpenses()`** once per init after wallets.

**Follow-ups / next steps:**
- Users who customized the third slot to **budgets** keep it; only **unmodified legacy defaults** migrate to **groups**.
- If a **fourth** primary shortcut is ever required (home + tx + budgets + groups), the bottom bar layout would need a product change.

---

### 2026-04-22 — Groups tab + partial settle + Settlement category

**Goal:** (1) Partial settle-up with amount field and proportional `splits_json` reduction; (2) bottom-nav / sidebar / shortcut entry for **Groups** (stack index **18**) reusing `GroupsListPage` with per-group balance line + FAB + scroll-to-top; (3) stop using category `"0"` for settlements — dedicated **Settlement** category (`gawa-settlement` PK), created from `initializeDefaultDatabase`.

**Done:**
- `lib/services/group_balance_logic.dart`: replaced full settle with **`applyMemberSettlement`** (payment `pay`, factor `1 - pay/totalUnsettled` per unsettled line for that member; `settled: true` only when remaining ≤ eps). **`totalUnsettledForMemberInGroup`** now sums **all** unsettled lines per member per expense. Transaction uses caller-supplied **`categoryFk`** and **`pay`** magnitude.
- `lib/pages/groups/groupBalancePage.dart`: settle flow uses **`openBottomSheet`** + amount **`TextInput`** (pre-filled); notes use formatted **actual** pay amount; calls **`ensureSettlementCategoryExists`** then **`SettlementCategory.categoryPk`**.
- `lib/database/initializeDefaultDatabase.dart`: **`ensureSettlementCategoryExists()`** (blue `0xFF1565C0`, `exchange-arrows.png`, order 12) invoked on every init after default categories block.
- `lib/struct/settlement_category.dart`: stable PK `gawa-settlement` (unchanged).
- `lib/pages/groups/groupsListPage.dart`: public **`GroupsListPageState`** + **`PageFramework` key** for scroll-to-top; **`enableBackButton`** (default `true`, `false` in main nav); **`watchAllSharedExpenses`** + per-row balance (owed / owe / even).
- `lib/widgets/navigationFramework.dart`: **`groupsListPageStateKey`**, **`pagesExtended`** entry **18** — `GroupsListPage(key: …, enableBackButton: false)`.
- `lib/struct/navBarIconsData.dart`: **`"groups"`** (`Icons.groups_outlined` / `Icons.groups_rounded`, label `gawa-groups`, index 18).
- `lib/widgets/bottomNavBar.dart`: **`scrollToTop`** for index **18**; **`SelectNavBarShortcutPopup`** row for **groups**.
- `lib/widgets/navigationSidebar.dart`: **Groups** sidebar button after Budgets.
- `assets/translations/generated/en.json`: settlement amount copy, **`default-category-settlement`**, list balance strings; removed obsolete settle confirm strings that referenced category `"0"`.

**Follow-ups / next steps:**
- Duplicate new/changed **`gawa-*`** / **`default-category-settlement`** keys in other locale JSONs if you maintain them.
- Optional: if **shortcut** slots can point to **groups**, extend **`settingsPage`** “open budgets list when not pinned” style logic for **groups** if you add a similar settings tile.
- Optional: **`AnimateFAB`** rules if index 18 should ever show the global add-transaction FAB (currently excluded by design).

---

### 2026-04-22 — Group balance: multi-payer gross matrix + net per person

**Goal:** Replace pairwise “only when you or they paid” logic with flows where **any payer** creates debts from every other member with an unsettled share; **net** each pair (A,B) by subtracting reciprocal gross so e.g. Bob↔Alice simplifies to one direction.

**Done:**
- `lib/services/group_balance_logic.dart`: **`buildGrossOwedMatrix`** — for each `SharedExpense`, each unsettled non-payer line adds `owed[member][payerId] += amount`; **`netVersus(me, other, gross)`** = `(other→me) - (me→other)` (positive ⇒ other owes me). **`reimbursableOwedToMe`** / **`totalYouOweOthers`** use the matrix. Removed old payer-only pairwise implementation.
- `lib/pages/groups/group_balance_logic.dart`: **re-export** of the service (requested path under `pages/groups/`).
- `lib/pages/groups/groupBalancePage.dart`: build matrix once per rebuild; member rows + settle confirm use **`netVersus`**.
- `groupDetailPage` / home widget unchanged in code (they already call `reimbursableOwedToMe` / `totalYouOweOthers`).
- `assets/translations/generated/en.json`: updated **`gawa-balance-legend`** copy.

**Follow-ups / next steps:**
- **Full graph simplification** (e.g. A→B→C chains into fewer edges) is **not** implemented — only **pairwise** netting between each two people.
- Settle still clears **all** of a member’s unsettled lines; paper-trail **amount** is still **total** unsettled for that member — if that should match **net vs current user** only, revisit product rules.

---

### 2026-04-22 — Group balance dashboard + home reimbursements widget

**Goal:** Per-group balances from unsettled `splits_json`, settle-up flow with paper-trail transaction, summary on group detail, home widget for total owed across groups.

**Done:**
- `lib/services/group_balance_logic.dart`: parse splits; **pairwise** net (payer vs others, unsettled only); `reimbursableOwedToMe` / `totalYouOweOthers`; `settleMemberInGroup` updates all `shared_expenses` rows for the group (member’s lines → `settled: true`, `settledAt` ISO), sets `dateTimeModified`, then `createOrUpdateTransaction` category `"0"` (sign from pairwise net vs total unsettled magnitude).
- `lib/pages/groups/groupBalancePage.dart`: streams group/members/shared expenses; per-member cards (green / red / neutral); **Settle up** → `openPopup` confirm → settle + snackbar.
- `lib/pages/groups/groupDetailPage.dart`: tappable summary card (owed / owe / all settled) → `GroupBalancePage`.
- `lib/pages/homePage/homePageGawaGroupBalances.dart`: triple `StreamBuilder`; line like “You are owed {amount} across {count} groups”; tap → `GroupsListPage`; `KeepAliveClientMixin`.
- `lib/database/tables.dart`: `watchSharedExpensesForGroupId`, `getSharedExpensesForGroupId`, `watchAllSharedExpenses`.
- `lib/pages/homePage/homePage.dart`, `lib/pages/editHomePage.dart`, `lib/struct/defaultPreferences.dart`: section key `gawaGroupBalances` + `showGawaGroupBalances` / `FullScreen` (default on, first in `homePageOrder`).
- `assets/translations/generated/en.json`: `gawa-group-balance-*`, `gawa-balance-*`, `gawa-settle-*`, `gawa-settlement-*`, `gawa-detail-balance-*`, `gawa-home-*`, `gawa-home-widget-name`.

**Fix (this session):** `pairwiseNetTowardMe` call sites used wrong arg name `expenses` → **`groupExpenses`**; removed redundant imports.

**Files touched:** `budget/lib/services/group_balance_logic.dart` (new), `budget/lib/pages/groups/groupBalancePage.dart` (new), `budget/lib/pages/groups/groupDetailPage.dart`, `budget/lib/pages/homePage/homePageGawaGroupBalances.dart` (new), `budget/lib/database/tables.dart`, `budget/lib/pages/homePage/homePage.dart`, `budget/lib/pages/editHomePage.dart`, `budget/lib/struct/defaultPreferences.dart`, `budget/assets/translations/generated/en.json`, `agentshandoff/README.md`

**Follow-ups / next steps:**
- Pairwise model **ignores** debts when a **third member** paid; extending to full “group ledger” would need a different algorithm.
- Mirror new `gawa-*` strings in non-English locale JSON if applicable.
- Optional: home card deep-link to **first group with balance** instead of `GroupsListPage`.

---

### 2026-04-22 — Optional split-with-group on transactions

**Goal:** Add optional group split flow on add/edit transaction, persist `SharedExpense`, show one-line summary on transaction list rows; keep existing transaction behavior unchanged.

**Done:**
- `lib/pages/addTransactionPage.dart`: `pendingSplitExpense` state; **Split with group** `LowKeyButton` + `HorizontalBreakAbove` when expense, plain type (`selectedType == null`), real category (not `"0"`); same control inside expanded **More options**; post-frame load of existing split when editing; clears draft when switching to income, special type, or category `"0"`; pre-save validation that split total matches `abs(transaction.amount)` (~0.009); after successful `createOrUpdateTransaction`, `upsertSharedExpenseForTransaction` or `deleteSharedExpensesForTransactionPk` when `removeSplit`.
- `lib/pages/groups/split_expense_sheet.dart` (existing): `describeSharedExpenseSummary(context, se)` for list copy; minor lint fix on amount pick.
- `lib/database/tables.dart`: `watchSharedExpenseForTransactionPk` stream for reactive UI.
- `lib/widgets/transactionEntry/transactionEntry.dart`: `StreamBuilder` + `FutureBuilder` line under tags when a split exists.
- `assets/translations/generated/en.json`: `split-*`, `split-with-group*`, `split-expense-enter-amount-first`, `confirm`.

**Files touched:** `budget/lib/pages/addTransactionPage.dart`, `budget/lib/pages/groups/split_expense_sheet.dart`, `budget/lib/widgets/transactionEntry/transactionEntry.dart`, `budget/lib/database/tables.dart`, `budget/assets/translations/generated/en.json`, `agentshandoff/README.md`

**Commands / notes:** `dart analyze` on the touched paths (warnings only, mostly pre-existing in large files).

**Follow-ups / next steps:**
- Duplicate new translation keys in non-English `assets/translations/generated/*.json` if maintained.
- Optional: format split summary using **transaction row’s wallet** instead of `selectedWalletPk`.
- Sync/export story for `shared_expenses` remains future work.

---

### 2026-04-22 — Gawa group management UI

**Goal:** Groups list / create / detail screens matching SMS rules + categories patterns; settings entry under **Gawa**; device member hash via HMAC-SHA256.

**Done:**
- `lib/pages/groups/groupsListPage.dart`: `StreamBuilder` on `groups` + `groupMembers` for counts; row shows name, member count, color swatch; FAB → `GroupEditPage`; row tap → `GroupDetailPage`; styling aligned with `smsRulesListPage` (container + shadow).
- `lib/pages/groups/groupEditPage.dart`: name `TextInput`, horizontal `SelectColor`, save inserts `groups` with explicit `id` + `groupKey` (UUIDs) + `colorHex`; pops then opens `GroupDetailPage` with `highlightInviteKey` snack hint.
- `lib/pages/groups/groupDetailPage.dart`: streams group + members; copyable invite key (`copyToClipboard`); **Add this device** clears other `isCurrentDevice` in group, then inserts/updates member with `deviceIdHash = Hmac(sha256, utf8(groupKey))(utf8(rawDeviceId))` hex via `rawDeviceIdForGroupHash()` (Android `id`, iOS vendor id, web `getDeviceInfo`); **Add member by name** bottom sheet → `deviceIdHash: 'pending'`.
- `lib/services/group_member_crypto.dart`: HMAC helper + raw device id (no `dart:io`; uses `defaultTargetPlatform`).
- `pubspec.yaml`: direct **`crypto`** dependency for HMAC-SHA256.
- `settingsPage.dart`: **Gawa** `SettingsHeader` + `SettingsContainerOpenPage` → `GroupsListPage` (before Tools & extras).
- `assets/translations/generated/en.json`: `gawa-*` strings for the new UI.

**Files touched:** `budget/lib/pages/groups/groupsListPage.dart` (new), `budget/lib/pages/groups/groupEditPage.dart` (new), `budget/lib/pages/groups/groupDetailPage.dart` (new), `budget/lib/services/group_member_crypto.dart` (new), `budget/lib/pages/settingsPage.dart`, `budget/pubspec.yaml`, `budget/pubspec.lock`, `budget/assets/translations/generated/en.json`, `agentshandoff/README.md`

**Follow-ups / next steps:**
- Wire **shared expense** creation UI to `shared_expenses` + `splits_json`; server/sync to resolve `pending` members by matching `device_id_hash`.
- Optional: edit/delete group, regenerate invite key, non-English `gawa-*` locale JSON.
- If Android `AndroidDeviceInfo.id` is too unstable across OEMs, switch to a persisted random id in `SharedPreferences` for hashing only.

---

### 2026-04-22 — Drift: shared expense / group tables (schema 48)

**Goal:** Add `Groups`, `GroupMembers`, `SharedExpenses`, and `SyncLogs` Drift tables (same patterns as `SmsRules` / `Categories`), register on `FinanceDatabase`, bump schema, migrate, document sync-sensitive backup exclusion.

**Done:**
- `budget/lib/database/tables.dart`: `schemaVersionGlobal` → **48**; new tables with UUID PKs, FKs (`group_members.group_id` → `groups.id`, `shared_expenses` → `groups` / `transactions` / `group_members`, `sync_logs.group_id` → `groups`), `group_key` / `color_hex` / `splits_json` / `device_id_hash` / `is_current_device` / `total_amount` / nullable `date_time_modified` where specified; `@DriftDatabase` list updated; **`from47To48`** migration creates all four tables.
- `budget/lib/database/schema_versions.dart`: extended **`migrationSteps`** / **`stepByStep`** with **`from47To48`** and **`case 47:`** (uses existing `Schema46` snapshot for the migrator — v47’s `sms_rules` is outside that snapshot but `createTable` steps are sufficient).
- `budget/lib/struct/syncClient.dart`: renamed in-memory **`SyncLog`** → **`CloudSyncLog`** to avoid clashing with Drift **`SyncLog`** row class from `SyncLogs` table.
- `budget/lib/database/platform/native.dart` & **`web.dart`**: comments on full-blob backup noting sync-sensitive tables should be stripped in any selective Google Drive / cross-user export.
- Ran **`dart run build_runner build --delete-conflicting-outputs`** (regenerated `tables.g.dart`).

**Files touched:** `budget/lib/database/tables.dart`, `budget/lib/database/tables.g.dart`, `budget/lib/database/schema_versions.dart`, `budget/lib/struct/syncClient.dart`, `budget/lib/database/platform/native.dart`, `budget/lib/database/platform/web.dart`, `agentshandoff/README.md`

**Follow-ups / next steps:**
- Implement DAOs / sync pipeline: insert `group_key` on group create, HMAC `device_id_hash`, parse `splits_json`, maintain `sync_logs.last_synced_at`.
- If strict schema validation is needed for v47→v48, regenerate a proper **Schema47** snapshot (e.g. drift schema tools) instead of reusing `Schema46` in `case 47`.
- Optional: rename `processSyncLogs` / variable `syncLogs` in Drive sync code to `processCloudSyncLogs` for clarity vs Drift `syncLogs` accessor.

---

### 2026-04-22 — Remove Cashew Pro / premium paywall

**Goal:** Delete in-app purchase paywall, premium popups, Pro UI, and `purchaseID`-style gates; keep underlying features unlocked for everyone.

**Done:**
- Removed dead `premiumPage.dart` integration: dropped `initializeStoreAndPurchases` from `navigationFramework.dart`, removed `purchasesStateKey` / `ProductsState` and the `settings.dart` refresh hook that called it.
- `budgetPage.dart`: past-budget date navigation no longer waits on a premium dismissal flag; removed init-time premium popup.
- `walletDetailsPage.dart`: all-spending history graph no longer wrapped in paywall widget; removed `allSpendingHistoryDismissedPremium` state.
- `selectColor.dart`: custom color control no longer uses `LockedFeature`.
- `settingsPage.dart`: removed `PremiumBanner` block from More actions.
- `defaultPreferences.dart`: removed `premiumPopup*` and `purchaseID` defaults (legacy keys in saved JSON are ignored if absent).
- `pubspec.yaml`: removed `in_app_purchase` dependency (`flutter pub get` updates lockfile).
- `showChangelog.dart`: reworded historical changelog lines that referenced premium / Cashew Pro (cosmetic).
- `en.json`: `developer-message-1` updated so English copy no longer mentions premium popups or locked features.

**Files touched:** `budget/lib/widgets/navigationFramework.dart`, `budget/lib/struct/settings.dart`, `budget/lib/pages/budgetPage.dart`, `budget/lib/pages/walletDetailsPage.dart`, `budget/lib/widgets/selectColor.dart`, `budget/lib/pages/settingsPage.dart`, `budget/lib/struct/defaultPreferences.dart`, `budget/pubspec.yaml`, `budget/pubspec.lock`, `budget/lib/widgets/showChangelog.dart`, `budget/assets/translations/generated/en.json`, `agentshandoff/README.md`

**Follow-ups / next steps:**
- Run `cd ios && pod install` (or Flutter iOS build) so `Podfile.lock` drops `in_app_purchase_storekit` if the stale entry causes confusion.
- Optional: refresh `developer-message-1` in non-English `assets/translations/generated/*.json` (they still describe the old premium-popup flow).
- `checkLockedFeatureIfInDemoMode` in `generatePreviewData.dart` is **preview demo** gating, not IAP; rename later only if the name is confusing.

---

### 2026-04-22 — Replace Telephony with native SMS MethodChannel

**Goal:** Remove broken `telephony` plugin; use `BroadcastReceiver` + `MethodChannel com.gawa.app/sms` and `MainActivity`-registered channel; keep Dart matching / drafts / notifications unchanged.

**Done:**
- Removed `telephony` from `pubspec.yaml` / lockfile.
- New `android/.../kotlin/com/example/budget/SmsReceiver.kt`: `SMS_RECEIVED`, PDU → sender + body, posts to main thread, invokes Flutter method `onSms` with `{address, body}` on `com.gawa.app/sms` (prefers `MainActivity.smsMethodChannel`, else messenger from cache `gawa_engine`).
- `MainActivity.kt`: caches engine in `FlutterEngineCache` (`ENGINE_ID`), registers `MethodChannel(SMS_CHANNEL)` as `smsMethodChannel`, keeps `smsBinaryMessenger`; clears both in `onDestroy`.
- `AndroidManifest.xml`: receiver `com.budget.tracker_app.SmsReceiver` (`.SmsReceiver`) replaces telephony’s `IncomingSmsReceiver`.
- `sms_service.dart`: dropped telephony + background isolate DB open; `MethodChannel.setMethodCallHandler` for `onSms` → `ingestSms(database, …)`; permissions unchanged.

**Files touched:**
- `budget/pubspec.yaml`, `budget/pubspec.lock`
- `budget/android/app/src/main/AndroidManifest.xml`
- `budget/android/app/src/main/kotlin/com/example/budget/MainActivity.kt`
- `budget/android/app/src/main/kotlin/com/example/budget/SmsReceiver.kt` (new)
- `budget/lib/services/sms_service.dart`
- `agentshandoff/README.md`

**Follow-ups / next steps:**
- If SMS must be processed when the Flutter engine is not alive, persist pending intents (e.g. `SharedPreferences`) and flush on next `configureFlutterEngine`.
- Optional: move Kotlin files under `kotlin/com/budget/tracker_app/` to match package path conventions.

---

### 2026-04-22 — SMS ingestion service (Android)

**Goal:** Add `telephony` + `permission_handler`, manifest SMS receiver, `SmsService` to match active `SmsRule`s and create draft transactions + local notifications; init from `main.dart`.

**Done:**
- `pubspec.yaml`: `telephony`, `permission_handler`.
- `AndroidManifest.xml`: `RECEIVE_SMS`, `READ_SMS`, `READ_PHONE_STATE`; `com.shounakmulay.telephony.sms.IncomingSmsReceiver` for `SMS_RECEIVED` (per telephony docs).
- `lib/services/sms_service.dart`: after settings, requests notification + SMS + phone permissions, `Telephony.listenIncomingSms` (foreground + background top-level `smsTelephonyBackgroundHandler`); loads active rules; sender match (substring / digit overlap); regex `firstMatch`; amount from named groups (`amount`, `value`, … then any parsable group); dedupe in-memory + recent `[sms_draft]` rows; inserts draft via `TransactionsCompanion.insert` (not `createOrUpdateTransaction` to stay safe in background isolates without `appStateSettings`); note prefix `[sms_draft]\n` + full body truncated to `NOTE_LIMIT`; category = first main category matching rule income/expense (non-`0`); wallet = first by `order`; `showSmsDraftNotification` with body `[senderName]: [amount] RWF — tap to review`, payload `openTransaction?transactionPk=…` (existing `runNotificationPayLoads` path).
- `initializeNotifications.dart`: `ensureFlutterLocalNotificationsInitialized()` extracted; `showSmsDraftNotification` + Android channel `smsDrafts`.
- `main.dart`: `await SmsService.instance.initializeAfterSettingsReady()` after `initializeSettings()` (notifications already initialized earlier).

**Files touched:**
- `budget/pubspec.yaml`
- `budget/android/app/src/main/AndroidManifest.xml`
- `budget/lib/services/sms_service.dart` (new)
- `budget/lib/struct/initializeNotifications.dart`
- `budget/lib/main.dart`
- `agentshandoff/README.md`

**Follow-ups / next steps:**
- **telephony** is discontinued on pub.dev — evaluate `another_telephony` or fork if maintenance matters.
- iOS: no SMS API; keep Android-only guards.
- Optional: dedicated “SMS draft” category in DB + rule UI field for `categoryFk`; richer amount parsing; `READ_SMS` consent UX copy.
- If duplicate DB connections from background isolate cause issues on some devices, narrow to `listenInBackground: false` or serialize SMS handling through a single isolate.

---

### 2026-04-22 — SMS rules UI (edit + list)

**Goal:** SMS rule editor with live regex preview, list page with toggles/delete/FAB, Drift persistence; match existing app patterns.

**Done:**
- Added `budget/lib/pages/smsRules/smsRuleEditPage.dart`: sender, regex, sample `TextInput`s; live preview (invalid regex / no match in error color; named groups in green; message when match has no named groups); `SettingsContainerDropdown` for income vs expense (`transactionType` stored as `"income"` / `"expense"`); save inserts `SmsRulesCompanion.insert` with `captureMapJson` = JSON of matched named groups (or `{}`).
- Added `budget/lib/pages/smsRules/smsRulesListPage.dart`: `StreamBuilder` on `database.smsRules` ordered by `dateCreated` desc; row shows sender + type; `SettingsContainerSwitch` for `isActive`; delete via `openDeletePopup`; FAB → `SmsRuleEditPage`.
- Settings: **Tools & extras** → **SMS Rules** (`SettingsContainerOpenPage` → `SmsRulesListPage`).
- English strings in `budget/assets/translations/generated/en.json` (`sms-*` keys).

**Files touched:**
- `budget/lib/pages/smsRules/smsRuleEditPage.dart` (new)
- `budget/lib/pages/smsRules/smsRulesListPage.dart` (new)
- `budget/lib/pages/settingsPage.dart`
- `budget/assets/translations/generated/en.json`
- `agentshandoff/README.md`

**Follow-ups / next steps:**
- Wire SMS ingestion: read device SMS, filter by `senderName`, apply active rules, map `captureMapJson` keys into draft transactions + notification (per product roadmap).
- Optional: rule **edit** flow (reuse edit page with existing `SmsRule`), duplicate other locales for `sms-*` keys if you maintain non-English JSON.
- Repo has no `lib/pages/editCategoryPage.dart`; UI was aligned with `addCategoryPage.dart` / `editCategoriesPage.dart` (`PageFramework`, `TextInput`, `SaveBottomButton`, `SettingsContainerDropdown`, `AnimateFABDelayed` + `AddFAB`).

---

### 2026-04-22 — Agent handoff folder + gitignore

**Goal:** Add a local-only handoff doc for agents; ignore it in git.

**Done:**
- Added `agentshandoff/README.md` with usage instructions and a session log template.
- Root `.gitignore` now includes `/agentshandoff/` so handoff notes stay out of commits.

**Files touched:**
- `agentshandoff/README.md`
- `.gitignore`

**Follow-ups / not done:**
- None for this task.

---

### Template — copy below the line when starting a new entry

```
### YYYY-MM-DD — short title

**Goal:** …

**Done:**
- …

**Files touched:** (optional)
- `path/to/file`

**Follow-ups / not done:**
- …

**Commands / notes:** (optional)
- e.g. `flutter pub run build_runner build` after Drift changes
```

---

_(No entries yet — add the first session block above this line.)_
