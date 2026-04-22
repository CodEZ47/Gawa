import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/groups/groupBalancePage.dart';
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

  String? _currentMemberId(List<GroupMember> members) {
    for (final m in members) {
      if (m.isCurrentDevice == true) return m.id;
    }
    return members.isEmpty ? null : members.first.id;
  }

  @override
  void initState() {
    super.initState();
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

  Future<void> _addThisDevice(Group group) async {
    final raw = await rawDeviceIdForGroupHash();
    final hash = hmacSha256HexForDevice(group.groupKey, raw);
    final label = await getDeviceInfo();

    final existing = await (database.select(database.groupMembers)
          ..where((t) => t.groupId.equals(widget.groupId))
          ..where((t) => t.deviceIdHash.equals(hash)))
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
      return;
    }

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
            groupId: widget.groupId,
            name: label,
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
  }

  Future<void> _openAddMemberByName() async {
    await openBottomSheet(
      context,
      PopupFramework(
        title: "gawa-add-member-manual-title".tr(),
        child: _ManualMemberForm(groupId: widget.groupId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageFramework(
      horizontalPaddingConstrained: true,
      dragDownToDismiss: true,
      dragDownToDismissEnabled: dragDownToDismissEnabled,
      title: "gawa-group-details".tr(),
      scrollToTopButton: true,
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
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 22,
                    vertical: 20,
                  ),
                  child: TextFont(
                    text: "gawa-group-not-found".tr(),
                    fontSize: 16,
                  ),
                ),
              );
            }
            final group = groups.first;
            return SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsetsDirectional.symmetric(horizontal: 22),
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
                  const SizedBox(height: 20),
                  Button(
                    label: "gawa-add-this-device".tr(),
                    onTap: () => _addThisDevice(group),
                  ),
                  const SizedBox(height: 10),
                  Button(
                    label: "gawa-add-member-manual".tr(),
                    onTap: _openAddMemberByName,
                  ),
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
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ManualMemberForm extends StatefulWidget {
  const _ManualMemberForm({required this.groupId});

  final String groupId;

  @override
  State<_ManualMemberForm> createState() => _ManualMemberFormState();
}

class _ManualMemberFormState extends State<_ManualMemberForm> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    await database.into(database.groupMembers).insert(
          GroupMembersCompanion.insert(
            groupId: widget.groupId,
            name: name,
            deviceIdHash: 'pending',
            isCurrentDevice: const Value(false),
          ),
        );
    if (mounted) {
      popRoute(context);
      openSnackbar(
        SnackbarMessage(
          title: "gawa-member-added".tr(),
          icon: appStateSettings["outlinedIcons"]
              ? Icons.person_add_outlined
              : Icons.person_add_rounded,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextInput(
            controller: _controller,
            labelText: "gawa-member-name".tr(),
            icon: appStateSettings["outlinedIcons"]
                ? Icons.badge_outlined
                : Icons.badge_rounded,
            onChanged: (_) => setState(() {}),
            padding: EdgeInsetsDirectional.zero,
          ),
          const SizedBox(height: 16),
          Button(
            label: "add".tr(),
            onTap: _submit,
            disabled: _controller.text.trim().isEmpty,
          ),
        ],
      ),
    );
  }
}
