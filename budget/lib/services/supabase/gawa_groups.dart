// Wires group sync to the app: starts when someone is signed in, syncs when
// the app comes back to the foreground, and clears the group cache on
// sign-out (docs/supabase-design.md §3.5, §8.2).

import 'dart:async';

import 'package:budget/database/tables.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/linked_transaction_index.dart';
import 'package:budget/services/shared_ledger_service.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/services/supabase/auth_service.dart';
import 'package:budget/services/supabase/cloud_sync_service.dart';
import 'package:budget/services/supabase/supabase_client_gateway.dart';
import 'package:flutter/widgets.dart';

class GawaGroups with WidgetsBindingObserver {
  GawaGroups._(this.sync, this.repository);

  static GawaGroups? _instance;

  /// Null until [start] ran (accounts configured and the database open).
  static GawaGroups? get instance => _instance;

  final CloudSyncService sync;
  final GroupsRepository repository;

  /// Called once at startup, after the database is open. Safe without config:
  /// nothing happens until someone signs in.
  static void start(FinanceDatabase db) {
    if (_instance != null) return;
    final GawaAuthService auth = GawaAuthService.instance;
    final CloudSyncService sync = CloudSyncService(db, SupabaseClientGateway());
    final GroupsRepository repository = GroupsRepository(db, sync,
        ledger: SharedLedgerService(db,
            // No wallet in the group's currency: the selected wallet (§9.3).
            walletFor: (_) =>
                appStateSettings["selectedWalletPk"]?.toString()));
    sync.afterSync.add(repository.ledger.reconcile);
    LinkedTransactionIndex.instance.start(db);
    final GawaGroups groups = GawaGroups._(sync, repository);
    _instance = groups;
    WidgetsBinding.instance.addObserver(groups);
    auth.onSignedOut.add(sync.signOutCleanup);
    auth.state.addListener(groups._onAuthChanged);
    groups._onAuthChanged();
  }

  void _onAuthChanged() {
    if (GawaAuthService.instance.state.value.isSignedIn) {
      unawaited(sync.sync());
    } else {
      unawaited(sync.stop());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        GawaAuthService.instance.state.value.isSignedIn) {
      unawaited(sync.sync());
    }
  }
}
