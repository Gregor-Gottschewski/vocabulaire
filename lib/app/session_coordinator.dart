import 'dart:ui';

import 'package:vocabulaire/features/auth/services/local_ownership_service.dart';
import 'package:vocabulaire/features/boxes/services/box_sync_service.dart';
import 'package:vocabulaire/features/groups/services/group_sync_service.dart';
import 'package:vocabulaire/features/settings/services/settings_sync_service.dart';
import 'package:vocabulaire/features/subscription/services/subscription_service.dart';
import 'package:vocabulaire/features/subscription/services/usage_service.dart';
import 'package:vocabulaire/features/vocabulary/services/audio_upload_queue_service.dart';

/// A service which only runs for a signed-in account.
class SessionService {
  const SessionService({
    required this.attach,
    required this.detach,
    this.pausable = true,
  });

  final VoidCallback attach;
  final VoidCallback detach;

  /// Whether the service is stopped while the app is paused or the user
  /// changes.
  final bool pausable;
}

/// Starts and stops the services of the signed-in account.
class SessionCoordinator {
  SessionCoordinator({List<SessionService>? services, VoidCallback? onSignedIn})
    : _services = services ?? _appServices(),
      // TODO(2.0): remove legacy ownerUid migration
      _onSignedIn =
          onSignedIn ?? LocalOwnershipService.instance.adoptLegacyGroups;

  final List<SessionService> _services;
  final VoidCallback _onSignedIn;

  static List<SessionService> _appServices() => [
    SessionService(
      attach: BoxSyncService.instance.attach,
      detach: BoxSyncService.instance.detach,
    ),
    SessionService(
      attach: GroupSyncService.instance.attach,
      detach: GroupSyncService.instance.detach,
    ),
    SessionService(
      attach: UsageService.instance.attach,
      detach: UsageService.instance.detach,
    ),
    SessionService(
      attach: AudioUploadQueueService.instance.attach,
      detach: AudioUploadQueueService.instance.detach,
    ),
    // Keeps listening, as purchases may complete in the background.
    SessionService(
      attach: SubscriptionService.instance.attach,
      detach: SubscriptionService.instance.detach,
      pausable: false,
    ),
    SessionService(
      attach: SettingsSyncService.instance.attach,
      detach: SettingsSyncService.instance.detach,
    ),
  ];

  Iterable<SessionService> get _pausable => _services.where((s) => s.pausable);

  /// Restarts the services for a changed user.
  void userChanged({required bool signedIn}) {
    pause();
    if (!signedIn) return;
    _onSignedIn();
    for (final service in _services) {
      service.attach();
    }
  }

  void pause() {
    for (final service in _pausable) {
      service.detach();
    }
  }

  void resume() {
    for (final service in _pausable) {
      service.attach();
    }
  }

  void dispose() {
    for (final service in _services) {
      service.detach();
    }
  }
}
