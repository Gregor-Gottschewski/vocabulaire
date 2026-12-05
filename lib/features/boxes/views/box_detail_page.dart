import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';
import 'package:vocabulaire/features/boxes/controllers/box_controller.dart';
import 'package:vocabulaire/features/boxes/controllers/box_draft.dart';
import 'package:vocabulaire/features/import_export/controllers/export_controller.dart';
import 'package:vocabulaire/features/groups/controllers/group_controller.dart';
import 'package:vocabulaire/features/import_export/services/export_share_service.dart';
import 'package:vocabulaire/features/vocabulary/views/vocabulary_list_view.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/core/theme/app_page_route.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/features/boxes/views/box_detail_view.dart';
import 'package:vocabulaire/features/boxes/views/create_box_detail_view.dart';
import 'package:vocabulaire/core/widgets/app_bottom_sheet.dart';
import 'package:vocabulaire/core/widgets/app_dialog.dart';
import 'package:vocabulaire/core/widgets/app_scaffold.dart';
import 'package:vocabulaire/core/widgets/text_link_button.dart';

class BoxDetailPage extends StatefulWidget {
  final VocabularyBox box;
  final String boxKey;

  const BoxDetailPage({super.key, required this.box, required this.boxKey});

  @override
  State<BoxDetailPage> createState() => _BoxDetailPageState();
}

class _BoxDetailPageState extends State<BoxDetailPage> {
  final BoxController _boxController = BoxController();
  final GroupController _groupController = GroupController();
  late String _boxKey;
  late final ValueNotifier<List<MapEntry<String, VocabularyBox>>> _boxNotifier;
  late AppLocalizations _l10n;
  bool _isPopping = false;
  bool _hasSeenBox = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l10n = AppLocalizations.of(context)!;
  }

  /// Resolves the box to show.
  VocabularyBox? get _box {
    final fromController = _boxController.getBox(_boxKey);
    if (fromController != null) {
      _hasSeenBox = true;
      return fromController;
    }
    if (!_hasSeenBox) return widget.box;
    return null;
  }

  String get _backLabel {
    final groupId = _box?.groupId ?? widget.box.groupId;
    return _groupController.getGroup(groupId)?.name ?? _l10n.tabGroups;
  }

  @override
  void initState() {
    super.initState();
    _boxKey = widget.boxKey;
    _boxNotifier = _boxController.listenableForKeys([_boxKey]);
  }

  @override
  void dispose() {
    _boxNotifier.dispose();
    super.dispose();
  }

  Future<void> _exportBox() async {
    final box = _box;
    if (box == null) return;

    final includeProgress = await context.confirmExportProgress();
    if (!mounted || includeProgress == AppDialogActionResult.cancel) return;

    await context.exportAndShare(
      export: () => ExportController.exportBox(
        box,
        includeProgress: includeProgress == AppDialogActionResult.yes,
      ),
      title: 'Export ${box.nameSanitized()}',
      fileNameOverrides: ['${box.nameSanitized()}.vocab'],
    );
  }

  /// Deletes the current box.
  /// If the box contains vocabularies, a confirmation dialog is shown before deletion.
  void _deleteBox() {
    final box = _box;
    if (box == null) return;

    if (box.vocabularies.isEmpty) {
      _boxController.deleteBox(widget.boxKey);
      Navigator.of(context).pop();
      return;
    }

    final pageContext = context;
    showAppDialog(
      context: pageContext,
      title: _l10n.boxDetailDeleteTitle,
      message: _l10n.boxDetailDeleteMessage,
      actions: [
        AppDialogAction(label: _l10n.commonCancel, onPressed: () {}),
        AppDialogAction(
          label: _l10n.boxDetailDelete,
          destructive: true,
          onPressed: () {
            Navigator.of(pageContext).pop();
            _boxController.deleteBox(widget.boxKey);
          },
        ),
      ],
    );
  }

  /// Opens [CreateBoxDetailView].
  void _editBox() {
    final box = _box;
    if (box == null) return;
    Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => CreateBoxDetailView(draft: BoxDraft.fromBox(box)),
      ),
    );
  }

  /// Open bottom sheet with box edit options:
  ///   - export
  ///   - edit
  ///   - delete
  void _showBoxActionsSheet() {
    showAppActionSheet(
      context: context,
      title: _l10n.boxDetailActionsSheetTitle,
      actions: [
        AppActionSheetAction(
          label: _l10n.boxDetailEditVocabs,
          onPressed: () => Navigator.of(context).push(
            AppPageRoute(
              builder: (_) => VocabularyListView(
                multipleBoxes: false,
                boxListenable: _boxNotifier,
              ),
            ),
          ),
        ),
        AppActionSheetAction(label: _l10n.export, onPressed: _exportBox),
        AppActionSheetAction(label: _l10n.editAction, onPressed: _editBox),
        AppActionSheetAction(
          label: _l10n.boxDetailDelete,
          destructive: true,
          onPressed: _deleteBox,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _boxNotifier,
      builder: (context, _, _) {
        final box = _box;
        if (box == null) {
          if (!_isPopping) {
            _isPopping = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              Navigator.of(context).maybePop();
            });
          }

          return AppScaffold(
            backLabel: _backLabel,
            body: Text(
              _l10n.boxDetailNotFound,
              style: AppTypography.bodySans.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          );
        }
        return AppScaffold(
          backLabel: _backLabel,
          actions: [
            TextLinkButton(
              label: _l10n.editAction,
              onPressed: _showBoxActionsSheet,
            ),
          ],
          body: BoxDetailView(box: box, boxKey: widget.boxKey),
        );
      },
    );
  }
}
