import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/core/widgets/section_title.dart';
import 'package:vocabulaire/features/vocabulary/models/vocabulary.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';

/// Review statistics of a vocabulary.
class VocabularyStats extends StatelessWidget {
  final Vocabulary vocabulary;

  const VocabularyStats({super.key, required this.vocabulary});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTypography.bodySans.copyWith(
      color: context.colors.textSecondary,
    );
    final card = vocabulary.card;
    final due = card.due.isAfter(DateTime.now())
        ? DateFormat.yMd(
            Localizations.localeOf(context).toString(),
          ).add_Hm().format(card.due.toLocal())
        : l10n.editVocabOverdue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(text: l10n.editVocabStats),
        const SizedBox(height: AppSpacing.gapMedium),
        Text(l10n.editVocabDue(due), style: style),
        if (card.difficulty != null)
          Text(
            l10n.editVocabDifficulty(card.difficulty!.toStringAsFixed(2)),
            style: style,
          ),
        if (card.stability != null)
          Text(
            l10n.editVocabStability(card.stability!.toStringAsFixed(2)),
            style: style,
          ),
      ],
    );
  }
}
