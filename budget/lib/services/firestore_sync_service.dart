import 'dart:async';

import 'package:budget/database/tables.dart';
import 'package:budget/services/group_balance_logic.dart';
import 'package:budget/services/group_member_crypto.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:drift/drift.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firestore group document snapshot for [FirestoreSyncService.fetchRemoteGroupForJoin].
class RemoteGroupJoinSnapshot {
  const RemoteGroupJoinSnapshot({
    required this.exists,
    this.name,
    this.colorHex,
    this.disabled = false,
  });

  final bool exists;
  final String? name;
  final String? colorHex;
  final bool disabled;
}

/// Outcome of [FirestoreSyncService.syncGroupDownOnce] (one-shot pull after join).
class GroupSyncDownResult {
  const GroupSyncDownResult({
    required this.remoteGroupDocumentExists,
    required this.membersApplied,
    required this.transactionsApplied,
    required this.expensesApplied,
    required this.errors,
  });

  final bool remoteGroupDocumentExists;
  final int membersApplied;
  final int transactionsApplied;
  final int expensesApplied;
  final List<String> errors;

  bool get hasPermissionDenied =>
      errors.any((e) => e.toLowerCase().contains('permission-denied'));

  /// Join navigation should only proceed when the group exists remotely and no rule blocked reads.
  bool get okToProceedAfterJoin =>
      remoteGroupDocumentExists && !hasPermissionDenied;
}

/// Real-time mirror of local group data to Cloud Firestore, and applies remote
/// updates into SQLite.
class FirestoreSyncService {
  FirestoreSyncService._();
  static final FirestoreSyncService instance = FirestoreSyncService._();

  final Map<String, List<StreamSubscription<dynamic>>> _subscriptions = {};
  final Map<String, StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>>
      _metaSubscriptions = {};
  bool _initialized = false;
  Timer? _periodicPullTimer;

  static const Duration _periodicPullInterval = Duration(seconds: 45);

  /// Firebase app is loaded and anonymous sign-in succeeded.
  bool get isReady => _initialized && _firebaseReady;

