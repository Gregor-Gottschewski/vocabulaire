import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/core/errors/app_exception.dart';
import 'package:vocabulaire/core/errors/app_exception_ui.dart';
import 'package:vocabulaire/core/models/field_limits.dart';
import 'package:vocabulaire/core/theme/app_page_route.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/core/widgets/app_bottom_sheet.dart';
import 'package:vocabulaire/core/widgets/app_dialog.dart';
import 'package:vocabulaire/core/widgets/app_scaffold.dart';
import 'package:vocabulaire/core/widgets/app_text_field.dart';
import 'package:vocabulaire/core/widgets/label_text_field.dart';
import 'package:vocabulaire/core/widgets/section_title.dart';
import 'package:vocabulaire/core/widgets/text_link_button.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/boxes/views/choose_box_view.dart';
import 'package:vocabulaire/features/groups/repositories/group_repository.dart';
import 'package:vocabulaire/features/sentence_finder/views/sentence_finder_view.dart';
import 'package:vocabulaire/features/vocabulary/controllers/vocabulary_editor_controller.dart';
import 'package:vocabulaire/features/vocabulary/models/vocabulary.dart';
import 'package:vocabulaire/features/vocabulary/widgets/audio_row.dart';
import 'package:vocabulaire/features/vocabulary/widgets/conjugation_editor.dart';
import 'package:vocabulaire/features/vocabulary/widgets/vocabulary_stats.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';

enum _UnsavedChangesAction { saveAndLeave, discard }

/// Editing view (create or edit) for a vocabulary entry, allowing users to input front, back, and description/example fields.
class EditVocabularyView extends StatefulWidget {
  final String boxKey;
  final VocabularyBox box;
  final Vocabulary? vocabulary;
  final int number;

  const EditVocabularyView({
    super.key,
    required this.boxKey,
    required this.box,
    this.number = 0,
    this.vocabulary,
  });

  @override
  State<EditVocabularyView> createState() => _EditVocabularyViewState();
}

class _EditVocabularyViewState extends State<EditVocabularyView> {
  late final VocabularyEditorController _editor;
  late AppLocalizations _l10n;

  @override
  void initState() {
    super.initState();
    _editor = VocabularyEditorController(
      boxId: widget.boxKey,
      box: widget.box,
      vocabulary: widget.vocabulary,
      number: widget.number,
    );
    _editor.addListener(_onEditorChanged);
  }

  @override
  void dispose() {
    _editor.removeListener(_onEditorChanged);
    _editor.dispose();
    super.dispose();
  }

