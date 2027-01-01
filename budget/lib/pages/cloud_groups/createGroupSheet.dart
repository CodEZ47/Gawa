// Create a group: name, currency (chosen once), my name in it. Online: the
// server creates my membership (§8.5).

import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/pages/cloud_groups/cloudGroupPage.dart';
import 'package:budget/services/supabase/auth_service.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/popupFramework.dart';
import 'package:budget/widgets/openBottomSheet.dart';
import 'package:budget/widgets/selectChips.dart';
import 'package:budget/widgets/textInput.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:budget/colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

Future<void> openCreateGroupSheet(BuildContext context) async {
  final String? id = await openBottomSheet(
    context,
    PopupFramework(
      title: null,
      child: const _CreateGroup(),
    ),
    popupWithKeyboard: true,
  );
  if (id != null && context.mounted) {
    pushRoute(context, CloudGroupPage(groupId: id));
  }
}

class _CreateGroup extends StatefulWidget {
  const _CreateGroup();

  @override
  State<_CreateGroup> createState() => _CreateGroupState();
}

class _CreateGroupState extends State<_CreateGroup> {
  String name = '';
  String myName = '';
  String currency = 'RWF';
  final TextEditingController myNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    GawaAuthService.instance.fetchMyDisplayName().then((value) {
      if (!mounted || value == null || myName.isNotEmpty) return;
      setState(() {
        myName = value;
        myNameController.text = value;
      });
    });
  }

  String? get reason {
    if (name.trim().isEmpty) return "cg-add-a-group-name".tr();
    if (myName.trim().isEmpty) return "cg-add-your-name".tr();
    return null;
  }

  Future<void> create() async {
    final String? id = await runOnline(
        context,
        () => groupsRepo!.createGroup(
            name: name, currency: currency, myDisplayName: myName));
    if (id != null && mounted) popRoute(context, id);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFont(
          text: "cg-new-group".tr(),
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        const SizedBox(height: 14),
        TextInput(
          labelText: "cg-group-name-hint".tr(),
          autoFocus: true,
          padding: EdgeInsetsDirectional.zero,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (v) => setState(() => name = v),
        ),
        const SizedBox(height: 10),
        TextInput(
          labelText: "cg-your-name-in-group".tr(),
          controller: myNameController,
          padding: EdgeInsetsDirectional.zero,
          textCapitalization: TextCapitalization.words,
          onChanged: (v) => setState(() => myName = v),
        ),
        const SizedBox(height: 16),
        TextFont(
          text: "cg-group-currency".tr(),
          fontSize: 15,
          textColor: getColor(context, "textLight"),
        ),
        const SizedBox(height: 4),
        SelectChips<String>(
          items: kCommonGroupCurrencies,
          getSelected: (c) => c == currency,
          onSelected: (c) => setState(() => currency = c),
          getLabel: (c) => c,
          padding: EdgeInsetsDirectional.zero,
        ),
        TextFont(
          text: "cg-currency-fixed".tr(),
          fontSize: 13,
          maxLines: 3,
          textColor: getColor(context, "textLight"),
        ),
        const SizedBox(height: 16),
        Button(
          label: reason ?? "cg-create-group".tr(),
          disabled: reason != null,
          onTap: create,
        ),
      ],
    );
  }
}