  bool get _firebaseReady {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> initialize() async {
    if (_initialized) return;
    if (!_firebaseReady) {
      debugPrint('[GawaSync] initialize skipped: Firebase.apps empty');
      return;
    }
    try {
      final cred = await FirebaseAuth.instance.signInAnonymously();
      debugPrint(
        '[GawaSync] Firebase initialized for Firestore; anonymous uid=${cred.user?.uid}',
      );
    } catch (e, st) {
      debugPrint('[GawaSync] Firebase Auth signInAnonymously failed: $e\n$st');
      return;
    }
    _initialized = true;
  }

  /// Reads `/groups/{groupKey}` before creating any local join rows.
  Future<RemoteGroupJoinSnapshot> fetchRemoteGroupForJoin(String groupKey) async {
    if (!isReady) {
      throw StateError('Firestore not ready (Firebase or auth failed)');
    }
    debugPrint('[GawaSync] fetchRemoteGroupForJoin start path=groups/$groupKey');
    final ref = FirebaseFirestore.instance.collection('groups').doc(groupKey);
    try {
      final snap = await ref.get();
      if (!snap.exists || snap.data() == null) {
        debugPrint('[GawaSync] fetchRemoteGroupForJoin: document missing');
        return const RemoteGroupJoinSnapshot(exists: false, disabled: false);
      }
      final d = snap.data()!;
      final disabled = d['disabledAt'] != null;
      debugPrint(
        '[GawaSync] fetchRemoteGroupForJoin ok name=${d['name']} disabled=$disabled',
      );
      return RemoteGroupJoinSnapshot(
        exists: true,
        name: d['name'] as String?,
        colorHex: d['colorHex'] as String?,
        disabled: disabled,
      );
    } on FirebaseException catch (e, st) {
      debugPrint(
        '[GawaSync] fetchRemoteGroupForJoin FirebaseException path=groups/$groupKey code=${e.code} message=${e.message}\n$st',
      );
      rethrow;
    }
  }

  /// Deletes mirrored group expense + transaction docs when the local split is removed.
  Future<void> deleteGroupLinkedRemoteIfExists(String transactionPk) async {
    if (!isReady) return;
    SharedExpense? se;
    try {
      se = await database.getSharedExpenseForTransactionPk(transactionPk);
    } catch (e, st) {
      debugPrint('[GawaSync] deleteGroupLinkedRemote lookup expense: $e\n$st');
      return;
    }
    final row = se;
    if (row == null) return;
    final g = await (database.select(database.groups)
          ..where((x) => x.id.equals(row.groupId)))
        .getSingleOrNull();
    if (g == null) return;
    final groupKey = g.groupKey;
    final base = FirebaseFirestore.instance.collection('groups').doc(groupKey);
    try {
      await base.collection('transactions').doc(transactionPk).delete();
      debugPrint(
        '[GawaSync] pushed delete groups/$groupKey/transactions/$transactionPk',
      );
    } on FirebaseException catch (e, st) {
      debugPrint(
        '[GawaSync] delete transaction FirebaseException path=groups/$groupKey/transactions/$transactionPk code=${e.code} message=${e.message}\n$st',
      );
    }
    try {
      await base.collection('expenses').doc(row.id).delete();
      debugPrint(
        '[GawaSync] pushed delete groups/$groupKey/expenses/${row.id}',
      );
    } on FirebaseException catch (e, st) {
      debugPrint(
        '[GawaSync] delete expense FirebaseException path=groups/$groupKey/expenses/${row.id} code=${e.code} message=${e.message}\n$st',
      );
    }
  }

  void _cancelGroupDataListeners(String groupKey) {
    final list = _subscriptions.remove(groupKey);
    if (list == null) return;
    for (final s in list) {
      s.cancel();
    }
  }

  void _cancelGroupMetadataListener(String groupKey) {
    _metaSubscriptions.remove(groupKey)?.cancel();
  }

  void dispose() {
    _periodicPullTimer?.cancel();
    _periodicPullTimer = null;
    for (final key in _subscriptions.keys.toList()) {
      _cancelGroupDataListeners(key);
    }
    for (final key in _metaSubscriptions.keys.toList()) {
      _cancelGroupMetadataListener(key);
    }
  }

  /// Retries [initialize] + [subscribeToAllLocalGroups] until auth works or attempts exhausted.
  Future<void> ensureSubscriptionsForLocalGroups({int maxAttempts = 10}) async {
    for (var i = 0; i < maxAttempts; i++) {
      if (!_firebaseReady) {
        debugPrint(
          '[GawaSync] ensureSubscriptions attempt ${i + 1}/$maxAttempts: Firebase.apps empty, waiting…',
        );
        await Future<void>.delayed(Duration(milliseconds: 350 * (i + 1)));
        continue;
      }
      await initialize();
      if (isReady) {
        await subscribeToAllLocalGroups();
        debugPrint(
          '[GawaSync] ensureSubscriptionsForLocalGroups completed (attempt ${i + 1})',
        );
        return;
      }
      debugPrint(
        '[GawaSync] ensureSubscriptions attempt ${i + 1}/$maxAttempts: auth not ready, retrying…',
      );
      await Future<void>.delayed(Duration(milliseconds: 350 * (i + 1)));
    }
    debugPrint(
      '[GawaSync] ensureSubscriptionsForLocalGroups exhausted ($maxAttempts attempts)',
    );
  }

  void _ensurePeriodicPullStarted() {
    if (_periodicPullTimer != null) return;
    if (!isReady) return;
    _periodicPullTimer = Timer.periodic(_periodicPullInterval, (_) async {
      if (!isReady) return;
      final keys = _subscriptions.keys.toList();
      if (keys.isEmpty) return;
      debugPrint(
        '[GawaSync] periodic pull tick groups=${keys.length}',
      );
      for (final groupKey in keys) {
        try {
          await syncGroupDownOnce(groupKey);
        } catch (e, st) {
          debugPrint('[GawaSync] periodic syncGroupDownOnce $groupKey: $e\n$st');
        }
      }
    });
    debugPrint(
      '[GawaSync] periodic pull timer started (${_periodicPullInterval.inSeconds}s)',
    );
  }

  /// Some Firestore SDK emissions use empty [QuerySnapshot.docChanges] while [QuerySnapshot.docs]
  /// is populated (initial snapshot / cache). Always merge real documents into Drift.
  Iterable<DocumentSnapshot<Map<String, dynamic>>> _docsToProcess(
    QuerySnapshot<Map<String, dynamic>> snap,
    String label,
  ) {
    if (snap.docChanges.isNotEmpty) {
      final out = snap.docChanges
          .where((c) => c.type != DocumentChangeType.removed)
          .map((c) => c.doc)
          .toList();
      debugPrint(
        '[GawaSync] $label snapshot docChanges=${snap.docChanges.length} '
        'toProcess=${out.length} fromCache=${snap.metadata.isFromCache}',
      );
      return out;
    }
    if (snap.docs.isNotEmpty) {
      debugPrint(
        '[GawaSync] $label snapshot docChanges EMPTY, merging all docs=${snap.docs.length} '
        'fromCache=${snap.metadata.isFromCache}',
      );
      return snap.docs;
    }
    debugPrint(
      '[GawaSync] $label snapshot empty (0 docs) fromCache=${snap.metadata.isFromCache}',
    );
    return const [];
  }

  Future<void> _refetchAndMergeAllExpenses(
    String groupKey,
    String localGroupRowId,
  ) async {
    if (!isReady) return;
    try {
      final qs = await FirebaseFirestore.instance
          .collection('groups')
          .doc(groupKey)
          .collection('expenses')
          .get();
      debugPrint(
        '[GawaSync] refetch expenses after tx/member activity count=${qs.docs.length}',
      );
      for (final doc in qs.docs) {
        await _mergeExpenseDocument(doc, groupKey, localGroupRowId);
      }
    } catch (e, st) {
      debugPrint('[GawaSync] refetch expenses failed: $e\n$st');
    }
  }

  Future<void> pushGroup(String groupKey) async {
    if (!isReady) return;
    final g = await (database.select(database.groups)
          ..where((x) => x.groupKey.equals(groupKey)))
        .getSingleOrNull();
    if (g == null) return;
    final payload = <String, dynamic>{
      'name': g.name,
      'colorHex': g.colorHex,
      'createdAt': Timestamp.fromDate(g.dateCreated),
    };
    if (g.ownerDeviceIdHash != null && g.ownerDeviceIdHash!.isNotEmpty) {
      payload['ownerDeviceIdHash'] = g.ownerDeviceIdHash;
    }
    if (g.disabledAt != null) {
      payload['disabledAt'] = Timestamp.fromDate(g.disabledAt!);
    }
    try {
      await FirebaseFirestore.instance
          .collection('groups')
          .doc(groupKey)
          .set(payload, SetOptions(merge: true));
      debugPrint('[GawaSync] pushGroup ok path=groups/$groupKey name=${g.name}');
    } on FirebaseException catch (e, st) {
      debugPrint(
        '[GawaSync] pushGroup FirebaseException path=groups/$groupKey code=${e.code} message=${e.message}\n$st',
      );
    }
  }

  /// Owner-only: marks the group disabled locally and in Firestore when fully settled.
  /// Returns `null` on success, or a short machine reason for the UI to map to strings.
  Future<String?> trySoftDisableGroupForOwner(String groupKey) async {
    final g = await (database.select(database.groups)
          ..where((x) => x.groupKey.equals(groupKey)))
        .getSingleOrNull();
    if (g == null) return 'no-group';
    if (g.disabledAt != null) return 'already-disabled';
    final okOwner = await deviceMatchesGroupOwner(
      groupKey: groupKey,
      ownerDeviceIdHash: g.ownerDeviceIdHash,
    );
    if (!okOwner) return 'not-owner';
    final members = await (database.select(database.groupMembers)
          ..where((m) => m.groupId.equals(g.id)))
        .get();
    final expenses = await database.getSharedExpensesForGroupId(g.id);
    if (!GroupBalanceLogic.isGroupFullySettledForSoftDisable(
      members: members,
      groupExpenses: expenses,
    )) {
      return 'not-settled';
    }
    final now = DateTime.now();
    await (database.update(database.groups)..where((x) => x.id.equals(g.id)))
        .write(
      GroupsCompanion(
        disabledAt: Value(now),
        dateTimeModified: Value(now),
      ),
    );
    if (isReady) {
      await pushGroup(groupKey);
    }
    _cancelGroupDataListeners(groupKey);
    return null;
  }

  Future<void> _writeMemberDoc(String groupKey, GroupMember member) async {
    await FirebaseFirestore.instance
        .collection('groups')
        .doc(groupKey)
        .collection('members')
        .doc(member.id)
        .set(
      {
        'deviceIdHash': member.deviceIdHash,
        'name': member.name,
        'isCurrentDevice': false,
        'dateJoined': Timestamp.fromDate(member.dateJoined),
      },
      SetOptions(merge: true),
    );
  }

  /// Pushes **this device's** member row to Firestore.
  ///
  /// Selection is **only** [GroupMember.isCurrentDevice] for this group — never
  /// [deviceIdHash] equality (that caused cross-device member collapse).
  Future<void> pushMember(String groupKey) async {
    if (!isReady) return;
    final group = await (database.select(database.groups)
          ..where((g) => g.groupKey.equals(groupKey)))
        .getSingleOrNull();
    if (group == null || group.disabledAt != null) return;
    final member = await (database.select(database.groupMembers)
          ..where(
            (m) =>
                m.groupId.equals(group.id) & m.isCurrentDevice.equals(true),
          ))
        .getSingleOrNull();
    if (member == null) {
      debugPrint(
        '[GawaSync] pushMember: no isCurrentDevice member for groupKey=$groupKey',
      );
      return;
    }
    await _writeMemberDoc(groupKey, member);
  }

  Future<void> pushAllGroupMembers(String groupKey) async {
    if (!isReady) return;
    final group = await (database.select(database.groups)
          ..where((g) => g.groupKey.equals(groupKey)))
        .getSingleOrNull();
    if (group == null || group.disabledAt != null) return;
    final members = await (database.select(database.groupMembers)
          ..where((m) => m.groupId.equals(group.id)))
        .get();
    for (final m in members) {
      await _writeMemberDoc(groupKey, m);
    }
  }

  /// Pushes every [SharedExpense] for the group and each linked [Transaction].
  Future<void> pushAllGroupExpensesAndTransactions(String groupKey) async {
    if (!isReady) return;
    final group = await (database.select(database.groups)
          ..where((g) => g.groupKey.equals(groupKey)))
        .getSingleOrNull();
    if (group == null || group.disabledAt != null) return;
    final expenses = await database.getSharedExpensesForGroupId(group.id);
    for (final e in expenses) {
      await pushExpense(groupKey, e);
      final tx = await database.tryGetTransactionFromPk(e.transactionId);
      if (tx != null) {
        await pushTransactionForGroup(groupKey, tx);
      }
    }
  }

  Future<void> pushTransactionForGroup(String groupKey, Transaction t) async {
    if (!isReady) return;
    final gr = await (database.select(database.groups)
          ..where((g) => g.groupKey.equals(groupKey)))
        .getSingleOrNull();
    if (gr?.disabledAt != null) return;
    final m = Map<String, dynamic>.from(t.toJson());
    _transactionJsonDatesToFirestore(m);
    try {
      await FirebaseFirestore.instance
          .collection('groups')
          .doc(groupKey)
          .collection('transactions')
          .doc(t.transactionPk)
          .set(m, SetOptions(merge: true));
      debugPrint(
        '[GawaSync] pushed transaction groups/$groupKey/transactions/${t.transactionPk}',
      );
    } on FirebaseException catch (e, st) {
      debugPrint(
        '[GawaSync] pushTransaction FirebaseException path=groups/$groupKey/transactions/${t.transactionPk} code=${e.code} message=${e.message}\n$st',
      );
    }
  }

  void _transactionJsonDatesToFirestore(Map<String, dynamic> m) {
    const keys = <String>[
      'dateCreated',
      'dateTimeModified',
      'originalDateDue',
      'endDate',
      'sharedDateUpdated',
    ];
    for (final k in keys) {
      final v = m[k];
      if (v is String) {
        final d = DateTime.tryParse(v);
        if (d != null) m[k] = Timestamp.fromDate(d);
      } else if (v is DateTime) {
        m[k] = Timestamp.fromDate(v);
      }
    }
  }

  Map<String, dynamic> _transactionMapFromFirestore(Map<String, dynamic> raw) {
    final m = Map<String, dynamic>.from(raw);
    for (final entry in m.entries.toList()) {
      final v = entry.value;
      if (v is Timestamp) {
        m[entry.key] = v.toDate().toIso8601String();
      }
    }
    _coerceNumericFieldsForTransactionJson(m);
    return m;
  }

  /// Firestore may store [double] fields as [int]; Drift JSON expects doubles.
  void _coerceNumericFieldsForTransactionJson(Map<String, dynamic> m) {
    final a = m['amount'];
    if (a is num) m['amount'] = a.toDouble();
  }

  Future<void> pushExpense(String groupKey, SharedExpense expense) async {
    if (!isReady) return;
    final gr = await (database.select(database.groups)
          ..where((g) => g.groupKey.equals(groupKey)))
        .getSingleOrNull();
    if (gr?.disabledAt != null) return;
    final data = expense.toJson();
    data['dateCreated'] = Timestamp.fromDate(expense.dateCreated);
    data['dateTimeModified'] = expense.dateTimeModified != null
        ? Timestamp.fromDate(expense.dateTimeModified!)
        : null;
    try {
      await FirebaseFirestore.instance
          .collection('groups')
          .doc(groupKey)
          .collection('expenses')
          .doc(expense.id)
          .set(data, SetOptions(merge: true));
      debugPrint(
        '[GawaSync] pushed expense groups/$groupKey/expenses/${expense.id}',
      );
    } on FirebaseException catch (e, st) {
      debugPrint(
        '[GawaSync] pushExpense FirebaseException path=groups/$groupKey/expenses/${expense.id} code=${e.code} message=${e.message}\n$st',
      );
    }
  }

  /// Sets [GroupMember.isCurrentDevice] from local HMAC only (never from Firestore).
  Future<void> reconcileCurrentDeviceMemberFlag({
    required String localRowId,
    required String groupKey,
  }) async {
    late final String hash;
    try {
      final raw = await rawDeviceIdForGroupHash();
      hash = hmacSha256HexForDevice(groupKey, raw);
    } catch (e, st) {
      debugPrint('[GawaSync] reconcileCurrentDeviceMemberFlag hash error: $e\n$st');
      return;
    }
    final members = await (database.select(database.groupMembers)
          ..where((m) => m.groupId.equals(localRowId)))
        .get();
    final matchingHash =
        members.where((m) => m.deviceIdHash == hash).toList();
    if (matchingHash.length == 1) {
      final meId = matchingHash.first.id;
      for (final m in members) {
        final isMe = m.id == meId;
        if (m.isCurrentDevice != isMe) {
          await (database.update(database.groupMembers)
                ..where((x) => x.id.equals(m.id)))
              .write(GroupMembersCompanion(isCurrentDevice: Value(isMe)));
        }
      }
      debugPrint(
        '[GawaSync] reconcileCurrentDeviceMemberFlag groupKey=$groupKey members=${members.length} (by hash)',
      );
      return;
    }
    if (matchingHash.isEmpty) {
      final priorCurrent = members.where((m) => m.isCurrentDevice).toList();
      if (priorCurrent.length == 1) {
        final m = priorCurrent.first;
        await (database.update(database.groupMembers)
              ..where((x) => x.id.equals(m.id)))
            .write(
          GroupMembersCompanion(
            deviceIdHash: Value(hash),
            isCurrentDevice: const Value(true),
          ),
        );
        for (final o in members) {
          if (o.id != m.id && o.isCurrentDevice) {
            await (database.update(database.groupMembers)
                  ..where((x) => x.id.equals(o.id)))
                .write(
              const GroupMembersCompanion(
                isCurrentDevice: Value(false),
              ),
            );
          }
        }
        debugPrint(
          '[GawaSync] reconcileCurrentDeviceMemberFlag migrated deviceIdHash '
          'for current member id=${m.id} groupKey=$groupKey',
        );
        return;
      }
    }
    for (final m in members) {
      final isMe = m.deviceIdHash == hash;
      if (m.isCurrentDevice != isMe) {
        await (database.update(database.groupMembers)
              ..where((x) => x.id.equals(m.id)))
            .write(GroupMembersCompanion(isCurrentDevice: Value(isMe)));
      }
    }
    debugPrint(
      '[GawaSync] reconcileCurrentDeviceMemberFlag groupKey=$groupKey members=${members.length}',
    );
  }

  /// One-shot read of everything under [groupKey] (used right after joining).
  Future<GroupSyncDownResult> syncGroupDownOnce(String groupKey) async {
    final errors = <String>[];
    var membersFetched = 0;
    var transactionsMerged = 0;
    var expensesMerged = 0;
    var remoteGroupDocumentExists = false;

    if (!isReady) {
      debugPrint(
        '[GawaSync] syncGroupDownOnce aborted: not ready groupKey=$groupKey',
      );
      return GroupSyncDownResult(
        remoteGroupDocumentExists: false,
        membersApplied: 0,
        transactionsApplied: 0,
        expensesApplied: 0,
        errors: const ['firestore-not-ready'],
      );
    }

    final group = await (database.select(database.groups)
          ..where((g) => g.groupKey.equals(groupKey)))
        .getSingleOrNull();
    if (group == null) {
      debugPrint(
        '[GawaSync] syncGroupDownOnce: no local group row for groupKey=$groupKey',
      );
      return GroupSyncDownResult(
        remoteGroupDocumentExists: false,
        membersApplied: 0,
        transactionsApplied: 0,
        expensesApplied: 0,
        errors: const ['no-local-group'],
      );
    }

    final localRowId = group.id;
    final base = FirebaseFirestore.instance.collection('groups').doc(groupKey);
    debugPrint(
      '[GawaSync] syncGroupDownOnce START groupKey=$groupKey localRowId=$localRowId',
    );

    try {
      final gSnap = await base.get();
      if (gSnap.exists && gSnap.data() != null) {
        remoteGroupDocumentExists = true;
        await _applyGroupRootMap(
          gSnap.data()!,
          localRowId: localRowId,
          groupKey: groupKey,
        );
      }
    } on FirebaseException catch (e, st) {
      errors.add('permission-denied groups/$groupKey (${e.code})');
      debugPrint(
        '[GawaSync] sync group root FirebaseException groups/$groupKey code=${e.code}\n$st',
      );
    } catch (e, st) {
      errors.add('groups/$groupKey: $e');
      debugPrint('[GawaSync] sync group root error: $e\n$st');
    }

    const serverFirst = GetOptions(source: Source.server);
    final membersPath = 'groups/$groupKey/members';
    final transactionsPath = 'groups/$groupKey/transactions';
    final expensesPath = 'groups/$groupKey/expenses';
    debugPrint(
      '[GawaSync] syncGroupDownOnce Firestore paths members=$membersPath '
      'transactions=$transactionsPath expenses=$expensesPath',
    );

    try {
      final memberDocs = await base.collection('members').get(serverFirst);
      membersFetched = memberDocs.docs.length;
      debugPrint(
        '[GawaSync] GET $membersPath snapshot.docs.length=$membersFetched '
        'fromCache=${memberDocs.metadata.isFromCache}',
      );
      for (final doc in memberDocs.docs) {
        await _mergeMemberDocument(doc, localRowId);
      }
      var membersAfter = await (database.select(database.groupMembers)
            ..where((m) => m.groupId.equals(localRowId)))
          .get();
      final remoteUuidCount =
          memberDocs.docs.where((d) => _isUuid(d.id)).length;
      if (remoteUuidCount >= 2 &&
          membersAfter.length < memberDocs.docs.length) {
        debugPrint(
          '[GawaSync] member repair pass: remoteDocs=${memberDocs.docs.length} '
          'remoteUuid=$remoteUuidCount local=${membersAfter.length}',
        );
        for (final doc in memberDocs.docs) {
          await _mergeMemberDocument(doc, localRowId);
        }
        membersAfter = await (database.select(database.groupMembers)
              ..where((m) => m.groupId.equals(localRowId)))
            .get();
      }
      debugPrint(
        '[GawaSync] after member merge local group_members count=${membersAfter.length} '
        'names=${membersAfter.map((e) => e.name).join(", ")}',
      );
      final remoteUuidIds = memberDocs.docs
          .where((d) => _isUuid(d.id))
          .map((d) => d.id)
          .toSet();
      final localIds = membersAfter.map((m) => m.id).toSet();
      final matchedRemoteUuids =
          remoteUuidIds.where((id) => localIds.contains(id)).length;
      if (remoteUuidIds.isNotEmpty &&
          matchedRemoteUuids < remoteUuidIds.length) {
        final missing = remoteUuidIds.difference(localIds);
        debugPrint(
          '[GawaSync] MEMBER LOSS DETECTED groupKey=$groupKey '
          'remoteUuidDocs=${remoteUuidIds.length} matchedLocally=$matchedRemoteUuids '
          'localTotal=${membersAfter.length} missingDocIds=$missing',
        );
      }
    } on FirebaseException catch (e, st) {
      errors.add('permission-denied groups/$groupKey/members (${e.code})');
      debugPrint(
        '[GawaSync] members list FirebaseException code=${e.code}\n$st',
      );
    } catch (e, st) {
      errors.add('members: $e');
      debugPrint('[GawaSync] members list error: $e\n$st');
    }

    try {
      final txDocs = await base.collection('transactions').get(serverFirst);
      debugPrint(
        '[GawaSync] GET $transactionsPath snapshot.docs.length=${txDocs.docs.length} '
        'fromCache=${txDocs.metadata.isFromCache}',
      );
      for (final doc in txDocs.docs) {
        debugPrint('[GawaSync]   remote transaction docId=${doc.id}');
      }
      for (final doc in txDocs.docs) {
        final ok = await _mergeTransactionDocument(doc);
        if (ok) transactionsMerged++;
      }
      debugPrint(
        '[GawaSync] transactions merged=$transactionsMerged of ${txDocs.docs.length}',
      );
    } on FirebaseException catch (e, st) {
      errors.add('permission-denied groups/$groupKey/transactions (${e.code})');
      debugPrint(
        '[GawaSync] transactions list FirebaseException code=${e.code} path=groups/$groupKey/transactions\n$st',
      );
    } catch (e, st) {
      errors.add('transactions: $e');
      debugPrint('[GawaSync] transactions list error: $e\n$st');
    }

    try {
      var expDocs = await base.collection('expenses').get(serverFirst);
      debugPrint(
        '[GawaSync] GET $expensesPath snapshot.docs.length=${expDocs.docs.length} '
        'fromCache=${expDocs.metadata.isFromCache}',
      );
      for (final doc in expDocs.docs) {
        final d = doc.data();
        debugPrint(
          '[GawaSync]   remote expense docId=${doc.id} transactionId=${d['transactionId']} payerId=${d['payerId']}',
        );
      }
      for (final doc in expDocs.docs) {
        final ok = await _mergeExpenseDocument(doc, groupKey, localRowId);
        if (ok) expensesMerged++;
      }
      if (expensesMerged == 0 && expDocs.docs.isNotEmpty) {
        debugPrint(
          '[GawaSync] expense first pass merged=0 docs=${expDocs.docs.length} — retry after delay',
        );
        await Future<void>.delayed(const Duration(milliseconds: 120));
        for (final doc in expDocs.docs) {
          final ok = await _mergeExpenseDocument(doc, groupKey, localRowId);
          if (ok) expensesMerged++;
        }
      }
      debugPrint(
        '[GawaSync] expenses merged=$expensesMerged of ${expDocs.docs.length}',
      );
    } on FirebaseException catch (e, st) {
      errors.add('permission-denied groups/$groupKey/expenses (${e.code})');
      debugPrint(
        '[GawaSync] expenses list FirebaseException code=${e.code}\n$st',
      );
    } catch (e, st) {
      errors.add('expenses: $e');
      debugPrint('[GawaSync] expenses list error: $e\n$st');
    }

    await reconcileCurrentDeviceMemberFlag(
      localRowId: localRowId,
      groupKey: groupKey,
    );
    await pushMember(groupKey);

    final membersLocalCount = await (database.select(database.groupMembers)
          ..where((m) => m.groupId.equals(localRowId)))
        .get()
        .then((rows) => rows.length);

    final result = GroupSyncDownResult(
      remoteGroupDocumentExists: remoteGroupDocumentExists,
      membersApplied: membersLocalCount,
      transactionsApplied: transactionsMerged,
      expensesApplied: expensesMerged,
      errors: errors,
    );
    debugPrint(
      '[GawaSync] syncGroupDownOnce DONE groupKey=$groupKey remoteExists=$remoteGroupDocumentExists '
      'membersRemoteFetched=$membersFetched membersLocal=$membersLocalCount txs=$transactionsMerged exp=$expensesMerged errCount=${errors.length}',
    );
    return result;
  }

  Future<void> ensureGroupMetadataSubscription(String groupKey) async {
    if (!isReady) return;
    if (_metaSubscriptions.containsKey(groupKey)) return;

    final group = await (database.select(database.groups)
          ..where((g) => g.groupKey.equals(groupKey)))
        .getSingleOrNull();
    if (group == null) return;
    final localRowId = group.id;
    final base = FirebaseFirestore.instance.collection('groups').doc(groupKey);

    debugPrint(
      '[GawaSync] metadata listener ATTACHED path=groups/$groupKey localRowId=$localRowId',
    );
    _metaSubscriptions[groupKey] = base.snapshots().listen(
      (snap) {
        Future(() async {
          try {
            debugPrint(
              '[GawaSync] group root snapshot exists=${snap.exists} '
              'fromCache=${snap.metadata.isFromCache} groupKey=$groupKey',
            );
            await _mergeGroupRootSnapshot(snap, localRowId, groupKey);
          } catch (e, st) {
            debugPrint('[GawaSync] group doc merge $groupKey: $e\n$st');
          }
        });
      },
      onError: (e, st) {
        if (e is FirebaseException) {
          debugPrint(
            '[GawaSync] group doc stream permission path=groups/$groupKey code=${e.code} message=${e.message}\n$st',
          );
        } else {
          debugPrint('[GawaSync] group doc stream $groupKey: $e\n$st');
        }
      },
    );
  }

  Future<void> _mergeGroupRootSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snap,
    String localRowId,
    String groupKey,
  ) async {
    if (!snap.exists || snap.data() == null) return;
    await _applyGroupRootMap(
      snap.data()!,
      localRowId: localRowId,
      groupKey: groupKey,
    );
  }

