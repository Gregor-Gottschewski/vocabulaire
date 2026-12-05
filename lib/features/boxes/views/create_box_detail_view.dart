import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/features/boxes/repositories/box_repository.dart';
import 'package:vocabulaire/features/boxes/models/box_draft.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';
import 'package:vocabulaire/core/models/app_language.dart';
import 'package:vocabulaire/core/models/group_type.dart';
import 'package:vocabulaire/core/models/field_limits.dart';
import 'package:vocabulaire/core/errors/app_exception.dart';
import 'package:vocabulaire/core/errors/app_exception_ui.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/widgets/app_dialog.dart';
import 'package:vocabulaire/core/widgets/app_scaffold.dart';
import 'package:vocabulaire/core/widgets/app_text_field.dart';
import 'package:vocabulaire/core/widgets/key_value_row.dart';
import 'package:vocabulaire/core/widgets/label_text_field.dart';
import 'package:vocabulaire/core/widgets/language_picker_view.dart';
import 'package:vocabulaire/core/widgets/section_title.dart';
import 'package:vocabulaire/core/widgets/header_text_button.dart';

/// Step 2 of the box-creation flow: title, description and languages (only
/// for vocabulary boxes), then creates the [VocabularyBox].
class CreateBoxDetailView extends StatefulWidget {
  final BoxDraft draft;

  const CreateBoxDetailView({super.key, required this.draft});

  @override
  State<CreateBoxDetailView> createState() => _CreateBoxDetailViewState();
}

class _CreateBoxDetailViewState extends State<CreateBoxDetailView> {
  final BoxRepository _boxRepository = BoxRepository();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  late AppLocalizations _l10n;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.draft.name;
    _descController.text = widget.draft.description;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l10n = AppLocalizations.of(context)!;
  }

  bool get _isEditing => widget.draft.id != null;

  Future<void> _pickLanguage(
    String title,
    String? selected,
    ValueChanged<String> choose,
  ) async {
    final result = await pickLanguage(
      context,
      title: title,
      backLabel: _l10n.createBoxNavTitle,
      selectedCode: selected,
    );
    if (result == null || !mounted) return;
    setState(() => choose(result));
  }

  Future<void> _pickSourceLanguage() => _pickLanguage(
    _l10n.createBoxSourceLanguagePickerTitle,
    widget.draft.sourceLanguage,
    (code) => widget.draft.sourceLanguage = code,
  );

  Future<void> _pickTargetLanguage() => _pickLanguage(
    _l10n.createBoxTargetLanguagePickerTitle,
    widget.draft.targetLanguage,
    (code) => widget.draft.targetLanguage = code,
  );

  Future<void> _onFinish() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      await showAppNotice(
        context: context,
        title: _l10n.commonError,
        message: _l10n.createBoxNameEmpty,
      );
      return;
    }

    widget.draft
      ..name = name
      ..description = _descController.text.trim();

    if (_isEditing) {
      _boxRepository.applyDraft(widget.draft);
      Navigator.of(context).pop();
      return;
    }

    try {
      final box = await _boxRepository.createBox(widget.draft);
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop((box: box, key: box.id));
    } on AppException catch (e) {
      if (!mounted) return;
      await context.showAppError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isVocabulary = widget.draft.type == GroupType.vocabulary;

    return AppScaffold(
      backLabel: _l10n.back,
      actions: [
        HeaderTextButton(label: "${_l10n.finish} →", onPressed: _onFinish),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabelTextField(
                      label: _l10n.createBoxTitleLabel.toUpperCase(),
                      textField: AppTextField(
                        controller: _nameController,
                        style: AppTypography.headlineSerif,
                        placeholder: _l10n.createBoxTitleHint,
                        maxLength: FieldLimits.boxName,
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sectionGap),
                    LabelTextField(
                      label: _l10n.createBoxDescriptionLabel.toUpperCase(),
                      textField: AppTextField(
                        controller: _descController,
                        style: AppTypography.serifValue,
                        placeholder: _l10n.createBoxDescriptionHint,
                        maxLines: 3,
                        maxLength: FieldLimits.boxDescription,
                      ),
                    ),
                    if (isVocabulary && widget.draft.groupId == null) ...[
                      const SizedBox(height: AppSpacing.sectionGap),
                      SectionTitle(text: _l10n.language),
                      const SizedBox(height: AppSpacing.gapSmall),
                      KeyValueRowGroup(
                        children: [
                          KeyValueRow.value(
                            label: _l10n.createBoxSourceLanguageLabel,
                            value: AppLanguage.labelFor(
                              widget.draft.sourceLanguage,
                              _l10n,
                            ),
                            onTap: _pickSourceLanguage,
                          ),
                          KeyValueRow.value(
                            label: _l10n.createBoxTargetLanguageLabel,
                            value: AppLanguage.labelFor(
                              widget.draft.targetLanguage,
                              _l10n,
                            ),
                            onTap: _pickTargetLanguage,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
