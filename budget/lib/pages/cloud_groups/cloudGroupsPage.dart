// Groups list (docs/supabase-design.md §9.9, §10.3): the groups I'm in, my
// balance in each, create / join, and the old device-only groups (§3.5).

import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/account/accountPage.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/pages/cloud_groups/cloudGroupPage.dart';
import 'package:budget/pages/cloud_groups/createGroupSheet.dart';
import 'package:budget/pages/cloud_groups/joinGroupSheet.dart';
import 'package:budget/pages/cloud_groups/sharedCategoryMappingPage.dart';
import 'package:budget/pages/cloud_groups/syncProblemsPage.dart';
import 'package:budget/pages/cloud_groups/legacyGroupsPage.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/supabase/auth_service.dart';
import 'package:budget/services/supabase/gawa_groups.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/fab.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/tappable.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class CloudGroupsPage extends StatefulWidget {
  const CloudGroupsPage({super.key, this.enableBackButton = true});
  final bool enableBackButton;

  @override
  State<CloudGroupsPage> createState() => CloudGroupsPageState();
}

class CloudGroupsPageState extends State<CloudGroupsPage> {
  final GlobalKey<PageFrameworkState> pageState = GlobalKey();

  void scrollToTop() => pageState.currentState?.scrollToTop();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<GawaAuthState>(
      valueListenable: GawaAuthService.instance.state,
      builder: (context, auth, _) {
        final GroupsRepository? repo = groupsRepo;
        final bool ready = auth.isSignedIn && repo != null;
        return PageFramework(
          key: pageState,
          title: "gawa-groups".tr(),
          backButton: widget.enableBackButton,
          dragDownToDismiss: widget.enableBackButton,
          horizontalPaddingConstrained: true,
          getExtraHorizontalPadding: (_) => 13,
          actions: [
            if (ready)
              IconButton(
                tooltip: "cg-join-group".tr(),
                icon: Icon(
                    icon(Icons.group_add_rounded, Icons.group_add_outlined)),
                onPressed: () => openJoinGroupSheet(context),
              ),
            if (ready)
              IconButton(
                tooltip: "cg-categories-for-groups".tr(),
                icon:
                    Icon(icon(Icons.category_rounded, Icons.category_outlined)),
                onPressed: () =>
                    pushRoute(context, const SharedCategoryMappingPage()),
              ),
          ],
          floatingActionButton: ready
              ? AddFAB(
                  tooltip: "cg-new-group".tr(),
                  onTap: () => openCreateGroupSheet(context),
                )
              : null,
          listWidgets: [
            if (!ready) _SignedOut(auth: auth) else _GroupList(repo: repo),
            const _OldGroupsLink(),
            const SizedBox(height: 90),
          ],
        );
      },
    );
  }
}

class _SignedOut extends StatelessWidget {
  const _SignedOut({required this.auth});
  final GawaAuthState auth;