  Future<void> _applyGroupRootMap(
    Map<String, dynamic> d, {
    required String localRowId,
    required String groupKey,
  }) async {
    final before = await (database.select(database.groups)
          ..where((x) => x.id.equals(localRowId)))
        .getSingleOrNull();
    if (before == null) return;
    final wasDisabled = before.disabledAt != null;

    final name = d['name'] as String?;
    final color = d['colorHex'] as String?;
    String? incomingOwner;
    if (d.containsKey('ownerDeviceIdHash')) {
      final oh = d['ownerDeviceIdHash'] as String?;
      incomingOwner = (oh == null || oh.isEmpty) ? null : oh;
    }
    DateTime? incomingDisabled;
    if (d.containsKey('disabledAt')) {
      final v = d['disabledAt'];
      incomingDisabled = v is Timestamp ? v.toDate() : null;
    }

    var needsWrite = false;
    if (name != null && name != before.name) needsWrite = true;
    if (color != null && color != before.colorHex) needsWrite = true;
    if (d.containsKey('ownerDeviceIdHash') &&
        incomingOwner != before.ownerDeviceIdHash) {
      needsWrite = true;
    }
    if (d.containsKey('disabledAt')) {
      final a = incomingDisabled?.millisecondsSinceEpoch;
      final b = before.disabledAt?.millisecondsSinceEpoch;
      if (a != b) needsWrite = true;
    }
    if (!needsWrite) return;

    Value<String?> ownerCompanion = const Value.absent();
    if (d.containsKey('ownerDeviceIdHash')) {
      ownerCompanion = Value(incomingOwner);
    }

    Value<DateTime?> disabledCompanion = const Value.absent();
    if (d.containsKey('disabledAt')) {
      disabledCompanion = Value(incomingDisabled);
    }

    await (database.update(database.groups)..where((x) => x.id.equals(localRowId)))
        .write(
      GroupsCompanion(
        name: name != null ? Value(name) : const Value.absent(),
        colorHex: color != null ? Value(color) : const Value.absent(),
        ownerDeviceIdHash: ownerCompanion,
        disabledAt: disabledCompanion,
      ),
    );

    final after = await (database.select(database.groups)
          ..where((x) => x.id.equals(localRowId)))
        .getSingleOrNull();
    final nowDisabled = after?.disabledAt != null;
    if (!wasDisabled && nowDisabled) {
      _cancelGroupDataListeners(groupKey);
    }
  }

