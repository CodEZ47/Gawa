// Members (§4.4, §5.4, §7): who's in, placeholders for people not on Gawa
// yet, invites, roles, removal and leaving (blocked until the balance is 0,
// with ways to clear it), archiving.

import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/pages/cloud_groups/inviteSheet.dart';
import 'package:budget/pages/cloud_groups/settleUpSheet.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/settle_rules.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/framework/popupFramework.dart';
import 'package:budget/widgets/openBottomSheet.dart';
import 'package:budget/widgets/tappable.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class GroupMembersPage extends StatelessWidget {
  const GroupMembersPage({super.key, required this.groupId});
  final String groupId;

  @override
  Widget build(BuildContext context) {
    final GroupsRepository? repo = groupsRepo;
    if (repo == null) return const SizedBox.shrink();
    return StreamBuilder<GroupView?>(
      stream: repo.watchGroup(groupId),
      builder: (context, snapshot) {
        final GroupView? v = snapshot.data;
        return PageFramework(
          title: "cg-members".tr(),
          dragDownToDismiss: true,
          horizontalPaddingConstrained: true,
          getExtraHorizontalPadding: (_) => 13,
          listWidgets: v == null ? const [] : _content(context, v),
        );
      },
    );
  }

  List<Widget> _content(BuildContext context, GroupView v) {
    final bool canInvite =
        v.canWrite && (v.isAdmin || v.group.membersCanInvite);
    final active = v.members.where((m) => m.status == 'active').toList()
      ..sort((a, b) {
        if (a.id == v.myId) return -1;
        if (b.id == v.myId) return 1;
        return a.displayName
            .toLowerCase()
            .compareTo(b.displayName.toLowerCase());
      });
    final former = v.members.where((m) => m.status != 'active').toList();
    return [
      if (v.canWrite) ...[
        Row(children: [
          if (canInvite)
            Expanded(
              child: Button(
                label: "cg-invite".tr(),
                icon: icon(Icons.person_add_rounded, Icons.person_add_outlined),
                onTap: () => openInviteSheet(context, view: v),
              ),
            ),
          if (canInvite) const SizedBox(width: 10),
          Expanded(
            child: Button(
              label: "cg-add-placeholder".tr(),
              color: Theme.of(context).colorScheme.secondaryContainer,
              textColor: Theme.of(context).colorScheme.onSecondaryContainer,
              onTap: () async {
                final String? name = await askText(context,
                    title: "cg-add-placeholder".tr(),
                    hint: "cg-placeholder-hint".tr());
                if (name != null) {
                  await runLocal(
                      () => groupsRepo!.addPlaceholder(v.group.id, name));
                }
              },
            ),
          ),
        ]),
        Padding(
          padding: const EdgeInsets.only(top: 8, left: 4, right: 4),
          child: TextFont(
            text: "cg-placeholder-explainer".tr(),
            fontSize: 13,
            maxLines: 4,
            textColor: getColor(context, "textLight"),
          ),
        ),
      ],
      SectionTitle(
          "cg-members-count".tr(namedArgs: {"count": "${active.length}"})),
      for (final m in active) _MemberRow(view: v, member: m),
      if (former.isNotEmpty) ...[
        SectionTitle("cg-former-members".tr()),
        for (final m in former) _MemberRow(view: v, member: m),
      ],
      const SizedBox(height: 24),
      if (v.group.myStatus == 'active' && v.group.archivedAt == null)
        Button(
          label: "cg-leave-group".tr(),
          color: Theme.of(context).colorScheme.errorContainer,
          textColor: Theme.of(context).colorScheme.onErrorContainer,
          onTap: () => _leave(context, v),
        ),
      if (v.isAdmin && v.group.myStatus == 'active') ...[
        const SizedBox(height: 10),
        Button(
          label: v.group.archivedAt == null
              ? "cg-archive-group".tr()
              : "cg-unarchive-group".tr(),
          color: Theme.of(context).colorScheme.secondaryContainer,
          textColor: Theme.of(context).colorScheme.onSecondaryContainer,
          onTap: () => _archive(context, v),
        ),
      ],
      const SizedBox(height: 40),
    ];
  }

  Future<void> _leave(BuildContext context, GroupView v) async {
    final String me = v.myId!;
    if (!canLeaveWithBalance(v, me)) {
      await _balanceBlocked(context, v, me, leaving: true);
      return;
    }
    if (v.group.myRole == 'owner' &&
        v.members.any(
            (m) => m.id != me && m.status == 'active' && m.userId != null)) {
      showMessage("cg-hand-over-first".tr());
      return;
    }
    final bool yes = await confirm(context,
        title: "cg-leave-question".tr(namedArgs: {"group": v.group.name}),
        description: "cg-leave-description".tr(),
        yes: "cg-leave-group".tr());
    if (!yes || !context.mounted) return;
    await runOnline(context, () => groupsRepo!.leaveGroup(v.group.id));
  }

  Future<void> _archive(BuildContext context, GroupView v) async {
    final bool archiving = v.group.archivedAt == null;
    final bool yes = await confirm(context,
        title: archiving
            ? "cg-archive-question".tr()
            : "cg-unarchive-question".tr(),
        description: archiving ? "cg-archive-description".tr() : null,
        yes: archiving ? "cg-archive-group".tr() : "cg-unarchive-group".tr());
    if (!yes || !context.mounted) return;
    await runOnline(
        context, () => groupsRepo!.setArchived(v.group.id, archiving));
  }
}

