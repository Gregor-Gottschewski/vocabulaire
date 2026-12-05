import 'package:vocabulaire/features/groups/services/group_transfer_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/features/boxes/models/box_draft.dart';
import 'package:vocabulaire/features/import_export/services/box_export_service.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';
import 'package:vocabulaire/features/boxes/views/box_detail_page.dart';
import 'package:vocabulaire/features/boxes/views/create_box_detail_view.dart';
import 'package:vocabulaire/features/groups/views/create_group_detail_view.dart';
import 'package:vocabulaire/features/review/views/review_view.dart';
import 'package:vocabulaire/core/widgets/app_bottom_sheet.dart';
import 'package:vocabulaire/core/widgets/app_dialog.dart';
import 'package:vocabulaire/features/boxes/widgets/box_tile.dart';

import 'package:vocabulaire/features/boxes/repositories/box_repository.dart';
import 'package:vocabulaire/features/groups/repositories/group_repository.dart';
import 'package:vocabulaire/features/groups/models/group_draft.dart';
import 'package:vocabulaire/features/import_export/services/box_import_service.dart';
import 'package:vocabulaire/features/review/models/review_session.dart';
import 'package:vocabulaire/features/review/models/reviewable_item.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/groups/models/vocabulary_group.dart';
import 'package:vocabulaire/core/errors/app_exception.dart';
import 'package:vocabulaire/core/errors/app_exception_ui.dart';
import 'package:vocabulaire/features/import_export/widgets/export_share.dart';
import 'package:vocabulaire/core/theme/app_page_route.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/core/widgets/app_scaffold.dart';
import 'package:vocabulaire/core/widgets/text_link_button.dart';

/// Lists all boxes belonging to [group].
class BoxListView extends StatefulWidget {
  final VocabularyGroup group;

  const BoxListView({super.key, required this.group});

  @override
  State<BoxListView> createState() => _BoxListViewState();
}

class _BoxListViewState extends State<BoxListView> {
  final BoxRepository _boxRepository = BoxRepository();
  final GroupRepository _groupRepository = GroupRepository();
  late String _groupId;
  late ValueNotifier<List<MapEntry<String, VocabularyBox>>> _boxesNotifier;
  late final ValueNotifier<List<MapEntry<String, VocabularyGroup>>>
  _groupsNotifier;
  late AppLocalizations _l10n;
  bool _isPopping = false;
  bool _hasSeenGroup = false;
  bool _followedReplacement = false;

  /// Resolves the group to show.
  VocabularyGroup? get _group {
    _followReplacedGroup();
    final current = _groupRepository.getGroup(_groupId);
    if (current != null) {
      _hasSeenGroup = true;
      return current;
    }
    if (!_hasSeenGroup || _followedReplacement) {
      return widget.group.copyWith(id: _groupId);
    }
    return null;
  }

  void _followReplacedGroup() {
    final newId = GroupTransferService.instance.replacementIdFor(_groupId);
    if (newId == null) return;
    final oldNotifier = _boxesNotifier;
    _groupId = newId;
    _followedReplacement = true;
    _boxesNotifier = _boxRepository.listenableForGroup(newId);
    WidgetsBinding.instance.addPostFrameCallback((_) => oldNotifier.dispose());
  }

  @override
  void initState() {
    super.initState();
    _groupId = widget.group.id;
    _boxesNotifier = _boxRepository.listenableForGroup(_groupId);
    _groupsNotifier = _groupRepository.listenableForAll();
  }

  @override
  void dispose() {
    _boxesNotifier.dispose();
    _groupsNotifier.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l10n = AppLocalizations.of(context)!;
  }

  Future<void> _createBox() async {
    final group = _group;
    if (group == null) return;
    final result = await Navigator.of(context, rootNavigator: true)
        .push<({VocabularyBox box, String key})>(
          AppPageRoute(
            builder: (context) => CreateBoxDetailView(
              draft: BoxDraft.fromGroup(group.copyWith(id: _groupId)),
            ),
          ),
        );
    if (result == null || !mounted) return;
    Navigator.of(context).push(
      AppPageRoute(
        builder: (context) =>
            BoxDetailPage(box: result.box, boxKey: result.key),
      ),
    );
  }

