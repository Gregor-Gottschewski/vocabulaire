import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';
import 'package:vocabulaire/features/review/models/review_session.dart';

import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/features/review/widgets/due_refresh_mixin.dart';

/// A flat, hairline-bordered row representing a box in a list.
class BoxTile extends StatefulWidget {
  final VocabularyBox box;
  final VoidCallback onTap;
  final List<Widget> trailingElements;

  const BoxTile({
    super.key,
    required this.box,
    required this.onTap,
    this.trailingElements = const <Widget>[],
  });

  @override
  State<BoxTile> createState() => _BoxTileState();
}

class _BoxTileState extends State<BoxTile> with DueRefreshMixin<BoxTile> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final colors = context.colors;
    final box = widget.box;

    scheduleDueRebuild(ReviewSession.reviewableItemsForBox(box));

    return Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: colors.borderSubtle,
                width: AppSpacing.hairline,
              ),
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.rowVertical),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      box.name,
                      style: AppTypography.bodySans.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.gapSmall),
                    Text(
                      box.description.isNotEmpty
                          ? box.description
                          : l10n.boxTileNoDescription,
                      style: AppTypography.captionSans.copyWith(
                        color: colors.textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              for (final element in widget.trailingElements) ...[
                const SizedBox(width: AppSpacing.gapMedium),
                element,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