  Future<void> subscribeToGroup(String groupKey) async {
    if (!isReady) {
      debugPrint('[GawaSync] subscribeToGroup skipped (not ready) groupKey=$groupKey');
      return;
    }
    debugPrint('[GawaSync] subscribeToGroup start groupKey=$groupKey');
    await ensureGroupMetadataSubscription(groupKey);
    _cancelGroupDataListeners(groupKey);

    final group = await (database.select(database.groups)
          ..where((g) => g.groupKey.equals(groupKey)))
        .getSingleOrNull();
    if (group == null) return;
    if (group.disabledAt != null) return;

    final localRowId = group.id;

    final base = FirebaseFirestore.instance.collection('groups').doc(groupKey);

    void logListenErr(String collection, Object e, StackTrace st) {
      if (e is FirebaseException) {
        debugPrint(
          '[GawaSync] stream permission path=groups/$groupKey/$collection code=${e.code} message=${e.message}\n$st',
        );
      } else {
        debugPrint('[GawaSync] stream error groups/$groupKey/$collection: $e\n$st');
      }
    }

    debugPrint(
      '[GawaSync] attaching listeners groupKey=$groupKey localRowId=$localRowId '
      '(root+members+transactions+expenses)',
    );

    final subT = base.collection('transactions').snapshots().listen(
      (snap) => _onTransactionsSnapshot(snap, groupKey, localRowId),
      onError: (e, st) => logListenErr('transactions', e, st),
    );

    final subM = base.collection('members').snapshots().listen(
      (snap) => _onMembersSnapshot(snap, groupKey, localRowId),
      onError: (e, st) => logListenErr('members', e, st),
    );

    final subE = base.collection('expenses').snapshots().listen(
      (snap) => _onExpensesSnapshot(snap, groupKey, localRowId),
      onError: (e, st) => logListenErr('expenses', e, st),
    );

    _subscriptions[groupKey] = [subT, subM, subE];

    await pushAllGroupMembers(groupKey);
    await pushAllGroupExpensesAndTransactions(groupKey);
    await reconcileCurrentDeviceMemberFlag(
      localRowId: localRowId,
      groupKey: groupKey,
    );
    _ensurePeriodicPullStarted();
    debugPrint(
      '[GawaSync] subscribeToGroup ready groupKey=$groupKey (3 subcollection streams active)',
    );
  }