/// Leaving or removal with a balance: explain, offer settle up / forgive.
Future<void> _balanceBlocked(BuildContext context, GroupView v, String memberId,
    {required bool leaving}) async {
  final int net = v.nets[memberId] ?? 0;
  final String amount = money(net.abs(), v.group.currency);
  final String name = memberName(v, memberId);
  await openBottomSheet(
    context,
    PopupFramework(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFont(
            text: leaving
                ? "cg-settle-before-leaving".tr()
                : "cg-settle-before-removing".tr(namedArgs: {"name": name}),
            fontSize: 20,
            fontWeight: FontWeight.bold,
            maxLines: 3,
          ),
          const SizedBox(height: 8),
          TextFont(
            text: net > 0
                ? "cg-balance-is-owed"
                    .tr(namedArgs: {"name": name, "amount": amount})
                : "cg-balance-owes"
                    .tr(namedArgs: {"name": name, "amount": amount}),
            fontSize: 15,
            maxLines: 4,
            textColor: getColor(context, "textLight"),
          ),
          const SizedBox(height: 16),
          Button(
            label: "cg-settle-up".tr(),
            onTap: () {
              popRoute(context);
              openSettleUpSheet(context, view: v);
            },
          ),
          if (forgivableDebts(v).isNotEmpty) ...[
            const SizedBox(height: 10),
            Button(
              label: "cg-forgive".tr(),
              color: Theme.of(context).colorScheme.secondaryContainer,
              textColor: Theme.of(context).colorScheme.onSecondaryContainer,
              onTap: () {
                popRoute(context);
                openSettleUpSheet(context, view: v, forgive: true);
              },
            ),
          ],
        ],
      ),
    ),
  );
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.view, required this.member});
  final GroupView view;
  final CloudGroupMember member;

  bool get me => member.id == view.myId;

  String get subtitle {
    if (member.status == 'left') return "cg-left".tr();
    if (member.status == 'removed') return "cg-removed".tr();
    if (member.userId == null) return "cg-not-on-gawa".tr();
    return switch (member.role) {
      'owner' => "cg-role-owner".tr(),
      'admin' => "cg-role-admin".tr(),
      _ => "",
    };
  }

  @override
  Widget build(BuildContext context) {
    final int net = view.nets[member.id] ?? 0;
    final (String words, Color color) =
        _memberBalance(context, net, view.group.currency);
    return Tappable(
      borderRadius: 14,
      color: Colors.transparent,
      onTap: view.canWrite ? () => _actions(context) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            MemberAvatar(member.displayName, me: me),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Flexible(
                      child: TextFont(
                        text: me
                            ? "${member.displayName} (${"cg-you".tr()})"
                            : member.displayName,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        maxLines: 2,
                      ),
                    ),
                    if (view.pendingIds.contains(member.id)) ...[
                      const SizedBox(width: 6),
                      const PendingIcon(),
                    ],
                  ]),
                  if (subtitle.isNotEmpty)
                    TextFont(
                      text: subtitle,
                      fontSize: 14,
                      textColor: getColor(context, "textLight"),
                    ),
                ],
              ),
            ),
            TextFont(text: words, fontSize: 14, textColor: color),
          ],
        ),
      ),
    );
  }

  Future<void> _actions(BuildContext context) async {
    final bool placeholder = member.userId == null && member.status == 'active';
    final bool hasAccount = member.userId != null && member.status == 'active';
    final bool canRename = me || placeholder;
    final bool canInvite =
        placeholder && (view.isAdmin || view.group.membersCanInvite);
    final bool canManage = view.isAdmin &&
        !me &&
        member.status == 'active' &&
        member.role != 'owner';
    final bool canMakeOwner = view.group.myRole == 'owner' && !me && hasAccount;
    if (!canRename && !canInvite && !canManage && !canMakeOwner) return;
    await openBottomSheet(
      context,
      PopupFramework(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFont(
              text: member.displayName,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            if (canRename)
              _Action(
                label: "cg-rename".tr(),
                iconData: icon(Icons.edit_rounded, Icons.edit_outlined),
                onTap: () async {
                  popRoute(context);
                  final String? name = await askText(context,
                      title: "cg-rename".tr(), initial: member.displayName);
                  if (name != null) {
                    await runLocal(
                        () => groupsRepo!.renameMember(member.id, name));
                  }
                },
              ),
            if (canInvite)
              _Action(
                label: "cg-invite-placeholder"
                    .tr(namedArgs: {"name": member.displayName}),
                iconData: icon(Icons.send_rounded, Icons.send_outlined),
                onTap: () {
                  popRoute(context);
                  openInviteSheet(context, view: view, placeholder: member);
                },
              ),
            if (canManage && hasAccount)
              _Action(
                label: member.role == 'admin'
                    ? "cg-make-member".tr()
                    : "cg-make-admin".tr(),
                iconData: icon(Icons.shield_rounded, Icons.shield_outlined),
                onTap: () async {
                  popRoute(context);
                  await runOnline(
                      context,
                      () => groupsRepo!.setRole(view.group.id, member.id,
                          member.role == 'admin' ? 'member' : 'admin'));
                },
              ),
            if (canMakeOwner)
              _Action(
                label: "cg-make-owner".tr(),
                iconData: icon(Icons.star_rounded, Icons.star_outline),
                onTap: () async {
                  popRoute(context);
                  final bool yes = await confirm(context,
                      title: "cg-make-owner-question"
                          .tr(namedArgs: {"name": member.displayName}),
                      description: "cg-make-owner-description".tr(),
                      yes: "cg-make-owner".tr());
                  if (!yes || !context.mounted) return;
                  await runOnline(
                      context,
                      () => groupsRepo!
                          .setRole(view.group.id, member.id, 'owner'));
                },
              ),
            if (canManage)
              _Action(
                label: "cg-remove-from-group".tr(),
                iconData: icon(
                    Icons.person_remove_rounded, Icons.person_remove_outlined),
                destructive: true,
                onTap: () async {
                  popRoute(context);
                  if (!canLeaveWithBalance(view, member.id)) {
                    await _balanceBlocked(context, view, member.id,
                        leaving: false);
                    return;
                  }
                  final bool yes = await confirm(context,
                      title: "cg-remove-question"
                          .tr(namedArgs: {"name": member.displayName}),
                      description: "cg-remove-description".tr(),
                      yes: "cg-remove-from-group".tr());
                  if (!yes || !context.mounted) return;
                  await runOnline(context,
                      () => groupsRepo!.removeMember(view.group.id, member.id));
                },
              ),
          ],
        ),
      ),
    );
  }
}

(String, Color) _memberBalance(BuildContext context, int net, String currency) {
  if (net > 0) {
    return (
      "cg-gets-back".tr(namedArgs: {"amount": money(net, currency)}),
      getColor(context, "incomeAmount")
    );
  }
  if (net < 0) {
    return (
      "cg-owes".tr(namedArgs: {"amount": money(-net, currency)}),
      getColor(context, "expenseAmount")
    );
  }
  return ("", getColor(context, "textLight"));
}

class _Action extends StatelessWidget {
  const _Action(
      {required this.label,
      required this.iconData,
      required this.onTap,
      this.destructive = false});
  final String label;
  final IconData iconData;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final Color? color =
        destructive ? Theme.of(context).colorScheme.error : null;
    return Tappable(
      borderRadius: 14,
      color: Colors.transparent,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        child: Row(children: [
          Icon(iconData, color: color),
          const SizedBox(width: 14),
          Expanded(
            child: TextFont(
                text: label, fontSize: 16, maxLines: 2, textColor: color),
          ),
        ]),
      ),
    );
  }
}
