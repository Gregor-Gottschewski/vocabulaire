import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';

/// Progress of a review session, with an action below it.
class ReviewHeader extends StatelessWidget {
  final int index;
  final int total;
  final Widget action;

  const ReviewHeader({
    super.key,
    required this.index,
    required this.total,
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: _ProgressBar(value: total == 0 ? 0.0 : index / total),
            ),
            const SizedBox(width: AppSpacing.gapMedium),
            Text(
              AppLocalizations.of(
                context,
              )!.reviewCard(total == 0 ? 0 : index + 1, total),
              style: AppTypography.captionSans.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gapSmall),
        // The row keeps centering actions at their own width, on the left.
        Row(children: [action]),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final double value;

  const _ProgressBar({required this.value});

  static const double _height = 3.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      height: _height,
      color: colors.borderSubtle,
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: value.clamp(0.0, 1.0),
        child: Container(height: _height, color: colors.highlight),
      ),
    );
  }
}