  Future<void> subscribeToAllLocalGroups() async {
    if (!isReady) {
      debugPrint('[GawaSync] subscribeToAllLocalGroups skipped (auth not ready)');
      return;
    }
    final rows = await database.select(database.groups).get();
    for (final g in rows) {
      await ensureGroupMetadataSubscription(g.groupKey);
      if (g.disabledAt == null) {
        await subscribeToGroup(g.groupKey);
      }
    }
    _ensurePeriodicPullStarted();
    debugPrint(
      '[GawaSync] subscribeToAllLocalGroups finished count=${rows.length}',
    );
  }

  Future<void> _onTransactionsSnapshot(
    QuerySnapshot<Map<String, dynamic>> snap,
    String groupKey,
    String localGroupRowId,
  ) async {
    debugPrint(
      '[GawaSync] transactions listener groupKey=$groupKey docs=${snap.docs.length}',
    );
    var merged = 0;
    var skipped = 0;
    for (final doc in _docsToProcess(snap, 'transactions')) {
      final ok = await _mergeTransactionDocument(doc);
      if (ok) {
        merged++;
      } else {
        skipped++;
      }
    }
    debugPrint(
      '[GawaSync] transactions batch merged=$merged skipped=$skipped groupKey=$groupKey',
    );
    if (merged > 0) {
      await _refetchAndMergeAllExpenses(groupKey, localGroupRowId);
    }
  }

