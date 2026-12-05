import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:vocabulaire/core/errors/app_exception.dart';
import 'package:vocabulaire/features/auth/services/local_ownership_service.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/boxes/repositories/box_repository.dart';
import 'package:vocabulaire/features/boxes/services/box_sync_service.dart';
import 'package:vocabulaire/features/vocabulary/models/conjugation.dart';
import 'package:vocabulaire/features/vocabulary/models/vocabulary.dart';
import 'package:vocabulaire/features/vocabulary/services/vocabulary_sync_service.dart';

import 'support/fakes.dart';

class _Ownership implements LocalOwnershipService {
  @override
  Set<String> ownLocalGroupIds({String? uid}) => {'group'};

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Knows one online box, whose vocabulary quota is exhausted.
class _FullBoxSync implements BoxSyncService {
  @override
  VocabularyBox? getBox(String boxId) => boxId == 'online'
      ? boxWith([], id: 'online', groupId: 'online-group')
      : null;

  @override
  List<VocabularyBox> get boxes => const [];

  @override
  Future<void> reserveVocabularyQuota(int count) async =>
      throw AppException(AppError.vocabularyLimitReached);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _VocabSync implements VocabularySyncService {
  @override
  List<Vocabulary> cachedVocabularies(String boxId) => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late Directory directory;
  late Box<VocabularyBox> localBoxes;
  late FakeAudioService audio;
  late BoxRepository repository;

  setUpAll(() {
    Hive
      ..registerAdapter(VocabularyAdapter())
      ..registerAdapter(VocabularyBoxAdapter())
      ..registerAdapter(ConjugationAdapter());
  });

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('vocabulaire_test');
    Hive.init(directory.path);
    localBoxes = await Hive.openBox<VocabularyBox>('boxes');
    await localBoxes.put('source', boxWith([vocabulary('a')], id: 'source'));
    await localBoxes.put('target', boxWith([], id: 'target'));
    audio = FakeAudioService();
    repository = BoxRepository(
      localBox: localBoxes,
      ownership: _Ownership(),
      boxSync: _FullBoxSync(),
      vocabSync: _VocabSync(),
      audio: audio,
    );
  });

  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test('moving keeps the recording', () async {
    await repository.moveVocabulary('source', 'target', vocabulary('a'));

    expect(localBoxes.get('source')!.vocabularies, isEmpty);
    expect(localBoxes.get('target')!.vocabularies.single.id, 'a');
    expect(audio.deleted, isEmpty);
  });

  test('a failed move leaves the vocabulary in its box', () async {
    await expectLater(
      repository.moveVocabulary('source', 'online', vocabulary('a')),
      throwsA(isA<AppException>()),
    );

    expect(localBoxes.get('source')!.vocabularies.single.id, 'a');
    expect(audio.deleted, isEmpty);
  });

  test('nothing is moved if the recording cannot be downloaded', () async {
    audio.failDownloads = true;

    await expectLater(
      repository.moveVocabulary('online', 'target', vocabulary('a')),
      throwsA(
        isA<AppException>().having(
          (e) => e.error,
          'error',
          AppError.audioDownloadFailed,
        ),
      ),
    );

    expect(localBoxes.get('target')!.vocabularies, isEmpty);
    expect(audio.deleted, isEmpty);
  });
}
