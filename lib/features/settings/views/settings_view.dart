import 'package:vocabulaire/core/services/external_links.dart';
import 'package:vocabulaire/features/settings/controllers/settings_view_controller.dart';

import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';

import 'package:vocabulaire/features/import_export/services/box_export_service.dart';
import 'package:vocabulaire/features/settings/models/app_settings.dart';
import 'package:vocabulaire/features/auth/services/auth_service.dart';
import 'package:vocabulaire/features/import_export/widgets/export_share.dart';
import 'package:vocabulaire/core/theme/app_page_route.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/features/auth/views/change_email_view.dart';
import 'package:vocabulaire/features/auth/views/change_password_view.dart';
import 'package:vocabulaire/features/auth/views/delete_account_view.dart';
import 'package:vocabulaire/features/settings/views/licenses_view.dart';
import 'package:vocabulaire/features/subscription/views/subscription_view.dart';
import 'package:vocabulaire/core/widgets/app_dialog.dart';
import 'package:vocabulaire/core/widgets/app_scaffold.dart';
import 'package:vocabulaire/core/widgets/key_value_row.dart';
import 'package:vocabulaire/core/widgets/text_link_button.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final SettingsViewController _controller = SettingsViewController();
  late AppLocalizations _l10n;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onControllerChanged() => setState(() {});

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l10n = AppLocalizations.of(context)!;
  }

  String get _syncStatusLabel => switch (_controller.syncStatus) {
    SyncStatus.offline => _l10n.settingsSyncStatusOffline,
    SyncStatus.syncing => _l10n.settingsSyncStatusSyncing,
    SyncStatus.synced => _l10n.settingsSyncStatusSynced,
  };

  String _listeningLabel(ListeningMode mode) => switch (mode) {
    ListeningMode.always => _l10n.settingsListeningAlways,
    ListeningMode.sometimes => _l10n.settingsListeningSometimes,
    ListeningMode.never => _l10n.settingsListeningNever,
  };

  /// Exports all boxes as `.vocab` files grouped into a single ZIP archive
  Future<void> _exportAllBoxes() async {
    final boxes = _controller.boxes;
    if (boxes.isEmpty) return;

    final includeProgress = await context.confirmExportProgress();
    if (!mounted || includeProgress == AppDialogActionResult.cancel) return;

    await context.exportAndShare(
      export: () => BoxExportService.exportAllBoxes(
        boxes,
        includeProgress: includeProgress == AppDialogActionResult.yes,
      ),
      title: _l10n.settingsExportAll,
      onStart: () => _controller.isExporting = true,
      onFinish: () => _controller.isExporting = false,
    );
  }

  Future<void> _openPrivacyPolicy() => ExternalLinks.openPrivacyPolicy(
    Localizations.localeOf(context).languageCode,
  );

  Future<void> _confirmSignOut() async {
    final confirmed = await showAppConfirm(
      context: context,
      title: _l10n.settingsSignOutConfirmTitle,
      confirmLabel: _l10n.settingsSignOut,
    );
    if (confirmed) await AuthService.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppScaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _l10n.settingsTitle,
              style: AppTypography.headlineSerif.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),

            KeyValueRowGroup(
              title: _l10n.settingsSectionUserExperience,
              children: [
                KeyValueRow.toggle(
                  label: _l10n.settingsCardAnimations,
                  value: _controller.cardAnimations,
                  onChanged: _controller.setCardAnimations,
                ),
                KeyValueRow.dropDown<ListeningMode>(
                  label: _l10n.settingsListeningInReview,
                  value: _controller.listeningInReview,
                  values: ListeningMode.values,
                  labelOf: _listeningLabel,
                  onChanged: _controller.setListeningInReview,
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.sectionGap),

            KeyValueRowGroup(
              title: _l10n.settingsSectionPremiumFeatures,
              children: [
                if (_controller.isPremium) ...[
                  KeyValueRow.value(
                    label: _l10n.settingsSyncStatus,
                    value: _syncStatusLabel,
                  ),
                  KeyValueRow.value(
                    label: _l10n.settingsVocabularyUsage,
                    value: _l10n.settingsVocabularyUsageValue(
                      _controller.usage.vocabularyCountOnline,
                      _controller.usage.vocabularyLimit,
                    ),
                  ),
                  KeyValueRow.value(
                    label: _l10n.settingsAudioUsage,
                    value: _l10n.settingsAudioUsageValue(
                      _controller.audioUsagePercent,
                    ),
                  ),
                  KeyValueRow.submenu(
                    context,
                    label: _l10n.settingsManageSubscription,
                    onTap: ExternalLinks.openSubscriptionManagement,
                  ),
                ] else ...[
                  KeyValueRow.submenu(
                    context,
                    label: _l10n.settingsUpgradeToPremium,
                    onTap: () => Navigator.of(context).push(
                      AppPageRoute(builder: (_) => const SubscriptionView()),
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: AppSpacing.sectionGap),
            KeyValueRowGroup(
              title: _l10n.settingsSectionYourContent,
              children: [
                KeyValueRow.submenu(
                  context,
                  label: _l10n.settingsExportAll,
                  onTap: _controller.canExport ? _exportAllBoxes : null,
                ),
                KeyValueRow.submenu(
                  context,
                  label: _l10n.settingsChangeEmail,
                  onTap: () => Navigator.of(
                    context,
                  ).push(AppPageRoute(builder: (_) => const ChangeEmailView())),
                ),
                KeyValueRow.submenu(
                  context,
                  label: _l10n.settingsChangePassword,
                  onTap: () => Navigator.of(context).push(
                    AppPageRoute(builder: (_) => const ChangePasswordView()),
                  ),
                ),
                KeyValueRow.submenu(
                  context,
                  label: _l10n.settingsSignOut,
                  onTap: _confirmSignOut,
                ),
                KeyValueRow.submenu(
                  context,
                  label: _l10n.settingsAccountDeletion,
                  color: colors.danger,
                  onTap: () => Navigator.of(context).push(
                    AppPageRoute(builder: (_) => const DeleteAccountView()),
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.sectionGap),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextLinkButton(
                  label: _l10n.settingsLicenses,
                  onPressed: () => Navigator.of(context).push(
                    AppPageRoute(
                      builder: (_) =>
                          LicensesView(versionLabel: _controller.versionLabel),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.gapMedium),
                TextLinkButton(
                  label: _l10n.settingsPrivacyPolicy,
                  onPressed: _openPrivacyPolicy,
                ),
              ],
            ),

            TextLinkButton(
              label: _l10n.settingsGithub,
              onPressed: ExternalLinks.openGithub,
            ),

            const SizedBox(height: AppSpacing.gapMedium),

            if (_controller.versionLabel != null) ...[
              Center(
                child: Text(
                  "${_l10n.settingsVersion} ${_controller.versionLabel}",
                  style: AppTypography.labelSans,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