  Future<bool> _mergeTransactionDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) async {
    final raw = doc.data();
    if (raw == null) {
      debugPrint('[GawaSync] transaction merge skip doc=${doc.id} (null data)');
      return false;
    }
    try {
      final normalized = _transactionMapFromFirestore(raw);
      final pkRaw = normalized['transactionPk'];
      if (pkRaw is! String || pkRaw.trim().isEmpty) {
        debugPrint(
          '[GawaSync] transaction doc=${doc.id}: missing transactionPk, using doc.id',
        );
        normalized['transactionPk'] = doc.id;
      }
      final incoming = Transaction.fromJson(normalized);
      final existing =
          await database.tryGetTransactionFromPk(incoming.transactionPk);
      if (existing != null) {
        final incomingMod = incoming.dateTimeModified ?? incoming.dateCreated;
        final existingMod = existing.dateTimeModified ?? existing.dateCreated;
        if (incomingMod.isBefore(existingMod)) {
          debugPrint(
            '[GawaSync] transaction skip (local newer) pk=${incoming.transactionPk}',
          );
          return false;
        }
      }
      await database.upsertTransactionFromGroupSync(incoming);
      debugPrint(
        '[GawaSync] received transaction pk=${incoming.transactionPk} (doc ${doc.id})',
      );
      return true;
    } catch (e, st) {
      debugPrint('[GawaSync] transaction merge failed doc=${doc.id}: $e\n$st');
      return false;
    }
  }

  static bool _isUuid(String id) {
    return RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    ).hasMatch(id);
  }

  static final RegExp _legacyMemberHashDocId = RegExp(r'^[0-9a-fA-F]{64}$');

  static String _memberHashPreview(String? h) {
    if (h == null || h.isEmpty) return '(empty)';
    return h.length <= 8 ? h : h.substring(0, 8);
  }

  static String? _readWireHashField(Map<String, dynamic> data) {
    final v = data['deviceIdHash'];
    if (v is String) {
      final t = v.trim();
      return t.isEmpty ? null : t;
    }
    if (v != null) {
      final t = v.toString().trim();
      return t.isEmpty ? null : t;
    }
    return null;
  }

  /// Returns whether this remote document is represented locally after merge
  /// (insert, update, or already linked).
  ///
  /// **UUID Firestore doc ids:** identity is **only** `doc.id` (= local
  /// [GroupMember.id]). There is **no** `deviceIdHash` deduplication or merge —
  /// never compare or skip rows by hash for UUID paths.
  ///
  /// **Legacy** 64-hex doc ids may still link by `deviceIdHash` only in that branch.
  Future<bool> _mergeMemberDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
    String localGroupRowId,
  ) async {
    final docId = doc.id;
    final data = doc.data();
    void memberLog(String action, {String? reason, String? name}) {
      final n = name ?? (data?['name']?.toString());
      final rh = _readWireHashField(data ?? const {});
      final hp = _memberHashPreview(rh);
      debugPrint(
        '[GawaSync] member docId=$docId name=${n ?? "(null)"} deviceIdHash~$hp '
        'action=$action${reason != null ? " reason=$reason" : ""}',
      );
    }

    if (data == null) {
      debugPrint(
        '[GawaSync] member docId=$docId name=(null) deviceIdHash~(empty) '
        'action=skipped reason=null data',
      );
      return false;
    }

    final nameRaw = (data['name'] as String?)?.trim();
    final remoteHash = _readWireHashField(data) ?? '';
    final remoteDj = _readDateTime(data['dateJoined']);

    if (_isUuid(docId)) {
      final existing = await (database.select(database.groupMembers)
            ..where(
              (m) =>
                  m.id.equals(docId) & m.groupId.equals(localGroupRowId),
            ))
          .getSingleOrNull();

      if (existing != null) {
        final nameChanged =
            nameRaw != null && nameRaw.isNotEmpty && nameRaw != existing.name;
        final hashChanged = existing.deviceIdHash != remoteHash;
        final djChanged =
            remoteDj != null && existing.dateJoined != remoteDj;
        if (nameChanged || hashChanged || djChanged) {
          await (database.update(database.groupMembers)
                ..where(
                  (m) =>
                      m.id.equals(docId) & m.groupId.equals(localGroupRowId),
                ))
              .write(
            GroupMembersCompanion(
              name: nameChanged ? Value(nameRaw) : const Value.absent(),
              deviceIdHash:
                  hashChanged ? Value(remoteHash) : const Value.absent(),
              dateJoined:
                  djChanged ? Value(remoteDj) : const Value.absent(),
            ),
          );
          memberLog('updated', name: nameRaw);
        } else {
          memberLog('skipped', reason: 'no field changes', name: nameRaw);
        }
        return true;
      }

      if (nameRaw == null || nameRaw.isEmpty) {
        memberLog('skipped', reason: 'missing name (insert)', name: nameRaw);
        return false;
      }

      final dj = remoteDj ?? DateTime.now();
      await database.into(database.groupMembers).insert(
            GroupMembersCompanion.insert(
              id: Value(docId),
              groupId: localGroupRowId,
              name: nameRaw,
              deviceIdHash: remoteHash,
              isCurrentDevice: const Value(false),
              dateJoined: Value(dj),
            ),
          );
      memberLog('inserted', name: nameRaw);
      return true;
    }

    if (!_legacyMemberHashDocId.hasMatch(docId)) {
      memberLog('skipped', reason: 'not UUID and not legacy 64-hex doc id');
      return false;
    }

    if (nameRaw == null || nameRaw.isEmpty) {
      memberLog('skipped', reason: 'missing name');
      return false;
    }

    final hit = await (database.select(database.groupMembers)
          ..where(
            (m) =>
                m.groupId.equals(localGroupRowId) & m.deviceIdHash.equals(docId),
          ))
        .getSingleOrNull();
    if (hit != null) {
      memberLog(
        'skipped',
        reason: 'legacy hash already linked localId=${hit.id}',
        name: nameRaw,
      );
      return true;
    }

    final dj = remoteDj ?? DateTime.now();
    await database.into(database.groupMembers).insert(
          GroupMembersCompanion.insert(
            groupId: localGroupRowId,
            name: nameRaw,
            deviceIdHash: docId,
            isCurrentDevice: const Value(false),
            dateJoined: Value(dj),
          ),
        );
    memberLog('inserted', reason: 'legacy-hash doc id', name: nameRaw);
    return true;
  }

  Future<void> _onMembersSnapshot(
    QuerySnapshot<Map<String, dynamic>> snap,
    String groupKey,
    String localGroupRowId,
  ) async {
    debugPrint(
      '[GawaSync] members listener groupKey=$groupKey docs=${snap.docs.length}',
    );
    var processed = 0;
    for (final doc in _docsToProcess(snap, 'members')) {
      await _mergeMemberDocument(doc, localGroupRowId);
      processed++;
    }
    debugPrint(
      '[GawaSync] members batch processed=$processed groupKey=$groupKey',
    );
    if (processed > 0) {
      await reconcileCurrentDeviceMemberFlag(
        localRowId: localGroupRowId,
        groupKey: groupKey,
      );
      await pushMember(groupKey);
      await _refetchAndMergeAllExpenses(groupKey, localGroupRowId);
    }
  }

  Future<bool> _mergeExpenseDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
    String groupKey,
    String localGroupRowId,
  ) async {
    final raw = doc.data();
    if (raw == null) return false;

    final normalized = _expenseMapFromFirestore(raw, doc.id, groupKey);
    SharedExpense incoming;
    try {
      incoming = SharedExpense.fromJson(normalized);
    } catch (e, st) {
      debugPrint('[GawaSync] expense decode ${doc.id}: $e\n$st');
      return false;
    }

    Transaction? tx =
        await database.tryGetTransactionFromPk(incoming.transactionId);
    for (var i = 0; i < 15 && tx == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 40));
      tx = await database.tryGetTransactionFromPk(incoming.transactionId);
    }
    if (tx == null) {
      debugPrint(
        '[GawaSync] expense ${doc.id}: missing transaction ${incoming.transactionId}',
      );
      return false;
    }

    final payer = await (database.select(database.groupMembers)
          ..where(
            (m) =>
                m.id.equals(incoming.payerId) &
                m.groupId.equals(localGroupRowId),
          ))
        .getSingleOrNull();
    if (payer == null) {
      debugPrint(
        '[GawaSync] expense ${doc.id}: skip missing payerId=${incoming.payerId} '
        'for groupId=$localGroupRowId (wrong group or not merged yet)',
      );
      return false;
    }

    final incomingForLocal = incoming.copyWith(groupId: localGroupRowId);

    final existing = await (database.select(database.sharedExpenses)
          ..where((s) => s.id.equals(incomingForLocal.id)))
        .getSingleOrNull();

    if (existing == null) {
      try {
        await database.into(database.sharedExpenses).insert(incomingForLocal);
        debugPrint(
          '[GawaSync] received expense id=${incomingForLocal.id} tx=${incomingForLocal.transactionId}',
        );
        return true;
      } catch (e, st) {
        debugPrint('[GawaSync] expense insert ${doc.id}: $e\n$st');
        return false;
      }
    } else {
      final incMod =
          incomingForLocal.dateTimeModified ?? incomingForLocal.dateCreated;
      final locMod = existing.dateTimeModified ?? existing.dateCreated;
      if (incMod.isAfter(locMod)) {
        await (database.update(database.sharedExpenses)
              ..where((s) => s.id.equals(incomingForLocal.id)))
            .write(
          SharedExpensesCompanion(
            splitsJson: Value(incomingForLocal.splitsJson),
            totalAmount: Value(incomingForLocal.totalAmount),
            payerId: Value(incomingForLocal.payerId),
            transactionId: Value(incomingForLocal.transactionId),
            dateTimeModified: Value(incomingForLocal.dateTimeModified ?? incMod),
          ),
        );
        debugPrint('[GawaSync] updated expense id=${incomingForLocal.id}');
        return true;
      }
      debugPrint(
        '[GawaSync] expense skip (local newer) id=${incomingForLocal.id} '
        'localMod=$locMod remoteMod=$incMod',
      );
    }
    return false;
  }

  Future<void> _onExpensesSnapshot(
    QuerySnapshot<Map<String, dynamic>> snap,
    String groupKey,
    String localGroupRowId,
  ) async {
    debugPrint(
      '[GawaSync] expenses listener groupKey=$groupKey docs=${snap.docs.length}',
    );
    var merged = 0;
    var failed = 0;
    for (final doc in _docsToProcess(snap, 'expenses')) {
      final ok =
          await _mergeExpenseDocument(doc, groupKey, localGroupRowId);
      if (ok) {
        merged++;
      } else {
        failed++;
      }
    }
    debugPrint(
      '[GawaSync] expenses batch merged=$merged skippedOrFailed=$failed groupKey=$groupKey',
    );
  }

  Map<String, dynamic> _expenseMapFromFirestore(
    Map<String, dynamic> raw,
    String docId,
    String groupKey,
  ) {
    final m = Map<String, dynamic>.from(raw);
    m['id'] = docId;
    m['groupId'] = groupKey;
    m['transactionId'] = raw['transactionId']?.toString() ?? '';
    m['payerId'] = raw['payerId']?.toString() ?? '';
    m['splitsJson'] = raw['splitsJson']?.toString() ?? '[]';
    final ta = raw['totalAmount'];
    if (ta is int) {
      m['totalAmount'] = ta.toDouble();
    } else if (ta is double) {
      m['totalAmount'] = ta;
    } else if (ta is num) {
      m['totalAmount'] = ta.toDouble();
    } else {
      m['totalAmount'] = 0.0;
    }
    m['dateCreated'] = (_readDateTime(raw['dateCreated']) ?? DateTime.now())
        .toIso8601String();
    final dm = _readDateTime(raw['dateTimeModified']);
    m['dateTimeModified'] = dm?.toIso8601String();
    return m;
  }

  DateTime? _readDateTime(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v);
    return null;
  }
}
