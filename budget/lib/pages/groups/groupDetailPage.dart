import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/groups/groupBalancePage.dart';
import 'package:budget/pages/groups/groups_layout.dart';
import 'package:budget/services/firestore_sync_service.dart';
import 'package:budget/services/group_balance_logic.dart';
import 'package:budget/services/group_member_crypto.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/framework/popupFramework.dart';
import 'package:budget/widgets/globalSnackbar.dart';
import 'package:budget/widgets/openBottomSheet.dart';
import 'package:budget/widgets/openSnackbar.dart';
import 'package:budget/widgets/settingsContainers.dart';
import 'package:budget/widgets/tappable.dart';
import 'package:budget/widgets/textInput.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class GroupDetailPage extends StatefulWidget {
  const GroupDetailPage({
    super.key,
    required this.groupId,
    this.highlightInviteKey = false,
  });

  final String groupId;
  final bool highlightInviteKey;

  @override
  State<GroupDetailPage> createState() => _GroupDetailPageState();
}

class _GroupDetailPageState extends State<GroupDetailPage> {
  bool dragDownToDismissEnabled = true;
  String? _myDeviceHmacForGroup;

  String? _currentMemberId(List<GroupMember> members) {
    for (final m in members) {
      if (m.isCurrentDevice == true) return m.id;
    }
    return members.isEmpty ? null : members.first.id;
  }

