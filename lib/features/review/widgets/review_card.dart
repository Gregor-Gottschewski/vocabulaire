import 'package:auto_size_text/auto_size_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/core/widgets/primary_action_button.dart';
import 'package:vocabulaire/core/widgets/text_link_button.dart';
import 'package:vocabulaire/features/review/models/reviewable_item.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';

/// Question side of a card, with the answer unfolding below it.
class ReviewCard extends StatelessWidget {
  final ReviewableItem item;
  final bool isVocabularyBox;
  final bool reversed;
  final bool flipped;

  /// Card shows only a play button instead of the question text.
  final bool listeningOnly;
  final Animation<double> flipAnimation;
  final VoidCallback onReveal;
  final VoidCallback? onPlay;

  const ReviewCard({
    super.key,
    required this.item,
    required this.isVocabularyBox,
    required this.reversed,
    required this.flipped,
    required this.listeningOnly,
    required this.flipAnimation,
    required this.onReveal,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    final showBackLabel = isVocabularyBox
        ? l10n.reviewShowTranslation
        : l10n.reviewShowBack;
    final current = item;
    final example = current is VocabularyItem ? current.vocabulary.example : '';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          child: listeningOnly
              ? Center(
                  child: PrimaryActionButton(
                    label: l10n.reviewPlayToListen,
                    onPressed: onPlay,
                    fillWidth: false,
                  ),
                )
              : AutoSizeText(
                  reversed ? item.backText : item.frontText,
                  textAlign: TextAlign.center,
                  style: AppTypography.headlineSerif.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
        ),
        if (!flipped) ...[
          const SizedBox(height: AppSpacing.sectionGap),
          TextLinkButton(label: showBackLabel, onPressed: onReveal),
        ],
        SizeTransition(
          sizeFactor: CurvedAnimation(
            parent: flipAnimation,
            curve: Curves.easeOut,
          ),
          alignment: Alignment.topCenter,
          child: FadeTransition(
            opacity: flipAnimation,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sectionGap),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: AppSpacing.hairline,
                    color: colors.borderStrong,
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                  SizedBox(
                    width: double.infinity,
                    child: AutoSizeText(
                      reversed ? item.frontText : item.backText,
                      textAlign: TextAlign.center,
                      style: AppTypography.headlineSerif.copyWith(
                        fontSize: 22,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  if (example.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.gapMedium),
                    Text(
                      l10n.reviewExample(example),
                      textAlign: TextAlign.center,
                      style: AppTypography.labelSans.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
