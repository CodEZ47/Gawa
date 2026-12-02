import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/groups/groupDetailPage.dart';
import 'package:budget/services/firestore_sync_service.dart';
import 'package:budget/services/group_member_crypto.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/saveBottomButton.dart';
import 'package:budget/widgets/globalSnackbar.dart';
import 'package:budget/widgets/openSnackbar.dart';
import 'package:budget/widgets/textInput.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' hide TextInput;

/// Joins an existing Gawa group using the invite [Group.groupKey] (Firestore doc id).
class JoinGroupPage extends StatefulWidget {
  const JoinGroupPage({super.key});

  @override
  State<JoinGroupPage> createState() => _JoinGroupPageState();
}

class _JoinGroupPageState extends State<JoinGroupPage> {
  final TextEditingController _inviteKeyController = TextEditingController();
  final TextEditingController _yourNameController = TextEditingController();

  static final RegExp _uuidLike = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  static const String _defaultJoinedColorHex = '#5C6BC0';

  @override
  void dispose() {
    _inviteKeyController.dispose();
    _yourNameController.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      _inviteKeyController.text.trim().isNotEmpty &&
      _yourNameController.text.trim().isNotEmpty;

  Future<void> _rollbackJoinRows(String groupRowId) async {
    await (database.delete(database.groupMembers)
          ..where((m) => m.groupId.equals(groupRowId)))
        .go();
    await (database.delete(database.sharedExpenses)
          ..where((s) => s.groupId.equals(groupRowId)))
        .go();
    await (database.delete(database.groups)
          ..where((g) => g.groupKey.equals(groupRowId)))
        .go();
  }

  Future<void> _join() async {
    final invite = _inviteKeyController.text.trim();
    final yourName = _yourNameController.text.trim();

    if (!_uuidLike.hasMatch(invite)) {
      openSnackbar(
        SnackbarMessage(
          title: "gawa-join-invalid-uuid".tr(),
          icon: appStateSettings["outlinedIcons"]
              ? Icons.warning_amber_outlined
              : Icons.warning_amber_rounded,
        ),
      );
      return;
    }

    final existing = await (database.select(database.groups)
          ..where((g) => g.groupKey.equals(invite)))
        .getSingleOrNull();
    if (existing != null) {
      openSnackbar(
        SnackbarMessage(
          title: "gawa-join-already-exists".tr(),
          icon: appStateSettings["outlinedIcons"]
              ? Icons.info_outline
              : Icons.info_rounded,
        ),
      );
      return;
    }

    await FirestoreSyncService.instance.initialize();
    if (!FirestoreSyncService.instance.isReady) {
      if (!mounted) return;
      openSnackbar(
        SnackbarMessage(
          title: "gawa-join-failed".tr(),
          description: "gawa-join-firebase-not-ready".tr(),
          icon: appStateSettings["outlinedIcons"]
              ? Icons.cloud_off_outlined
              : Icons.cloud_off_rounded,
        ),
      );
      return;
    }

    RemoteGroupJoinSnapshot remote;
    try {
      remote = await FirestoreSyncService.instance.fetchRemoteGroupForJoin(invite);
    } on FirebaseException catch (e, st) {
      debugPrint('[GawaSync] JoinGroupPage fetchRemote: $e\n$st');
      if (!mounted) return;
      openSnackbar(
        SnackbarMessage(
          title: "gawa-join-failed".tr(),
          description: e.code == 'permission-denied'
              ? "gawa-join-sync-permission-denied".tr()
              : e.message,
          icon: appStateSettings["outlinedIcons"]
              ? Icons.error_outline
              : Icons.error_rounded,
        ),
      );
      return;
    } catch (e, st) {
      debugPrint('JoinGroupPage fetchRemote: $e\n$st');
      if (!mounted) return;
      openSnackbar(
        SnackbarMessage(
          title: "gawa-join-failed".tr(),
          description: e.toString(),
          icon: appStateSettings["outlinedIcons"]
              ? Icons.error_outline
              : Icons.error_rounded,
        ),
      );
      return;
    }

    if (!remote.exists) {
      if (!mounted) return;
      openSnackbar(
        SnackbarMessage(
          title: "gawa-join-group-not-found".tr(),
          icon: appStateSettings["outlinedIcons"]
              ? Icons.search_off_outlined
              : Icons.search_off_rounded,
        ),
      );
      return;
    }

    if (remote.disabled) {
      if (!mounted) return;
      openSnackbar(
        SnackbarMessage(
          title: "gawa-join-disabled".tr(),
          icon: appStateSettings["outlinedIcons"]
              ? Icons.block_outlined
              : Icons.block_rounded,
        ),
      );
      return;
    }

    final name =
        (remote.name != null && remote.name!.trim().isNotEmpty)
            ? remote.name!.trim()
            : "gawa-join-placeholder-group-name".tr();
    final color = (remote.colorHex != null && remote.colorHex!.trim().isNotEmpty)
        ? remote.colorHex!.trim()
        : _defaultJoinedColorHex;

    try {
      await database.into(database.groups).insert(
            GroupsCompanion.insert(
              id: Value(invite),
              name: name,
              groupKey: Value(invite),
              colorHex: color,
            ),
          );

      final joinerMemberId = uuid.v4();
      final raw = await rawDeviceIdForGroupHash();
      final hash = hmacSha256HexForDevice(invite, raw);

      await database.into(database.groupMembers).insert(
            GroupMembersCompanion.insert(
              id: Value(joinerMemberId),
              groupId: invite,
              name: yourName,
              deviceIdHash: hash,
              isCurrentDevice: const Value(true),
            ),
          );

      await FirestoreSyncService.instance.pushMember(invite);
      await FirestoreSyncService.instance.pushAllGroupMembers(invite);

      final syncResult =
          await FirestoreSyncService.instance.syncGroupDownOnce(invite);
      debugPrint(
        '[GawaSync] join sync result ok=${syncResult.okToProceedAfterJoin} '
        'members=${syncResult.membersApplied} txs=${syncResult.transactionsApplied} '
        'exp=${syncResult.expensesApplied} errs=${syncResult.errors}',
      );

      if (!syncResult.okToProceedAfterJoin) {
        await _rollbackJoinRows(invite);
        if (!mounted) return;
        openSnackbar(
          SnackbarMessage(
            title: "gawa-join-sync-failed-title".tr(),
            description: syncResult.hasPermissionDenied
                ? "gawa-join-sync-permission-denied".tr()
                : "gawa-join-sync-failed-detail".tr(),
            icon: appStateSettings["outlinedIcons"]
                ? Icons.cloud_off_outlined
                : Icons.cloud_off_rounded,
          ),
        );
        return;
      }

      await FirestoreSyncService.instance.subscribeToGroup(invite);
      debugPrint(
        '[GawaSync] group joined groupKey=$invite members=${syncResult.membersApplied} '
        'txs=${syncResult.transactionsApplied} exp=${syncResult.expensesApplied}',
      );

      if (appStateSettings["savingHapticFeedback"] == true) {
        HapticFeedback.lightImpact();
      }
      if (!mounted) return;

      openSnackbar(
        SnackbarMessage(
          title: "gawa-join-success".tr(),
          icon: appStateSettings["outlinedIcons"]
              ? Icons.check_circle_outline
              : Icons.check_circle_rounded,
        ),
      );
      popRoute(context);
      pushRoute(
        context,
        GroupDetailPage(groupId: invite),
      );
    } catch (e, st) {
      debugPrint('JoinGroupPage: $e\n$st');
      try {
        await _rollbackJoinRows(invite);
      } catch (_) {}
      if (!mounted) return;
      openSnackbar(
        SnackbarMessage(
          title: "gawa-join-failed".tr(),
          description: e.toString(),
          icon: appStateSettings["outlinedIcons"]
              ? Icons.error_outline
              : Icons.error_rounded,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageFramework(
      horizontalPaddingConstrained: true,
      resizeToAvoidBottomInset: true,
      dragDownToDismiss: true,
      title: "gawa-join-group-title".tr(),
      onBackButton: () => popRoute(context),
      onDragDownToDismiss: () => popRoute(context),
      staticOverlay: Align(
        alignment: AlignmentDirectional.bottomCenter,
        child: SaveBottomButton(
          label: "gawa-join-button".tr(),
          onTap: _canSubmit ? _join : () {},
          disabled: !_canSubmit,
        ),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              TextFont(
                text: "gawa-join-group-intro-sync".tr(),
                fontSize: 14,
                textColor: getColor(context, "textLight"),
                maxLines: 8,
              ),
              const SizedBox(height: 20),
              TextInput(
                controller: _inviteKeyController,
                labelText: "gawa-join-invite-key-label".tr(),
                icon: appStateSettings["outlinedIcons"]
                    ? Icons.vpn_key_outlined
                    : Icons.vpn_key_rounded,
                onChanged: (_) => setState(() {}),
                padding: EdgeInsetsDirectional.zero,
              ),
              const SizedBox(height: 16),
              TextInput(
                controller: _yourNameController,
                labelText: "gawa-join-your-name-label".tr(),
                icon: appStateSettings["outlinedIcons"]
                    ? Icons.person_outlined
                    : Icons.person_rounded,
                onChanged: (_) => setState(() {}),
                padding: EdgeInsetsDirectional.zero,
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ],
    );
  }
}
