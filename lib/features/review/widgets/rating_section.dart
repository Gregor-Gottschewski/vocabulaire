import 'package:fsrs/fsrs.dart' hide State;
import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/core/widgets/text_link_button.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';

/// Revert, skip and rating buttons of a review session.
class RatingSection extends StatelessWidget {
  final ValueChanged<Rating> onRate;
  final VoidCallback onSkip;

  /// Null if there is nothing to revert.
  final VoidCallback? onRevert;

  const RatingSection({
    super.key,
    required this.onRate,
    required this.onSkip,
    required this.onRevert,
  });

  Widget _offsetLeft(Widget child) => Transform.translate(
    offset: const Offset(-AppSpacing.gapMedium, 0),
    child: child,
  );

  Widget _offsetRight(Widget child) => Transform.translate(
    offset: const Offset(AppSpacing.gapMedium, 0),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _offsetLeft(
              TextLinkButton(label: l10n.reviewRevert, onPressed: onRevert),
            ),
            const Spacer(),
            _offsetRight(
              TextLinkButton(label: l10n.reviewSkip, onPressed: onSkip),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gapMedium),
        Row(
          children: [
            Expanded(
              child: _RatingButton(
                label: l10n.reviewAgain,
                color: colors.ratingAgain,
                textColor: colors.background,
                onPressed: () => onRate(Rating.again),
              ),
            ),
            const SizedBox(width: AppSpacing.gapSmall),
            Expanded(
              child: _RatingButton(
                label: l10n.reviewHard,
                color: colors.ratingHard,
                textColor: colors.background,
                onPressed: () => onRate(Rating.hard),
              ),
            ),
            const SizedBox(width: AppSpacing.gapSmall),
            Expanded(
              child: _RatingButton(
                label: l10n.reviewGood,
                color: colors.ratingGood,
                textColor: colors.background,
                onPressed: () => onRate(Rating.good),
              ),
            ),
            const SizedBox(width: AppSpacing.gapSmall),
            Expanded(
              child: _RatingButton(
                label: l10n.reviewEasy,
                color: colors.ratingEasy,
                textColor: colors.background,
                onPressed: () => onRate(Rating.easy),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RatingButton extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onPressed;

  const _RatingButton({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: Container(
          color: color,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.gapLarge),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySans.copyWith(
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
