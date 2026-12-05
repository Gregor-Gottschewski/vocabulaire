import 'package:vocabulaire/core/widgets/pop_when_gone.dart';
import 'package:vocabulaire/features/boxes/controllers/box_list_controller.dart';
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

import 'package:vocabulaire/features/groups/models/group_draft.dart';
import 'package:vocabulaire/features/review/models/review_session.dart';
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
  late final BoxListController _controller;
  late AppLocalizations _l10n;

  @override
  void initState() {
    super.initState();
    _controller = BoxListController(widget.group);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l10n = AppLocalizations.of(context)!;
  }

  Future<void> _createBox() async {
    final group = _controller.group;
    if (group == null) return;
    final result = await Navigator.of(context, rootNavigator: true)
        .push<({VocabularyBox box, String key})>(
          AppPageRoute(
            builder: (context) =>
                CreateBoxDetailView(draft: BoxDraft.fromGroup(group)),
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
    final group = _controller.group;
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
    final boxes = _controller.boxes;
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

  Future<void> _deleteGroup() async {
    final confirmed = await showAppConfirm(
      context: context,
      title: _l10n.groupDetailDeleteTitle,
      message: _l10n.groupDetailDeleteMessage,
      confirmLabel: _l10n.boxDetailDelete,
    );
    if (confirmed) await _controller.deleteGroup();
  }

  Future<void> _importBox() async {
    try {
      final files = await FilePicker.pickFiles(
        dialogTitle: _l10n.settingsImportBox,
        type: FileType.custom,
        allowedExtensions: ['vocab'],
      );
      if (files.isEmpty) return;
      await _controller.importBoxes(files.map((f) => f.path).nonNulls);
    } on AppException catch (e) {
      if (mounted) await context.showAppError(e);
    } catch (e) {
      if (!mounted) return;
      await context.showAppError(
        AppException(AppError.importFailed, details: e),
      );
    }
  }

  void _openBox(VocabularyBox box, String key) {
    Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => BoxDetailPage(box: box, boxKey: key),
      ),
    );
  }

  void _startSession(VocabularyBox box) {
    Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => ReviewView(
          boxKey: box.id,
          onlyTimely: true,
          learningMethod: LearningMethod.all,
        ),
      ),
    );
  }

  Widget _buildBoxTile(MapEntry<String, VocabularyBox> entry) {
    final due = ReviewSession.dueItems(entry.value).length;
    return BoxTile(
      key: ValueKey(entry.key),
      box: entry.value,
      trailingElements: [
        Text(
          _l10n.overdueCardsCounter(due),
          style: AppTypography.serifValue.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        TextLinkButton(
          label: _l10n.boxDetailStart,
          onPressed: due == 0 ? null : () => _startSession(entry.value),
        ),
      ],
      onTap: () => _openBox(entry.value, entry.key),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final group = _controller.group;
        if (group == null) {
          return PopWhenGone(
            child: AppScaffold(
              backLabel: _l10n.tabGroups,
              body: const SizedBox.shrink(),
            ),
          );
        }

        final entries = _controller.entries;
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
          body: Column(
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
                      itemBuilder: (context, index) =>
                          _buildBoxTile(entries[index]),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
