import 'dart:async';
import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:vocabulaire/features/auth/services/auth_service.dart';

import 'package:vocabulaire/features/vocabulary/models/vocabulary.dart';
import 'package:vocabulaire/core/errors/app_exception.dart';
import 'package:vocabulaire/core/services/app_paths.dart';
import 'package:vocabulaire/features/subscription/services/usage_service.dart';
import 'package:vocabulaire/features/vocabulary/services/audio_upload_queue_service.dart';
import 'package:vocabulaire/features/vocabulary/services/vocabulary_sync_service.dart';

/// Syncs vocabulary audio recordings (`{vocabId}.m4a` or `{vocabId}.mp3`) between Firebase
/// Storage and local storage.
class AudioSyncService {
  AudioSyncService._();

  static final AudioSyncService instance = AudioSyncService._();

  bool get _isPremium => UsageService.instance.listenable.value.isPremium;

  final FirebaseFunctions _functions = FirebaseFunctions.instanceFor(
    region: 'europe-west1',
  );

  Reference? _audioRef(
    String groupId,
    String boxId,
    String vocabId,
    String extension,
  ) {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseStorage.instance.ref(
      'users/$uid/groups/$groupId/boxes/$boxId/audios/$vocabId$extension',
    );
  }

  /// Uploads the local audio recording for [vocabId] and marks it
  /// as synced in Firestore on success.
  ///
  /// Throws [AppException] with [AppError.audioStorageLimitReached] if the
  /// upload would exceed the user's storage quota. Other failures (network,
  /// permission) are logged and rethrown, so that the upload queue keeps the
  /// entry and retries it.
  Future<void> uploadAudio(String groupId, String boxId, String vocabId) async {
    if (!_isPremium) return;

    final file = AppPaths.audioFile(vocabId);
    if (!file.existsSync()) return;

    final extension = p.extension(file.path);
    final ref = _audioRef(groupId, boxId, vocabId, extension);
    if (ref == null) return;

    final fileSize = await file.length();
    final usage = UsageService.instance.listenable.value;
    if (usage.audioBytesUsed + fileSize > UsageService.audioStorageLimitBytes) {
      throw AppException(AppError.audioStorageLimitReached);
    }

    try {
      await _functions.httpsCallable('reserveAudioUpload').call({
        'groupId': groupId,
        'boxId': boxId,
        'vocabId': vocabId,
        'sizeBytes': fileSize,
        'extension': extension.substring(1),
      });
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'resource-exhausted') {
        throw AppException(AppError.audioStorageLimitReached);
      }
      if (e.code == 'not-found' || e.code == 'permission-denied') {
        debugPrint('AudioSyncService: dropping upload for $vocabId: $e');
        return;
      }
      debugPrint('AudioSyncService: reservation failed for $vocabId: $e');
      rethrow;
    }

    try {
      await ref.putFile(file);
    } on FirebaseException catch (e) {
      debugPrint('AudioSyncService: upload failed for $vocabId: $e');
      rethrow;
    }
    await VocabularySyncService.instance.setAudioSynced(
      groupId,
      boxId,
      vocabId,
      true,
    );
  }

  /// Makes sure the recording of [vocabId] is stored locally, for Premium and
  /// other users alike. Does nothing if there is no remote recording.
  ///
  /// Throws [AppException] with [AppError.audioDownloadFailed] if it exists
  /// but could not be downloaded.
  Future<void> fetchAudio(String groupId, String boxId, String vocabId) async {
    if (AppPaths.audioFile(vocabId).existsSync()) return;
    if (AuthService.instance.currentUser == null) {
      throw AppException(AppError.audioDownloadFailed);
    }

    try {
      await _downloadAny(groupId, boxId, vocabId);
    } on FirebaseException catch (e) {
      throw AppException(AppError.audioDownloadFailed, details: e);
    } on FileSystemException catch (e) {
      throw AppException(AppError.audioDownloadFailed, details: e);
    }
  }

  /// Downloads the recording with whichever extension it has online.
  /// Returns false if there is none. Other failures are thrown.
  Future<bool> _downloadAny(
    String groupId,
    String boxId,
    String vocabId,
  ) async {
    for (final extension in AppPaths.audioExtensions) {
      final ref = _audioRef(groupId, boxId, vocabId, extension);
      if (ref == null) return false;
      try {
        await _download(
          ref,
          File(AppPaths.audioFilePath(vocabId, extension: extension)),
        );
        return true;
      } on FirebaseException catch (e) {
        if (e.code != 'object-not-found') rethrow;
      }
    }
    return false;
  }

  /// Downloads the remote audio recording for [vocabId] in the background,
  /// unless it already exists locally.
  Future<void> _downloadAudio(
    String groupId,
    String boxId,
    String vocabId,
  ) async {
    if (!_isPremium) return;

    if (AppPaths.audioFile(vocabId).existsSync()) return;

    try {
      final found = await _downloadAny(groupId, boxId, vocabId);
      if (!found) {
        await VocabularySyncService.instance.setAudioSynced(
          groupId,
          boxId,
          vocabId,
          false,
        );
      }
    } on FirebaseException catch (e) {
      debugPrint('AudioSyncService: download failed for $vocabId: $e');
    } on FileSystemException catch (e) {
      debugPrint('AudioSyncService: download failed for $vocabId: $e');
    }
  }

  /// Downloads into a separate file first, so that an interrupted download is
  /// never mistaken for the recording.
  Future<void> _download(Reference ref, File file) async {
    final partial = File('${file.path}.${const Uuid().v4()}.part');
    try {
      await ref.writeToFile(partial);
      await partial.rename(file.path);
    } finally {
      if (await partial.exists()) await partial.delete();
    }
  }

  /// Deletes the remote audio recording for [vocabId], if any.
  Future<void> deleteAudio(String groupId, String boxId, String vocabId) async {
    for (final extension in AppPaths.audioExtensions) {
      final ref = _audioRef(groupId, boxId, vocabId, extension);
      if (ref == null) return;

      try {
        await ref.delete();
      } on FirebaseException catch (e) {
        if (e.code == 'object-not-found') continue;
        debugPrint('AudioSyncService: delete failed for $vocabId: $e');
      }
    }
  }

  /// Downloads audio for every vocabulary in [vocabularies].
  void syncBoxAudio(
    String groupId,
    String boxId,
    List<Vocabulary> vocabularies,
  ) {
    if (!_isPremium) return;
    final queue = AudioUploadQueueService.instance;
    for (final vocabulary in vocabularies) {
      if (!vocabulary.audioSynced) {
        if (AppPaths.audioFile(vocabulary.id).existsSync() &&
            !queue.isQueued(vocabulary.id)) {
          queue.enqueue(groupId, boxId, vocabulary.id);
        }
        continue;
      }
      if (AppPaths.audioFile(vocabulary.id).existsSync()) continue;
      unawaited(_downloadAudio(groupId, boxId, vocabulary.id));
    }
  }
}