  @override
  Widget build(BuildContext context) {
    final bool unavailable = auth.status == GawaAuthStatus.notConfigured ||
        auth.status == GawaAuthStatus.unavailable;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: CgCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(icon(Icons.groups_rounded, Icons.groups_outlined),
                size: 48, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            TextFont(
              text: "cg-groups-intro-title".tr(),
              fontSize: 20,
              fontWeight: FontWeight.bold,
              textAlign: TextAlign.center,
              maxLines: 3,
            ),
            const SizedBox(height: 8),
            TextFont(
              text: unavailable
                  ? (auth.message ?? "gawa-accounts-unavailable".tr())
                  : "cg-groups-intro".tr(),
              fontSize: 15,
              textAlign: TextAlign.center,
              maxLines: 8,
              textColor: getColor(context, "textLight"),
            ),
            if (!unavailable) ...[
              const SizedBox(height: 16),
              Button(
                label: "cg-sign-in-to-use-groups".tr(),
                onTap: () => pushRoute(context, const AccountPage()),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GroupList extends StatelessWidget {
  const _GroupList({required this.repo});
  final GroupsRepository repo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SyncProblemsBanner(),
        StreamBuilder<List<CloudGroup>>(
          stream: repo.watchGroups(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const SizedBox(height: 120);
            final List<CloudGroup> groups = snapshot.data!;
            final active = groups
                .where((g) => g.archivedAt == null && g.myStatus == 'active')
                .toList();
            final inactive = groups
                .where((g) => g.archivedAt != null || g.myStatus != 'active')
                .toList();
            if (groups.isEmpty) return const _Empty();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final g in active) _GroupCard(repo: repo, group: g),
                if (inactive.isNotEmpty) ...[
                  SectionTitle("cg-archived-and-left".tr()),
                  for (final g in inactive) _GroupCard(repo: repo, group: g),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: CgCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFont(
              text: "cg-no-groups-yet".tr(),
              fontSize: 18,
              fontWeight: FontWeight.bold,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            TextFont(
              text: "cg-no-groups-hint".tr(),
              fontSize: 15,
              textAlign: TextAlign.center,
              maxLines: 5,
              textColor: getColor(context, "textLight"),
            ),
            const SizedBox(height: 16),
            Button(
              label: "cg-new-group".tr(),
              onTap: () => openCreateGroupSheet(context),
            ),
            const SizedBox(height: 10),
            Button(
              label: "cg-join-with-code".tr(),
              color: Theme.of(context).colorScheme.secondaryContainer,
              textColor: Theme.of(context).colorScheme.onSecondaryContainer,
              onTap: () => openJoinGroupSheet(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.repo, required this.group});
  final GroupsRepository repo;
  final CloudGroup group;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: StreamBuilder<GroupView?>(
        stream: repo.watchGroup(group.id),
        builder: (context, snapshot) {
          final GroupView? v = snapshot.data;
          final int members = v?.activeMembers.length ?? 0;
          final (String words, Color color) =
              balanceWords(context, v?.myNet ?? 0, group.currency);
          final bool inactive =
              group.archivedAt != null || group.myStatus != 'active';
          final String status = group.archivedAt != null
              ? "cg-archived".tr()
              : group.myStatus != 'active'
                  ? "cg-you-left".tr()
                  : "cg-members-count".tr(namedArgs: {"count": "$members"});
          return Tappable(
            borderRadius: 18,
            color: getColor(context, "standardContainerColor"),
            onTap: () => pushRoute(context, CloudGroupPage(groupId: group.id)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _swatch(context, group.colorHex),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFont(
                          text: group.name,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          maxLines: 2,
                          textColor:
                              inactive ? getColor(context, "textLight") : null,
                        ),
                        const SizedBox(height: 2),
                        TextFont(
                          text: status,
                          fontSize: 14,
                          textColor: getColor(context, "textLight"),
                        ),
                        const SizedBox(height: 2),
                        TextFont(
                          text: words,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          textColor: color,
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                  if (v != null && v.pendingIds.isNotEmpty)
                    const Padding(
                      padding: EdgeInsetsDirectional.only(end: 6),
                      child: PendingIcon(),
                    ),
                  Icon(
                      icon(Icons.chevron_right_rounded,
                          Icons.chevron_right_outlined),
                      color: getColor(context, "textLight")),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

Color _swatch(BuildContext context, String? hex) {
  if (hex == null) return Theme.of(context).colorScheme.primary;
  try {
    return HexColor(hex);
  } catch (_) {
    return Theme.of(context).colorScheme.primary;
  }
}

/// "Couldn't sync 2 changes. Tap to review." (§8.3)
class _SyncProblemsBanner extends StatelessWidget {
  const _SyncProblemsBanner();

  @override
  Widget build(BuildContext context) {
    final GawaGroups? groups = GawaGroups.instance;
    if (groups == null) return const SizedBox.shrink();
    return StreamBuilder<List<OutboxEntry>>(
      stream: groups.sync.outbox.watchProblems(),
      builder: (context, snapshot) {
        final int n = snapshot.data?.length ?? 0;
        if (n == 0) return const SizedBox.shrink();
        final ColorScheme c = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Tappable(
            borderRadius: 18,
            color: c.errorContainer,
            onTap: () => pushRoute(context, const SyncProblemsPage()),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(
                      icon(Icons.sync_problem_rounded,
                          Icons.sync_problem_outlined),
                      color: c.onErrorContainer),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFont(
                      text: "cg-sync-problems-banner"
                          .tr(namedArgs: {"count": "$n"}),
                      fontSize: 15,
                      maxLines: 3,
                      textColor: c.onErrorContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The old groups that only lived on this device (read-only, §3.5).
class _OldGroupsLink extends StatelessWidget {
  const _OldGroupsLink();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Group>>(
      stream: database.select(database.groups).watch(),
      builder: (context, snapshot) {
        if ((snapshot.data ?? const []).isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Tappable(
            borderRadius: 18,
            color: getColor(context, "standardContainerColor"),
            onTap: () => pushRoute(context, const LegacyGroupsPage()),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(icon(Icons.history_rounded, Icons.history_outlined),
                      color: getColor(context, "textLight")),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFont(
                      text: "cg-old-groups"
                          .tr(namedArgs: {"count": "${snapshot.data!.length}"}),
                      fontSize: 15,
                      maxLines: 2,
                      textColor: getColor(context, "textLight"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
