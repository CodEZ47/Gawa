// Group settings (admins): the name and "simplify debts" (§6.3). Online only.

import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/settingsContainers.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class GroupSettingsPage extends StatelessWidget {
  const GroupSettingsPage({super.key, required this.groupId});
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
          title: "cg-group-settings".tr(),
          dragDownToDismiss: true,
          horizontalPaddingConstrained: true,
          listWidgets: v == null
              ? [const SizedBox(height: 200)]
              : [
                  SettingsContainer(
                    title: "cg-group-name".tr(),
                    description: v.group.name,
                    icon: icon(Icons.edit_rounded, Icons.edit_outlined),
                    onTap: () async {
                      final String? name = await askText(context,
                          title: "cg-group-name".tr(), initial: v.group.name);
                      if (name == null || name == v.group.name) return;
                      if (!context.mounted) return;
                      await runOnline(context,
                          () => repo.updateGroupSettings(groupId, name: name));
                    },
                  ),
                  SettingsContainerSwitch(
                    key: ValueKey(v.group.simplifyDebts),
                    title: "cg-simplify-debts".tr(),
                    description: "cg-simplify-debts-description".tr(),
                    icon: icon(
                        Icons.call_split_rounded, Icons.call_split_outlined),
                    initialValue: v.group.simplifyDebts,
                    onSwitched: (bool value) async {
                      final Object? done = await runOnline(
                          context,
                          () async => repo
                              .updateGroupSettings(groupId,
                                  simplifyDebts: value)
                              .then((_) => true));
                      return done == true;
                    },
                  ),
                  const SizedBox(height: 40),
                ],
        );
      },
    );
  }
}
