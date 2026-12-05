import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';

import 'package:vocabulaire/features/boxes/controllers/box_controller.dart';
import 'package:vocabulaire/features/import_export/controllers/export_controller.dart';
import 'package:vocabulaire/features/settings/controllers/settings_controller.dart';
import 'package:vocabulaire/features/settings/models/app_settings.dart';
import 'package:vocabulaire/features/auth/services/auth_service.dart';
import 'package:vocabulaire/features/boxes/services/box_sync_service.dart';
import 'package:vocabulaire/features/import_export/services/export_share_service.dart';
import 'package:vocabulaire/features/subscription/services/usage_service.dart';
import 'package:vocabulaire/core/theme/app_page_route.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/features/auth/views/change_email_view.dart';
import 'package:vocabulaire/features/auth/views/change_password_view.dart';
import 'package:vocabulaire/features/auth/views/delete_account_view.dart';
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
  final SettingsController _controller = SettingsController();
  final BoxController _boxController = BoxController();
  final BoxSyncService _boxSync = BoxSyncService.instance;
  final UsageService _usage = UsageService.instance;
  late AppLocalizations _l10n;
  bool _cardAnimations = true;
  ListeningMode _listeningInReview = ListeningMode.sometimes;
  bool _hasConnectivity = true;
  bool _isExportingAll = false;
  String? _versionLabel;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  StreamSubscription<AppSettings?>? _settingsSubscription;

  @override
  void initState() {
    super.initState();
    _initSettings();
    _settingsSubscription = _controller.watch().listen((_) => _initSettings());
    _initConnectivity();
    _initVersion();
    _boxSync.listenable.addListener(_onSyncChanged);
    _usage.listenable.addListener(_onSyncChanged);
  }

  @override
  void dispose() {
    _boxSync.listenable.removeListener(_onSyncChanged);
    _usage.listenable.removeListener(_onSyncChanged);
    _connectivitySubscription?.cancel();
    _settingsSubscription?.cancel();
    super.dispose();
  }

  void _onSyncChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _initVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() => _versionLabel = '${info.version} (${info.buildNumber})');
    }
  }

  Future<void> _initConnectivity() async {
    final result = await Connectivity().checkConnectivity();
    _onConnectivityChanged(result);
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
      _onConnectivityChanged,
    );
  }

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    final hasConnectivity = results.any(
      (result) => result != ConnectivityResult.none,
    );
    if (mounted) setState(() => _hasConnectivity = hasConnectivity);
  }

  String get _syncStatusLabel {
    if (!_hasConnectivity || _boxSync.isFromCache) {
      return _l10n.settingsSyncStatusOffline;
    }
    if (_boxSync.hasPendingWrites) return _l10n.settingsSyncStatusSyncing;
    return _l10n.settingsSyncStatusSynced;
  }

  String get _vocabularyUsageLabel {
    final usage = _usage.listenable.value;
    return _l10n.settingsVocabularyUsageValue(
      usage.vocabularyCountOnline,
      usage.vocabularyLimit,
    );
  }

  String get _audioUsageLabel {
    final usedBytes = _usage.listenable.value.audioBytesUsed;
    final percent = (usedBytes / UsageService.audioStorageLimitBytes * 100)
        .round();
    return _l10n.settingsAudioUsageValue(percent);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l10n = AppLocalizations.of(context)!;
  }

  /// Initialize settings to set UI to correct state.
  Future<void> _initSettings() async {
    if (!mounted) return;
    setState(() {
      _cardAnimations = _controller.getCardAnimations();
      _listeningInReview = _controller.getListeningInReview();
    });
  }

  /// Update card animation setting.
  Future<void> _setCardAnimations(bool value) async {
    setState(() => _cardAnimations = value);
    await _controller.setCardAnimations(value);
  }

  /// Update listening-in-review setting.
  Future<void> _setListeningInReview(ListeningMode value) async {
    setState(() => _listeningInReview = value);
    await _controller.setListeningInReview(value);
  }

  String _listeningLabel(ListeningMode mode) => switch (mode) {
    ListeningMode.always => _l10n.settingsListeningAlways,
    ListeningMode.sometimes => _l10n.settingsListeningSometimes,
    ListeningMode.never => _l10n.settingsListeningNever,
  };

  /// Exports all boxes as `.vocab` files grouped into a single ZIP archive
  Future<void> _exportAllBoxes() async {
    final boxes = _boxController.boxes;
    if (boxes.isEmpty) return;

    final includeProgress = await context.confirmExportProgress();
    if (!mounted || includeProgress == AppDialogActionResult.cancel) return;

    await context.exportAndShare(
      export: () => ExportController.exportAllBoxes(
        boxes,
        includeProgress: includeProgress == AppDialogActionResult.yes,
      ),
      title: _l10n.settingsExportAll,
      onStart: () => setState(() => _isExportingAll = true),
      onFinish: () {
        if (mounted) setState(() => _isExportingAll = false);
      },
    );
  }

  Future<void> _openGithub() async {
    final uri = Uri.parse(
      'https://github.com/Gregor-Gottschewski/vocabulaire/',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openPrivacyPolicy() async {
    final languageCode = Localizations.localeOf(context).languageCode;
    final uri = Uri.parse(
      languageCode == 'de'
          ? 'https://gregor-gottschewski.github.io/vocabulaire/de/datenschutz/'
          : 'https://gregor-gottschewski.github.io/vocabulaire/privacy/',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openSubscriptionManagement() async {
    final uri = Uri.parse('https://apps.apple.com/account/subscriptions');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _confirmSignOut() async {
    await showAppDialog(
      context: context,
      title: _l10n.settingsSignOutConfirmTitle,
      actions: [
        AppDialogAction(label: _l10n.commonCancel, onPressed: () {}),
        AppDialogAction(
          label: _l10n.settingsSignOut,
          destructive: true,
          onPressed: () => AuthService.instance.signOut(),
        ),
      ],
    );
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
                  value: _cardAnimations,
                  onChanged: _setCardAnimations,
                ),
                KeyValueRow.dropDown<ListeningMode>(
                  label: _l10n.settingsListeningInReview,
                  value: _listeningInReview,
                  values: ListeningMode.values,
                  labelOf: _listeningLabel,
                  onChanged: _setListeningInReview,
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.sectionGap),

            KeyValueRowGroup(
              title: _l10n.settingsSectionPremiumFeatures,
              children: [
                if (_usage.listenable.value.isPremium) ...[
                  KeyValueRow.value(
                    label: _l10n.settingsSyncStatus,
                    value: _syncStatusLabel,
                  ),
                  KeyValueRow.value(
                    label: _l10n.settingsVocabularyUsage,
                    value: _vocabularyUsageLabel,
                  ),
                  KeyValueRow.value(
                    label: _l10n.settingsAudioUsage,
                    value: _audioUsageLabel,
                  ),
                  KeyValueRow.submenu(
                    context,
                    label: _l10n.settingsManageSubscription,
                    onTap: _openSubscriptionManagement,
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
                  onTap: (_isExportingAll || _boxController.boxes.isEmpty)
                      ? null
                      : _exportAllBoxes,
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
                  onPressed: () => showLicensePage(
                    context: context,
                    applicationName: 'Vocabulaire',
                    applicationVersion: _versionLabel,
                  ),
                ),
                const SizedBox(width: AppSpacing.gapMedium),
                TextLinkButton(
                  label: _l10n.settingsPrivacyPolicy,
                  onPressed: _openPrivacyPolicy,
                ),
              ],
            ),

            TextLinkButton(label: _l10n.settingsGithub, onPressed: _openGithub),

            const SizedBox(height: AppSpacing.gapMedium),

            if (_versionLabel != null) ...[
              Center(
                child: Text(
                  "${_l10n.settingsVersion} ${_versionLabel!}",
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