  @override
  void initState() {
    super.initState();
    _primeDeviceHmac();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final g = await (database.select(database.groups)
            ..where((t) => t.id.equals(widget.groupId)))
          .getSingleOrNull();
      if (!mounted || g == null) return;
      await FirestoreSyncService.instance.initialize();
      if (!FirestoreSyncService.instance.isReady) {
        debugPrint(
          '[GawaSync] GroupDetailPage: skip subscribe (Firestore not ready) groupKey=${g.groupKey}',
        );
        return;
      }
      await FirestoreSyncService.instance.subscribeToGroup(g.groupKey);
      debugPrint(
        '[GawaSync] GroupDetailPage subscribed listeners groupKey=${g.groupKey} localId=${g.id}',
      );
      await _logGroupDetailDebugStats();
    });
    if (widget.highlightInviteKey) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        openSnackbar(
          SnackbarMessage(
            title: "gawa-invite-ready".tr(),
            description: "gawa-invite-ready-description".tr(),
            icon: appStateSettings["outlinedIcons"]
                ? Icons.vpn_key_outlined
                : Icons.vpn_key_rounded,
          ),
        );
      });
    }
  }

  Future<void> _logGroupDetailDebugStats() async {
    final g = await (database.select(database.groups)
          ..where((t) => t.id.equals(widget.groupId)))
        .getSingleOrNull();
    if (g == null || !mounted) return;
    final mems = await (database.select(database.groupMembers)
          ..where((m) => m.groupId.equals(widget.groupId)))
        .get();
    final rawExp = await (database.select(database.sharedExpenses)
          ..where((s) => s.groupId.equals(widget.groupId)))
        .get();
    final distinctTx = rawExp.map((e) => e.transactionId).toSet();
    var withLocalTx = 0;
    for (final pk in distinctTx) {
      if (await database.tryGetTransactionFromPk(pk) != null) {
        withLocalTx++;
      }
    }
    debugPrint(
      '[GawaSync] GroupDetailPage debug localGroup.id=${g.id} groupKey=${g.groupKey} '
      'localMembers=${mems.length} rawSharedExpenses=${rawExp.length} '
      'distinctTxInExpenses=${distinctTx.length} withLocalTransactionRow=$withLocalTx',
    );
  }

  Future<void> _primeDeviceHmac() async {
    final g = await (database.select(database.groups)
          ..where((t) => t.id.equals(widget.groupId)))
        .getSingleOrNull();
    if (!mounted || g == null) return;
    final raw = await rawDeviceIdForGroupHash();
    if (!mounted) return;
    final h = hmacSha256HexForDevice(g.groupKey, raw);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _myDeviceHmacForGroup = h;
      });
    });
  }

  Future<void> _manualCloudSync() async {
    final g = await (database.select(database.groups)
          ..where((t) => t.id.equals(widget.groupId)))
        .getSingleOrNull();
    if (!mounted || g == null) return;
    await FirestoreSyncService.instance.initialize();
    if (!FirestoreSyncService.instance.isReady) {
      openSnackbar(
        SnackbarMessage(
          title: "gawa-join-firebase-not-ready".tr(),
          icon: appStateSettings["outlinedIcons"]
              ? Icons.cloud_off_outlined
              : Icons.cloud_off_rounded,
        ),
      );
      return;
    }
    final r = await FirestoreSyncService.instance.syncGroupDownOnce(g.groupKey);
    if (!mounted) return;
    await _logGroupDetailDebugStats();
    openSnackbar(
      SnackbarMessage(
        title: "gawa-sync-now-result".tr(
          namedArgs: {
            'm': '${r.membersApplied}',
            't': '${r.transactionsApplied}',
            'e': '${r.expensesApplied}',
          },
        ),
        description:
            r.errors.isEmpty ? null : r.errors.take(3).join('\n'),
        icon: appStateSettings["outlinedIcons"]
            ? Icons.sync_outlined
            : Icons.sync_rounded,
      ),
    );
    setState(() {});
  }

  String _trDisableReason(String? code) {
    switch (code) {
      case 'not-settled':
        return 'gawa-disable-group-not-settled'.tr();
      case 'not-owner':
        return 'gawa-disable-group-not-owner'.tr();
      case 'firebase-offline':
        return 'gawa-disable-group-offline'.tr();
      case 'already-disabled':
        return 'gawa-disable-group-already'.tr();
      default:
        return 'gawa-disable-group-error'.tr();
    }
  }

  Future<void> _confirmAndDisableGroup(Group group) async {
    final members = await (database.select(database.groupMembers)
          ..where((t) => t.groupId.equals(widget.groupId)))
        .get();
    final expenses =
        await database.getSharedExpensesForGroupId(widget.groupId);
    if (!GroupBalanceLogic.isGroupFullySettledForSoftDisable(
      members: members,
      groupExpenses: expenses,
    )) {
      if (!mounted) return;
      openSnackbar(
        SnackbarMessage(
          title: 'gawa-disable-group-not-settled'.tr(),
          icon: appStateSettings['outlinedIcons']
              ? Icons.info_outline
              : Icons.info_rounded,
        ),
      );
      return;
    }

    final ok = await openBottomSheet(
      context,
      PopupFramework(
        title: 'gawa-disable-group-title'.tr(),
        subtitle: 'gawa-disable-group-body'.tr(),
        child: Row(
          children: [
            Expanded(
              child: Button(
                label: 'cancel'.tr(),
                color: Theme.of(context).colorScheme.secondaryContainer,
                textColor:
                    Theme.of(context).colorScheme.onSecondaryContainer,
                onTap: () => popRoute(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Button(
                label: 'gawa-disable-group-confirm'.tr(),
                color: Theme.of(context).colorScheme.errorContainer,
                textColor: Theme.of(context).colorScheme.onErrorContainer,
                onTap: () => popRoute(context, true),
              ),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;

    final err =
        await FirestoreSyncService.instance.trySoftDisableGroupForOwner(
      group.groupKey,
    );
    if (!mounted) return;
    if (err != null) {
      openSnackbar(
        SnackbarMessage(
          title: _trDisableReason(err),
          icon: appStateSettings['outlinedIcons']
              ? Icons.warning_amber_outlined
              : Icons.warning_amber_rounded,
        ),
      );
    } else {
      openSnackbar(
        SnackbarMessage(
          title: 'gawa-disable-group-success'.tr(),
          icon: appStateSettings['outlinedIcons']
              ? Icons.check_circle_outline
              : Icons.check_circle_rounded,
        ),
      );
    }
  }

  Future<String?> _promptYourNameInGroup() async {
    final r = await openBottomSheet(
      context,
      popupWithKeyboard: true,
      PopupFramework(
        title: "gawa-add-device-name-title".tr(),
        subtitle: "gawa-add-device-name-subtitle".tr(),
        child: const _AddDeviceNameSheet(),
      ),
    );
    final t = r is String ? r.trim() : null;
    if (t == null || t.isEmpty) return null;
    return t;
  }

  Future<void> _addThisDevice(Group group) async {
    await FirestoreSyncService.instance.initialize();
    if (FirestoreSyncService.instance.isReady) {
      await FirestoreSyncService.instance.reconcileCurrentDeviceMemberFlag(
        localRowId: widget.groupId,
        groupKey: group.groupKey,
      );
    }

    final raw = await rawDeviceIdForGroupHash();
    final hash = hmacSha256HexForDevice(group.groupKey, raw);

    // This device is already in the group iff it is flagged current — never
    // match another member by deviceIdHash alone (avoids conflating people).
    final existing = await (database.select(database.groupMembers)
          ..where((t) => t.groupId.equals(widget.groupId))
          ..where((t) => t.isCurrentDevice.equals(true)))
        .getSingleOrNull();

    final members = await (database.select(database.groupMembers)
          ..where((t) => t.groupId.equals(widget.groupId)))
        .get();

    if (existing != null) {
      for (final m in members) {
        await (database.update(database.groupMembers)
              ..where((t) => t.id.equals(m.id)))
            .write(
          GroupMembersCompanion(
            isCurrentDevice: Value(m.id == existing.id),
          ),
        );
      }
      if (mounted) {
        openSnackbar(
          SnackbarMessage(
            title: "gawa-device-updated".tr(),
            icon: appStateSettings["outlinedIcons"]
                ? Icons.phone_android_outlined
                : Icons.phone_android_rounded,
          ),
        );
      }
      await FirestoreSyncService.instance.pushMember(group.groupKey);
      await FirestoreSyncService.instance.pushAllGroupMembers(group.groupKey);
      await FirestoreSyncService.instance
          .pushAllGroupExpensesAndTransactions(group.groupKey);
      return;
    }

    final displayName = await _promptYourNameInGroup();
    if (!mounted || displayName == null) return;

    for (final m in members) {
      await (database.update(database.groupMembers)
            ..where((t) => t.id.equals(m.id)))
          .write(
        GroupMembersCompanion(
          isCurrentDevice: Value(false),
        ),
      );
    }
    await database.into(database.groupMembers).insert(
          GroupMembersCompanion.insert(
            id: Value(uuid.v4()),
            groupId: widget.groupId,
            name: displayName,
            deviceIdHash: hash,
            isCurrentDevice: const Value(true),
          ),
        );
    if (mounted) {
      openSnackbar(
        SnackbarMessage(
          title: "gawa-device-added".tr(),
          icon: appStateSettings["outlinedIcons"]
              ? Icons.phone_android_outlined
              : Icons.phone_android_rounded,
        ),
      );
    }
    await FirestoreSyncService.instance.pushMember(group.groupKey);
    await FirestoreSyncService.instance.pushAllGroupMembers(group.groupKey);
    await FirestoreSyncService.instance
        .pushAllGroupExpensesAndTransactions(group.groupKey);
  }

  @override
  Widget build(BuildContext context) {
    return PageFramework(
      horizontalPaddingConstrained: true,
      getExtraHorizontalPadding: (_) => 13,
      dragDownToDismiss: true,
      dragDownToDismissEnabled: dragDownToDismissEnabled,
      title: "gawa-group-details".tr(),
      scrollToTopButton: true,
      actions: [
        IconButton(
          tooltip: "gawa-sync-now".tr(),
          icon: Icon(
            appStateSettings["outlinedIcons"]
                ? Icons.sync_outlined
                : Icons.sync_rounded,
          ),
          onPressed: _manualCloudSync,
        ),
      ],
      slivers: [
        StreamBuilder<List<Group>>(
          stream: (database.select(database.groups)
                ..where((t) => t.id.equals(widget.groupId)))
              .watch(),
          builder: (context, groupSnap) {
            final groups = groupSnap.data ?? [];
            if (groups.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: GawaGroupsLayout.emptyStatePadding,
                  child: TextFont(
                    text: "gawa-group-not-found".tr(),
                    fontSize: 16,
                  ),
                ),
              );
            }
            final group = groups.first;
            return SliverToBoxAdapter(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    TextFont(
                      text: group.name,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    const SizedBox(height: 12),
                    if (group.disabledAt != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(bottom: 12),
                        child: TextFont(
                          text: 'gawa-group-disabled-banner'.tr(),
                          fontSize: 13,
                          textColor: getColor(context, 'textLight'),
                          maxLines: 6,
                        ),
                      ),
                    StreamBuilder<List<SharedExpense>>(
                    stream: database.watchSharedExpensesForGroupId(
                        widget.groupId),
                    builder: (context, eSnap) {
                      return StreamBuilder<List<GroupMember>>(
                        stream: (database.select(database.groupMembers)
                              ..where((t) => t.groupId.equals(widget.groupId)))
                            .watch(),
                        builder: (context, mSnap) {
                          final expenses = eSnap.data ?? [];
                          final members = mSnap.data ?? [];
                          final meId = _currentMemberId(members);
                          if (meId == null) {
                            return const SizedBox.shrink();
                          }
                          final owed = GroupBalanceLogic.reimbursableOwedToMe(
                            me: meId,
                            membersInGroup: members,
                            groupExpenses: expenses,
                          );
                          final owe = GroupBalanceLogic.totalYouOweOthers(
                            me: meId,
                            membersInGroup: members,
                            groupExpenses: expenses,
                          );
                          final wallets =
                              Provider.of<AllWallets>(context, listen: false);
                          final walletPk =
                              appStateSettings["selectedWalletPk"] as String? ??
                                  '';
                          String money(double v) => convertToMoney(
                                wallets,
                                v,
                                currencyKey: wallets
                                    .indexedByPk[walletPk]?.currency,
                                decimals:
                                    wallets.indexedByPk[walletPk]?.decimals,
                              );

                          Color accent;
                          String summary;
                          if (owed > GroupBalanceLogic.eps) {
                            accent = getColor(context, "incomeAmount");
                            summary = "gawa-detail-balance-you-are-owed".tr(
                              namedArgs: {'amount': money(owed)},
                            );
                          } else if (owe > GroupBalanceLogic.eps) {
                            accent = getColor(context, "expenseAmount");
                            summary = "gawa-detail-balance-you-owe".tr(
                              namedArgs: {'amount': money(owe)},
                            );
                          } else {
                            accent = getColor(context, "textLight");
                            summary = "gawa-detail-balance-all-settled".tr();
                          }

                          return Padding(
                            padding: const EdgeInsetsDirectional.only(bottom: 16),
                            child: Tappable(
                              onTap: () => pushRoute(
                                context,
                                GroupBalancePage(groupId: widget.groupId),
                              ),
                              borderRadius: 12,
                              color: getColor(context, "lightDarkAccentHeavyLight"),
                              child: Padding(
                                padding: const EdgeInsetsDirectional.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      appStateSettings["outlinedIcons"]
                                          ? Icons.account_balance_wallet_outlined
                                          : Icons.account_balance_wallet_rounded,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary,
                                      size: 26,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          TextFont(
                                            text: summary,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            textColor: accent,
                                            maxLines: 3,
                                          ),
                                          const SizedBox(height: 4),
                                          TextFont(
                                            text: "gawa-detail-balance-tap"
                                                .tr(),
                                            fontSize: 12,
                                            textColor: getColor(
                                                context, "textLight"),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      appStateSettings["outlinedIcons"]
                                          ? Icons.chevron_right_outlined
                                          : Icons.chevron_right_rounded,
                                      color: getColor(context, "textLight"),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  if (group.disabledAt == null) ...[
                    TextFont(
                      text: "gawa-invite-key-label".tr(),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    const SizedBox(height: 6),
                    Tappable(
                      onTap: () => copyToClipboard(
                        group.groupKey,
                        customSnackbarDescription:
                            "gawa-invite-key-copied".tr(),
                      ),
                      color: getColor(context, "lightDarkAccentHeavyLight"),
                      borderRadius: 12,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextFont(
                                text: group.groupKey,
                                fontSize: 14,
                                letterSpacing: 0.3,
                                maxLines: 4,
                              ),
                            ),
                            Icon(
                              appStateSettings["outlinedIcons"]
                                  ? Icons.copy_outlined
                                  : Icons.copy_rounded,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Button(
                      label: "gawa-share-invite-button".tr(),
                      icon: appStateSettings["outlinedIcons"]
                          ? Icons.share_outlined
                          : Icons.share_rounded,
                      onTap: () async {
                        await Share.share(
                          "gawa-share-invite-text".tr(
                            namedArgs: {'groupKey': group.groupKey},
                          ),
                        );
                      },
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      textColor:
                          Theme.of(context).colorScheme.onSecondaryContainer,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF2E7D32),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFont(
                            text: "gawa-firestore-sync-status".tr(),
                            fontSize: 13,
                            textColor: getColor(context, "textLight"),
                            maxLines: 2,
                          ),
                        ),
                      ],
                    ),
                    if (_myDeviceHmacForGroup != null &&
                        (group.ownerDeviceIdHash ?? '') ==
                            _myDeviceHmacForGroup) ...[
                      const SizedBox(height: 12),
                      Button(
                        label: 'gawa-disable-group-button'.tr(),
                        color: Theme.of(context).colorScheme.errorContainer,
                        textColor:
                            Theme.of(context).colorScheme.onErrorContainer,
                        onTap: () => _confirmAndDisableGroup(group),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Button(
                      label: "gawa-add-this-device".tr(),
                      onTap: () => _addThisDevice(group),
                    ),
                  ],
                  const SizedBox(height: 24),
                  TextFont(
                    text: "gawa-members-header".tr(),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  const SizedBox(height: 8),
                  StreamBuilder<List<GroupMember>>(
                    stream: (database.select(database.groupMembers)
                          ..where((t) => t.groupId.equals(widget.groupId))
                          ..orderBy([(t) => OrderingTerm.asc(t.dateJoined)]))
                        .watch(),
                    builder: (context, memSnap) {
                      final members = memSnap.data ?? [];
                      if (members.isEmpty) {
                        return TextFont(
                          text: "gawa-members-empty".tr(),
                          fontSize: 14,
                          textColor: getColor(context, "textLight"),
                        );
                      }
                      return Column(
                        children: members.map((m) {
                          return Padding(
                            padding: const EdgeInsetsDirectional.only(
                              bottom: 8,
                            ),
                            child: SettingsContainer(
                              title: m.name,
                              description: m.isCurrentDevice
                                  ? "gawa-member-this-device".tr()
                                  : (m.deviceIdHash == 'pending'
                                      ? "gawa-member-pending-sync".tr()
                                      : null),
                              icon: appStateSettings["outlinedIcons"]
                                  ? Icons.person_outlined
                                  : Icons.person_rounded,
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Uses [ValueListenableBuilder] so the confirm button updates without
/// [setState] on every keystroke. The sheet owns the controller so it is not
/// disposed while the route is still tearing down.
class _AddDeviceNameSheet extends StatefulWidget {
  const _AddDeviceNameSheet();

  @override
  State<_AddDeviceNameSheet> createState() => _AddDeviceNameSheetState();
}

class _AddDeviceNameSheetState extends State<_AddDeviceNameSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextInput(
          controller: _controller,
          labelText: "gawa-add-device-name-label".tr(),
          icon: appStateSettings["outlinedIcons"]
              ? Icons.badge_outlined
              : Icons.badge_rounded,
          padding: EdgeInsetsDirectional.zero,
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) {
            final ok = value.text.trim().isNotEmpty;
            return Row(
              children: [
                Expanded(
                  child: Button(
                    label: "cancel".tr(),
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    textColor:
                        Theme.of(context).colorScheme.onSecondaryContainer,
                    onTap: () => popRoute(context),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Button(
                    label: "confirm".tr(),
                    onTap: ok
                        ? () {
                            popRoute(context, value.text.trim());
                          }
                        : () {},
                    disabled: !ok,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
