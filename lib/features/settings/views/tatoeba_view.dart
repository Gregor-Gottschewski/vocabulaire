import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';

import 'package:vocabulaire/core/services/external_links.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/core/widgets/app_scaffold.dart';
import 'package:vocabulaire/core/widgets/text_link_button.dart';

/// Explains the use of Tatoeba and links to its terms of use.
class TatoebaView extends StatelessWidget {
  const TatoebaView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return AppScaffold(
      backLabel: l10n.settingsLicenses,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tatoeba',
              style: AppTypography.headlineSerif.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.gapSmall),
            Text(
              l10n.tatoebaDescription,
              style: AppTypography.bodySans.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            TextLinkButton(
              label: l10n.tatoebaTermsOfUse,
              onPressed: ExternalLinks.openTatoebaTerms,
            ),
          ],
        ),
      ),
    );
  }
}
