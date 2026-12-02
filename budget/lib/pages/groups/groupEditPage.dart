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
import 'package:budget/widgets/selectColor.dart';
import 'package:budget/widgets/textInput.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' hide TextInput;

class GroupEditPage extends StatefulWidget {
  const GroupEditPage({super.key});

  @override
  State<GroupEditPage> createState() => _GroupEditPageState();
}

class _GroupEditPageState extends State<GroupEditPage> {
  final TextEditingController _nameController = TextEditingController();
  Color? _selectedColor;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _selectedColor ??= Theme.of(context).colorScheme.primary;
        });
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _canSave =>
      _nameController.text.trim().isNotEmpty && _selectedColor != null;

  Future<void> _save() async {
    if (!_canSave) return;
    // One UUID for both local row id and [Group.groupKey] / Firestore doc id so
    // joiners and HMAC device hashes stay aligned.
    final groupIdAndKey = uuid.v4();
    final raw = await rawDeviceIdForGroupHash();
    final ownerHash = hmacSha256HexForDevice(groupIdAndKey, raw);
    await database.into(database.groups).insert(
          GroupsCompanion.insert(
            id: Value(groupIdAndKey),
            name: _nameController.text.trim(),
            groupKey: Value(groupIdAndKey),
            colorHex: toHexString(_selectedColor!)!,
            ownerDeviceIdHash: Value(ownerHash),
          ),
        );
    final ownerMemberId = uuid.v4();
    await database.into(database.groupMembers).insert(
          GroupMembersCompanion.insert(
            id: Value(ownerMemberId),
            groupId: groupIdAndKey,
            name: _nameController.text.trim(),
            deviceIdHash: ownerHash,
            isCurrentDevice: const Value(true),
          ),
        );
    await FirestoreSyncService.instance.pushGroup(groupIdAndKey);
    await FirestoreSyncService.instance.pushMember(groupIdAndKey);
    await FirestoreSyncService.instance.pushAllGroupMembers(groupIdAndKey);
    await FirestoreSyncService.instance.subscribeToGroup(groupIdAndKey);
    debugPrint('[GawaSync] group created and pushed groupKey=$groupIdAndKey');
    if (appStateSettings["savingHapticFeedback"] == true) {
      HapticFeedback.lightImpact();
    }
    if (!mounted) return;
    popRoute(context);
    pushRoute(
      context,
      GroupDetailPage(
        groupId: groupIdAndKey,
        highlightInviteKey: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = _selectedColor ?? Theme.of(context).colorScheme.primary;

    return PageFramework(
      horizontalPaddingConstrained: true,
      resizeToAvoidBottomInset: true,
      dragDownToDismiss: true,
      title: "gawa-new-group".tr(),
      onBackButton: () => popRoute(context),
      onDragDownToDismiss: () => popRoute(context),
      staticOverlay: Align(
        alignment: AlignmentDirectional.bottomCenter,
        child: SaveBottomButton(
          label: "save".tr(),
          onTap: _save,
          disabled: !_canSave,
        ),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              TextInput(
                controller: _nameController,
                labelText: "gawa-group-name".tr(),
                icon: appStateSettings["outlinedIcons"]
                    ? Icons.group_outlined
                    : Icons.group_rounded,
                onChanged: (_) => setState(() {}),
                padding: EdgeInsetsDirectional.zero,
              ),
              const SizedBox(height: 16),
              TextFont(
                text: "gawa-group-color".tr(),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 65,
                child: SelectColor(
                  horizontalList: true,
                  selectedColor: color,
                  setSelectedColor: (c) {
                    setState(() {
                      _selectedColor = c ?? Theme.of(context).colorScheme.primary;
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),
              TextFont(
                text: "gawa-group-invite-hint".tr(),
                fontSize: 13,
                textColor: getColor(context, "textLight"),
                maxLines: 4,
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ],
    );
  }
}