  void _onEditorChanged() => setState(() {});

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l10n = AppLocalizations.of(context)!;
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
  }) async =>
      mounted &&
      await showAppConfirm(
        context: context,
        title: title,
        message: message,
        confirmLabel: confirmLabel,
      );

  Future<void> _showNotice(String title, String message) =>
      showAppNotice(context: context, title: title, message: message);

  /// Saves after asking about missing input or duplicates. Returns whether the
  /// vocabulary was saved.
  Future<bool> _save() async {
    switch (_editor.check()) {
      case SaveCheck.missingInput:
        await _showNotice(
          _l10n.editVocabMissingInput,
          _l10n.editVocabMissingInputMessage,
        );
        return false;
      case SaveCheck.duplicate:
        final addAnyway = await _confirm(
          title: _l10n.editVocabExists,
          message: _l10n.editVocabExistsMessage,
          confirmLabel: _l10n.editVocabAddAnyway,
        );
        if (!addAnyway) return false;
      case SaveCheck.ok:
        break;
    }

    try {
      await _editor.save();
    } on AppException catch (e) {
      if (mounted) await context.showAppError(e);
      return false;
    }
    return true;
  }

  Future<void> _saveAndNextPressed() async {
    if (!await _save() || !mounted) return;
    if (_editor.isEditing) {
      Navigator.of(context).pop();
    } else {
      _editor.startNext();
    }
  }

  Future<void> _moveVocabulary() async {
    final group = GroupRepository().getGroup(widget.box.groupId);
    if (group == null) return;

    final newBox = await Navigator.push<VocabularyBox>(
      context,
      AppPageRoute(
        builder: (context) => ChooseBoxView(
          group: group,
          vocabulary: _editor.vocabulary,
          excluded: [widget.box],
        ),
      ),
    );
    if (newBox == null || newBox.id == widget.boxKey) return;

    try {
      await _editor.moveTo(newBox.id);
    } on AppException catch (e) {
      if (mounted) await context.showAppError(e);
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  /// Whether sentences can be searched: needs a word on the back and both
  /// languages of the box.
  bool get _canFindSentences =>
      widget.box.sourceAppLanguage != null &&
      widget.box.targetAppLanguage != null;

  /// Opens the sentence finder for the word on the back side.
  void _findSentences() {
    final word = _editor.back.text.trim();
    if (word.isEmpty) return;
    Navigator.push(
      context,
      AppPageRoute(
        builder: (context) =>
            SentenceFinderView(lookupWord: word, vocabularyBox: widget.box),
      ),
    );
  }

  Future<void> _deleteVocabulary() async {
    final confirmed = await _confirm(
      title: _l10n.editVocabDeleteTitle,
      message: _l10n.editVocabDeleteMessage,
      confirmLabel: _l10n.editVocabDeleteConfirm,
    );
    if (!confirmed || !mounted) return;
    await _editor.delete();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _confirmForgot() async {
    final confirmed = await _confirm(
      title: _l10n.editVocabForgot,
      message: _l10n.editVocabForgotMessage,
      confirmLabel: _l10n.commonOk,
    );
    if (confirmed && mounted) _editor.forget();
  }

  Future<void> _confirmResetRating() async {
    final confirmed = await _confirm(
      title: _l10n.editVocabResetRating,
      message: _l10n.editVocabResetRatingMessage,
      confirmLabel: _l10n.commonOk,
    );
    if (confirmed && mounted) _editor.resetRating();
  }

  void _showVocabularyActionsSheet() {
    showAppActionSheet(
      context: context,
      title: _l10n.editVocabActionsSheetTitle,
      actions: [
        if (_editor.canForget)
          AppActionSheetAction(
            label: _l10n.editVocabForgot,
            onPressed: _confirmForgot,
          ),
        AppActionSheetAction(
          label: _l10n.editVocabResetRating,
          onPressed: _confirmResetRating,
        ),
        if (_canFindSentences)
          AppActionSheetAction(
            label: _l10n.editVocabFindSentences,
            onPressed: _findSentences,
          ),
        AppActionSheetAction(
          label: _l10n.editVocabMove,
          onPressed: _moveVocabulary,
        ),
        AppActionSheetAction(
          label: _l10n.boxDetailDelete,
          destructive: true,
          onPressed: _deleteVocabulary,
        ),
      ],
    );
  }

  Future<bool> _confirmOverwriteRecording() async {
    if (!_editor.audio.hasRecording) return true;
    return _confirm(
      title: _l10n.editVocabOverwriteAudioTitle,
      message: _l10n.editVocabOverwriteAudioMessage,
      confirmLabel: _l10n.editVocabOverwriteAudioConfirm,
    );
  }

  Future<void> _toggleRecording() async {
    final audio = _editor.audio;
    if (!await audio.hasMicrophonePermission()) {
      if (!mounted) return;
      await _showNotice(
        _l10n.editVocabNoPermission,
        _l10n.editVocabMicPermission,
      );
      return;
    }
    if (audio.isRecording) {
      await audio.stopRecording();
    } else if (await _confirmOverwriteRecording() && mounted) {
      await audio.startRecording();
    }
  }

  Future<void> _generateAudio() async {
    if (!_editor.canGenerateTts) return;
    if (!await _confirmOverwriteRecording() || !mounted) return;
    try {
      await _editor.generateAudio();
    } on AppException catch (e) {
      if (mounted) await context.showAppError(e);
    }
  }

  /// Shown when the user tries to leave the screen with unsaved changes.
  Future<void> _handleUnsavedChanges() async {
    _UnsavedChangesAction? action;
    await showAppDialog(
      context: context,
      title: _l10n.editVocabUnsavedChangesTitle,
      actions: [
        AppDialogAction(label: _l10n.commonCancel, onPressed: () {}),
        AppDialogAction(
          label: _l10n.editVocabUnsavedChangesSaveAndLeave,
          onPressed: () => action = _UnsavedChangesAction.saveAndLeave,
        ),
        AppDialogAction(
          label: _l10n.editVocabUnsavedChangesDiscard,
          destructive: true,
          onPressed: () => action = _UnsavedChangesAction.discard,
        ),
      ],
    );

    switch (action) {
      case _UnsavedChangesAction.saveAndLeave:
        if (await _save() && mounted) Navigator.of(context).pop();
      case _UnsavedChangesAction.discard:
        await _editor.audio.discard();
        if (mounted) Navigator.of(context).pop();
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PopScope(
      canPop: !_editor.isDirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          await _editor.audio.shutdown();
          return;
        }
        await _handleUnsavedChanges();
      },
      child: AppScaffold(
        backLabel: _l10n.vocabListTitle,
        actions: [
          if (_editor.isEditing)
            TextLinkButton(
              label: _l10n.editAction,
              onPressed: _showVocabularyActionsSheet,
            ),
          TextLinkButton(
            label: _l10n.editVocabSave,
            onPressed: _editor.isSaving ? null : _saveAndNextPressed,
          ),
        ],
        body: Column(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _editor.isEditing
                            ? _l10n.editVocabEdit
                            : "${_l10n.editVocabNew} #${_editor.number + 1}",
                        style: AppTypography.headlineSerif.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sectionGap),

                      LabelTextField(
                        label: _l10n.editVocabFront.toUpperCase(),
                        textField: AppTextField(
                          controller: _editor.front,
                          placeholder: _l10n.editVocabFrontHint,
                          maxLines: 4,
                          maxLength: FieldLimits.word,
                          textInputAction: TextInputAction.newline,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sectionGap),

                      LabelTextField(
                        label: _l10n.editVocabBack.toUpperCase(),
                        textField: AppTextField(
                          controller: _editor.back,
                          placeholder: _l10n.editVocabBackHint,
                          maxLines: 4,
                          maxLength: FieldLimits.meaning,
                          textInputAction: TextInputAction.newline,
                        ),
                      ),
                      if (_editor.isTooLongForTts) ...[
                        const SizedBox(height: AppSpacing.gapSmall),
                        Text(
                          _l10n.editVocabTtsTooLongHint(_editor.backLength),
                          style: AppTypography.captionSans.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sectionGap),

                      LabelTextField(
                        label: _l10n.editVocabDescriptionLabel.toUpperCase(),
                        textField: AppTextField(
                          controller: _editor.description,
                          placeholder: _l10n.editVocabDescriptionHint,
                          maxLines: 4,
                          maxLength: FieldLimits.example,
                          textInputAction: TextInputAction.newline,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sectionGap),

                      if (_editor.supportsConjugations) ...[
                        ConjugationEditor(editor: _editor),
                        const SizedBox(height: AppSpacing.sectionGap),
                      ],

                      SectionTitle(text: _l10n.editVocabAudio),
                      const SizedBox(height: AppSpacing.gapMedium),
                      AudioRow(
                        audio: _editor.audio,
                        showGenerate: _editor.supportsTts,
                        canGenerateText: _editor.canGenerateTts,
                        onRecord: _toggleRecording,
                        onGenerate: _generateAudio,
                      ),

                      if (_editor.isEditing) ...[
                        const SizedBox(height: AppSpacing.sectionGap),
                        VocabularyStats(vocabulary: _editor.vocabulary),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
