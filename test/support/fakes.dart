import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:vocabulaire/core/errors/app_exception.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/boxes/repositories/box_repository.dart';
import 'package:vocabulaire/features/settings/controllers/settings_controller.dart';
import 'package:vocabulaire/features/settings/models/app_settings.dart';
import 'package:vocabulaire/features/vocabulary/models/card_data.dart';
import 'package:vocabulaire/features/vocabulary/models/vocabulary.dart';
import 'package:vocabulaire/features/vocabulary/services/vocabulary_audio_service.dart';

Vocabulary vocabulary(String id, {String? word}) => Vocabulary(
  id: id,
  word: word ?? 'word $id',
  meaning: 'meaning $id',
  example: '',
  cardData: newCardData(),
);

VocabularyBox boxWith(
  List<Vocabulary> vocabularies, {
  String id = 'box',
  String groupId = 'group',
}) => VocabularyBox(
  id: id,
  groupId: groupId,
  name: id,
  description: '',
  vocabularies: vocabularies,
);

/// A single local box held in memory.
class FakeBoxRepository implements BoxRepository {
  FakeBoxRepository(this.box);

  VocabularyBox box;
  int newCardsRecorded = 0;
  final ValueNotifier<List<MapEntry<String, VocabularyBox>>> notifier =
      ValueNotifier(const []);

  @override
  VocabularyBox? getBox(String boxId) => boxId == box.id ? box : null;

  @override
  bool isLocal(String boxId) => true;

  @override
  VocabularyBox? resetDailyLimitIfStale(String boxId) => getBox(boxId);

  @override
  ValueNotifier<List<MapEntry<String, VocabularyBox>>> listenableForKeys(
    List<String> boxIds,
  ) => notifier;

  @override
  void updateVocabularyInBox(String boxId, Vocabulary updated) {
    box = box.copyWith(
      vocabularies: [
        for (final v in box.vocabularies) v.id == updated.id ? updated : v,
      ],
    );
  }

  @override
  Future<void> addVocabularyToBox(String boxId, Vocabulary added) async {
    box = box.copyWith(vocabularies: [...box.vocabularies, added]);
  }

  @override
  void recordNewCardReviewed(String boxId) => newCardsRecorded++;

  @override
  Vocabulary createVocabulary() =>
      vocabulary('new').copyWith(word: '', meaning: '');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeSettingsController implements SettingsController {
  @override
  ListeningMode getListeningInReview() => ListeningMode.never;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Records the calls instead of touching files or the network.
class FakeAudioService implements VocabularyAudioService {
  final List<String> deleted = [];
  final List<String> uploads = [];
  bool failDownloads = false;

  @override
  Future<void> ensureLocal(
    String groupId,
    String boxId,
    Iterable<Vocabulary> vocabularies,
  ) async {
    if (failDownloads) throw AppException(AppError.audioDownloadFailed);
  }

  @override
  bool hasRecording(String vocabularyId) => false;

  @override
  File file(String vocabularyId) => File('$vocabularyId.m4a');

  @override
  Future<void> deleteLocal(String vocabularyId) async =>
      deleted.add(vocabularyId);

  @override
  void enqueueUpload(String groupId, String boxId, String vocabularyId) =>
      uploads.add('$boxId/$vocabularyId');

  @override
  void cancelUpload(String vocabularyId) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
