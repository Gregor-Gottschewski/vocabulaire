import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/core/widgets/pill_toggle.dart';
import 'package:vocabulaire/features/boxes/widgets/daily_limit_stepper.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';

/// Lets the user change the daily limit of new cards, and returns the settings
/// once the sheet is closed.
Future<({bool enabled, int limit})> showDailyLimitSheet(
  BuildContext context, {
  required bool enabled,
  required int limit,
}) async {
  final l10n = AppLocalizations.of(context)!;

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: context.colors.background,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final colors = sheetContext.colors;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                AppSpacing.sectionGap,
                AppSpacing.pageHorizontal,
                AppSpacing.sectionGap,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.boxDetailDailyLimitEnable,
                          style: AppTypography.bodySans.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      PillToggle(
                        value: enabled,
                        onChanged: (v) => setSheetState(() => enabled = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                  Opacity(
                    opacity: enabled ? 1 : 0.35,
                    child: IgnorePointer(
                      ignoring: !enabled,
                      child: DailyLimitStepper(
                        value: limit,
                        onChanged: (v) => setSheetState(() => limit = v),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );

  return (enabled: enabled, limit: limit);
}
