import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/boxes/repositories/box_repository.dart';
import 'package:vocabulaire/features/boxes/services/box_sync_service.dart';
import 'package:vocabulaire/features/settings/controllers/settings_controller.dart';
import 'package:vocabulaire/features/settings/models/app_settings.dart';
import 'package:vocabulaire/features/subscription/services/usage_service.dart';

enum SyncStatus { offline, syncing, synced }

/// State of the settings page.
class SettingsViewController extends ChangeNotifier {
  SettingsViewController() {
    _settingsSubscription = _settings.watch().listen((_) => _notify());
    _boxSync.listenable.addListener(_notify);
    _usage.listenable.addListener(_notify);
    unawaited(_initConnectivity());
    unawaited(_initVersion());
  }

  final SettingsController _settings = SettingsController();
  final BoxRepository _boxes = BoxRepository();
  final BoxSyncService _boxSync = BoxSyncService.instance;
  final UsageService _usage = UsageService.instance;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  StreamSubscription<AppSettings?>? _settingsSubscription;
  bool _hasConnectivity = true;
  bool _isExporting = false;
  bool _disposed = false;
  String? _versionLabel;

  bool get cardAnimations => _settings.getCardAnimations();

  ListeningMode get listeningInReview => _settings.getListeningInReview();

  String? get versionLabel => _versionLabel;

  bool get isPremium => _usage.listenable.value.isPremium;

  UsageInfo get usage => _usage.listenable.value;

  int get audioUsagePercent =>
      (usage.audioBytesUsed / UsageService.audioStorageLimitBytes * 100)
          .round();

  SyncStatus get syncStatus {
    if (!_hasConnectivity || _boxSync.isFromCache) return SyncStatus.offline;
    if (_boxSync.hasPendingWrites) return SyncStatus.syncing;
    return SyncStatus.synced;
  }

  List<VocabularyBox> get boxes => _boxes.boxes;

  bool get isExporting => _isExporting;

  bool get canExport => !_isExporting && boxes.isNotEmpty;

  set isExporting(bool value) {
    _isExporting = value;
    _notify();
  }

  Future<void> setCardAnimations(bool value) async {
    final stored = _settings.setCardAnimations(value);
    _notify();
    await stored;
  }

  Future<void> setListeningInReview(ListeningMode value) async {
    final stored = _settings.setListeningInReview(value);
    _notify();
    await stored;
  }

  Future<void> _initVersion() async {
    final info = await PackageInfo.fromPlatform();
    _versionLabel = '${info.version} (${info.buildNumber})';
    _notify();
  }

  Future<void> _initConnectivity() async {
    _onConnectivityChanged(await Connectivity().checkConnectivity());
    if (_disposed) return;
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
      _onConnectivityChanged,
    );
  }

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    _hasConnectivity = results.any((r) => r != ConnectivityResult.none);
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _boxSync.listenable.removeListener(_notify);
    _usage.listenable.removeListener(_notify);
    _connectivitySubscription?.cancel();
    _settingsSubscription?.cancel();
    super.dispose();
  }
}