  void _editGroup() {
    final group = _group;
    if (group == null) return;
    Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => CreateGroupDetailView(
          draft: GroupDraft.fromGroup(group),
          isEditing: true,
        ),
      ),
    );
  }

  void _showBoxActionsSheet() {
    showAppActionSheet(
      context: context,
      title: _l10n.groupDetailActionsSheetTitle,
      actions: [
        AppActionSheetAction(label: _l10n.editAction, onPressed: _editGroup),
        AppActionSheetAction(label: _l10n.export, onPressed: _exportGroup),
        AppActionSheetAction(
          label: _l10n.groupDetailImportAction,
          onPressed: _importBox,
        ),
        AppActionSheetAction(
          label: _l10n.boxDetailDelete,
          destructive: true,
          onPressed: _deleteGroup,
        ),
      ],
    );
  }

  void _exportGroup() async {
    final boxes = _boxRepository.boxesForGroup(_groupId);
    if (boxes.isEmpty) return;

    final includeProgress = await context.confirmExportProgress();
    if (!mounted || includeProgress == AppDialogActionResult.cancel) return;

    await context.exportAndShare(
      export: () => BoxExportService.exportAllBoxes(
        boxes,
        includeProgress: includeProgress == AppDialogActionResult.yes,
      ),
      title: _l10n.settingsExportAll,
    );
  }

  void _deleteGroup() {
    final pageContext = context;
    showAppDialog(
      context: pageContext,
      title: _l10n.groupDetailDeleteTitle,
      message: _l10n.groupDetailDeleteMessage,
      actions: [
        AppDialogAction(label: _l10n.commonCancel, onPressed: () {}),
        AppDialogAction(
          label: _l10n.boxDetailDelete,
          destructive: true,
          onPressed: () async {
            await _groupRepository.deleteGroup(_groupId);
          },
        ),
      ],
    );
  }

  /// Handle box import action.
  Future<void> _importBox() async {
    try {
      final List<PlatformFile> results = await FilePicker.pickFiles(
        dialogTitle: _l10n.settingsImportBox,
        type: FileType.custom,
        allowedExtensions: ['vocab'],
      );

      if (results.isEmpty) return;

      final importedBoxes = <VocabularyBox>[];
      for (final result in results) {
        final path = result.path;
        if (path == null) return;
        final box = await BoxImportService.importBoxFromFile(path);
        importedBoxes.add(box.copyWith(groupId: _groupId));
      }

      final online = !_groupRepository.isLocal(_groupId);
      await _boxRepository.addBoxes(importedBoxes, online: online);
    } on AppException catch (e) {
      if (!mounted) return;
      await context.showAppError(e);
    } catch (e) {
      if (!mounted) return;
      await context.showAppError(
        AppException(AppError.importFailed, details: e),
      );
    }
  }

  List<ReviewableItem> _overdueItems(VocabularyBox box) {
    return ReviewSession.filterItems(
      ReviewSession.reviewableItemsForBox(box),
      onlyTimely: true,
      method: LearningMethod.all,
      dailyLimitEnabled: box.dailyLimitEnabled,
      remainingNewCards: box.remainingNewCardsToday,
    );
  }

  VoidCallback? _startSession(BuildContext context, VocabularyBox box) {
    if (_overdueItems(box).isEmpty) return null;

    return () {
      Navigator.of(context).push(
        AppPageRoute(
          builder: (_) => ReviewView(
            boxKey: box.id,
            onlyTimely: true,
            learningMethod: LearningMethod.all,
          ),
        ),
      );
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ValueListenableBuilder(
      valueListenable: _groupsNotifier,
      builder: (context, _, _) {
        final group = _group;
        if (group == null) {
          if (!_isPopping) {
            _isPopping = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              Navigator.of(context).maybePop();
            });
          }
          return AppScaffold(
            backLabel: _l10n.tabGroups,
            body: const SizedBox.shrink(),
          );
        }

        return AppScaffold(
          bottomGap: false,
          backLabel: _l10n.tabGroups,
          actions: [
            TextLinkButton(
              label: _l10n.editAction,
              onPressed: _showBoxActionsSheet,
            ),
            TextLinkButton(label: _l10n.addBox, onPressed: _createBox),
          ],
          body: ValueListenableBuilder(
            valueListenable: _boxesNotifier,
            builder: (context, entries, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group.name,
                    style: AppTypography.headlineSerif.copyWith(
                      color: colors.textPrimary,
                    ),
                    softWrap: false,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                  if (entries.isEmpty)
                    Text(
                      _l10n.homeEmpty,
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
                          itemCount: entries.length,
                          itemBuilder: (context, index) {
                            final entry = entries[index];
                            return BoxTile(
                              key: ValueKey(entry.key),
                              box: entry.value,
                              trailingElements: [
                                Text(
                                  _l10n.overdueCardsCounter(
                                    _overdueItems(entry.value).length,
                                  ),
                                  style: AppTypography.serifValue.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                                TextLinkButton(
                                  label: _l10n.boxDetailStart,
                                  onPressed: _startSession(
                                    context,
                                    entry.value,
                                  ),
                                ),
                              ],
                              onTap: () {
                                Navigator.of(context).push(
                                  AppPageRoute(
                                    builder: (context) => BoxDetailPage(
                                      box: entry.value,
                                      boxKey: entry.key,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
