import 'package:vocabulaire/features/groups/services/group_transfer_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';
import 'package:vocabulaire/core/errors/app_exception.dart';
import 'package:vocabulaire/core/errors/app_exception_ui.dart';
import 'package:vocabulaire/features/subscription/services/usage_service.dart';
import 'package:vocabulaire/features/boxes/views/box_list_view.dart';
import 'package:vocabulaire/features/subscription/views/subscription_view.dart';
import 'package:vocabulaire/core/widgets/app_dialog.dart';
import 'package:vocabulaire/features/groups/widgets/group_tile.dart';

import 'package:vocabulaire/features/boxes/repositories/box_repository.dart';
import 'package:vocabulaire/features/groups/repositories/group_repository.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/groups/models/vocabulary_group.dart';
import 'package:vocabulaire/core/theme/app_page_route.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/features/groups/views/create_group_flow.dart';
import 'package:vocabulaire/core/widgets/app_scaffold.dart';
import 'package:vocabulaire/core/widgets/text_link_button.dart';

class GroupsListView extends StatefulWidget {
  const GroupsListView({super.key});

  @override
  State<GroupsListView> createState() => _GroupsListViewState();
}

class _GroupsListViewState extends State<GroupsListView> {
  final GroupRepository _groupRepository = GroupRepository();
  final BoxRepository _boxRepository = BoxRepository();
  late final ValueNotifier<List<MapEntry<String, VocabularyGroup>>>
  _groupsNotifier;
  late final ValueNotifier<List<MapEntry<String, VocabularyBox>>>
  _boxesNotifier;
  late AppLocalizations _l10n;

  @override
  void initState() {
    super.initState();
    _groupsNotifier = _groupRepository.listenableForAll();
    _boxesNotifier = _boxRepository.listenableForAll();
  }

  @override
  void dispose() {
    _groupsNotifier.dispose();
    _boxesNotifier.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l10n = AppLocalizations.of(context)!;
  }

  void _openBoxList(String groupId, VocabularyGroup group) {
    Navigator.of(
      context,
    ).push(AppPageRoute(builder: (context) => BoxListView(group: group)));
  }

  Future<void> _openGroup(String groupId, VocabularyGroup group) async {
    final isPremium = UsageService.instance.listenable.value.isPremium;
    if (_groupRepository.isLocal(groupId) || isPremium) {
      _openBoxList(groupId, group);
      return;
    }

    AppDialogActionResult result = AppDialogActionResult.cancel;
    await showAppDialog(
      context: context,
      title: _l10n.lockedGroupTitle,
      message: _l10n.lockedGroupMessage,
      onLeave: () => result = AppDialogActionResult.cancel,
      actions: [
        AppDialogAction(
          label: _l10n.commonCancel,
          onPressed: () => result = AppDialogActionResult.cancel,
        ),
        AppDialogAction(
          label: _l10n.lockedGroupDownload,
          destructive: true,
          onPressed: () => result = AppDialogActionResult.download,
        ),
        AppDialogAction(
          label: _l10n.lockedGroupUpgrade,
          isDefaultAction: true,
          onPressed: () => result = AppDialogActionResult.upgrade,
        ),
      ],
    );
    if (!mounted) return;

    switch (result) {
      case AppDialogActionResult.upgrade:
        Navigator.of(
          context,
        ).push(AppPageRoute(builder: (_) => const SubscriptionView()));
      case AppDialogActionResult.download:
        await _confirmAndDownloadGroup(groupId);
      default:
        break;
    }
  }

  Future<void> _confirmAndDownloadGroup(String groupId) async {
    bool confirmed = false;
    await showAppDialog(
      context: context,
      title: _l10n.lockedGroupDownloadConfirmTitle,
      message: _l10n.lockedGroupDownloadConfirmMessage,
      actions: [
        AppDialogAction(label: _l10n.commonCancel, onPressed: () {}),
        AppDialogAction(
          label: _l10n.lockedGroupDownload,
          destructive: true,
          onPressed: () => confirmed = true,
        ),
      ],
    );
    if (!confirmed || !mounted) return;

    try {
      await GroupTransferService.instance.moveGroupOffline(groupId);
    } on AppException catch (e) {
      if (mounted) await context.showAppError(e);
      return;
    } catch (_) {
      if (mounted) {
        await context.showAppError(
          AppException(AppError.moveGroupOfflineFailed),
        );
      }
      return;
    }
    if (!mounted) return;

    final group = _groupRepository.getGroup(groupId);
    if (group == null) return;
    _openBoxList(groupId, group);
  }

  Future<void> _createGroup() async {
    final group = await Navigator.of(context, rootNavigator: true)
        .push<VocabularyGroup>(
          AppPageRoute(builder: (context) => const CreateGroupFlow()),
        );
    if (group == null || !mounted) return;
    Navigator.of(
      context,
    ).push(AppPageRoute(builder: (context) => BoxListView(group: group)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppScaffold(
      bottomGap: false,
      actions: [TextLinkButton(label: _l10n.addGroup, onPressed: _createGroup)],
      body: ValueListenableBuilder(
        valueListenable: _groupsNotifier,
        builder: (context, groupEntries, _) {
          groupEntries.sort((a, b) => a.value.name.compareTo(b.value.name));
          return ValueListenableBuilder(
            valueListenable: _boxesNotifier,
            builder: (context, boxEntries, _) {
              final boxCounts = <String, int>{};
              for (final entry in boxEntries) {
                boxCounts[entry.value.groupId] =
                    (boxCounts[entry.value.groupId] ?? 0) + 1;
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _l10n.tabGroups,
                    style: AppTypography.headlineSerif.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                  if (groupEntries.isEmpty)
                    Text(
                      _l10n.groupsEmpty,
                      style: AppTypography.bodySans.copyWith(
                        color: colors.textSecondary,
                      ),
                    )
                  else
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: colors.borderStrong,
                              width: AppSpacing.hairline,
                            ),
                          ),
                        ),
                        child: ListView.builder(
                          itemCount: groupEntries.length,
                          itemBuilder: (context, index) {
                            final entry = groupEntries[index];
                            return GroupTile(
                              key: ValueKey(entry.key),
                              group: entry.value,
                              boxCount: boxCounts[entry.key] ?? 0,
                              onTap: () => _openGroup(entry.key, entry.value),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
