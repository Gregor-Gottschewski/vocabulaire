import 'dart:async';
import 'dart:io';

import 'package:vocabulaire/core/services/app_paths.dart';
import 'package:vocabulaire/features/vocabulary/models/vocabulary.dart';
import 'package:vocabulaire/features/vocabulary/services/audio_sync_service.dart';
import 'package:vocabulaire/features/vocabulary/services/audio_upload_queue_service.dart';
import 'package:vocabulaire/features/vocabulary/services/tts_service.dart';
import 'package:vocabulaire/features/vocabulary/services/vocabulary_sync_service.dart';

/// Single owner of vocabulary recordings: the local files, their pending
/// (not yet saved) counterparts and their online copies.
class VocabularyAudioService {
  VocabularyAudioService._();

  static final VocabularyAudioService instance = VocabularyAudioService._();

  AudioUploadQueueService get _queue => AudioUploadQueueService.instance;

  /// The recording of a vocabulary, whatever its extension is.
  File file(String vocabularyId) => AppPaths.audioFile(vocabularyId);

  /// Location for a new recording, which replaces an existing one.
  File newFile(String vocabularyId, {String extension = '.m4a'}) =>
      File(AppPaths.audioFilePath(vocabularyId, extension: extension));

  /// Location of a recording which is not yet saved.
  File pendingFile(String vocabularyId) => AppPaths.audioTempFile(vocabularyId);

  bool hasRecording(String vocabularyId) => file(vocabularyId).existsSync();

  /// Makes the pending recording the saved one.
  Future<void> commitPending(String vocabularyId) async {
    final pending = pendingFile(vocabularyId);
    if (!await pending.exists()) return;
    await deleteLocal(vocabularyId);
    await pending.copy(newFile(vocabularyId).path);
    await pending.delete();
  }

  Future<void> discardPending(String vocabularyId) =>
      _deleteIfExists(pendingFile(vocabularyId));

  /// Deletes the local recording only.
  Future<void> deleteLocal(String vocabularyId) async {
    for (final file in AppPaths.audioFiles(vocabularyId)) {
      await _deleteIfExists(file);
    }
  }

  Future<void> deleteLocalAll(Iterable<Vocabulary> vocabularies) async {
    for (final vocabulary in vocabularies) {
      await deleteLocal(vocabulary.id);
    }
  }

  /// Downloads every recording of [vocabularies] which only exists online.
  /// Has to succeed before their online copies get deleted.
  ///
  /// Throws an [AppException] if one of them could not be downloaded.
  Future<void> ensureLocal(
    String groupId,
    String boxId,
    Iterable<Vocabulary> vocabularies,
  ) async {
    final missing = vocabularies
        .where((v) => v.audioSynced && !hasRecording(v.id))
        .toList();
    const parallel = 3;
    for (var i = 0; i < missing.length; i += parallel) {
      await Future.wait(
        missing
            .skip(i)
            .take(parallel)
            .map(
              (v) => AudioSyncService.instance.fetchAudio(groupId, boxId, v.id),
            ),
      );
    }
  }

  /// Schedules the upload of the recording of an online vocabulary, if there
  /// is one.
  void enqueueUpload(String groupId, String boxId, String vocabularyId) {
    if (!hasRecording(vocabularyId)) return;
    _queue.enqueue(groupId, boxId, vocabularyId);
  }

  void cancelUpload(String vocabularyId) => _queue.cancel(vocabularyId);

  /// Removes the online copy of the recording of a vocabulary which itself
  /// stays.
  void deleteRemote(String groupId, String boxId, String vocabularyId) {
    cancelUpload(vocabularyId);
    unawaited(
      AudioSyncService.instance.deleteAudio(groupId, boxId, vocabularyId),
    );
    unawaited(
      VocabularySyncService.instance.setAudioSynced(
        groupId,
        boxId,
        vocabularyId,
        false,
      ),
    );
  }

  /// Writes a generated pronunciation of [text] into [destination].
  Future<void> synthesize({
    required String text,
    required String languageCode,
    required String vocabularyId,
    required File destination,
  }) => TtsService.instance.synthesizeAndSave(
    text: text,
    cardId: vocabularyId,
    languageId: languageCode,
    destination: destination,
  );

  Future<void> _deleteIfExists(File file) async {
    if (await file.exists()) await file.delete();
  }
}
