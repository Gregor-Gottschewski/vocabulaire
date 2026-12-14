import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/core/models/field_limits.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/core/widgets/app_text_field.dart';
import 'package:vocabulaire/core/widgets/section_title.dart';
import 'package:vocabulaire/core/widgets/text_link_button.dart';
import 'package:vocabulaire/features/vocabulary/controllers/vocabulary_editor_controller.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';

/// The conjugation rows of the edited vocabulary.
class ConjugationEditor extends StatelessWidget {
  final VocabularyEditorController editor;

  const ConjugationEditor({super.key, required this.editor});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(text: l10n.editVocabConjugationSection),
        const SizedBox(height: AppSpacing.gapMedium),
        for (final row in editor.conjugations) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 2,
                child: AppTextField(
                  controller: row.temps,
                  placeholder: l10n.editVocabConjugationTempsHint,
                  maxLength: FieldLimits.conjugationTemps,
                ),
              ),
              const SizedBox(width: AppSpacing.gapSmall),
              Expanded(
                flex: 3,
                child: AppTextField(
                  controller: row.forms,
                  placeholder: l10n.editVocabConjugationFormsHint,
                  maxLength: FieldLimits.conjugationForms,
                ),
              ),
              Transform.translate(
                offset: const Offset(AppSpacing.gapMedium, 0),
                child: TextLinkButton(
                  label: l10n.boxDetailDelete,
                  color: colors.danger,
                  onPressed: () => editor.removeConjugation(row.id),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gapSmall),
        ],
        TextLinkButton(
          label: l10n.editVocabConjugationAdd,
          onPressed: editor.canAddConjugation ? editor.addConjugation : null,
        ),
      ],
    );
  }
}
