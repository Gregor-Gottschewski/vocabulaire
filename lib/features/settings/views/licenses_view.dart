import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';

import 'package:vocabulaire/core/theme/app_page_route.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/core/widgets/app_scaffold.dart';
import 'package:vocabulaire/core/widgets/key_value_row.dart';
import 'package:vocabulaire/features/settings/views/tatoeba_view.dart';

/// Entry point to the open source licenses and the Tatoeba notice.
class LicensesView extends StatelessWidget {
  final String? versionLabel;

  const LicensesView({super.key, this.versionLabel});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppScaffold(
      backLabel: l10n.settingsTitle,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.settingsLicenses,
              style: AppTypography.headlineSerif.copyWith(
                color: context.colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            KeyValueRowGroup(
              children: [
                KeyValueRow.submenu(
                  context,
                  label: l10n.licensesOpenSource,
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'Vocabulaire',
                    applicationVersion: versionLabel,
                  ),
                ),
                KeyValueRow.submenu(
                  context,
                  label: 'Tatoeba',
                  onTap: () => Navigator.of(
                    context,
                  ).push(AppPageRoute(builder: (_) => const TatoebaView())),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
