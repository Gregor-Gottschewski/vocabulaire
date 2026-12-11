import 'package:vocabulaire/features/groups/repositories/group_repository.dart';
import 'package:vocabulaire/features/boxes/models/box_draft.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/vocabulary/services/vocabulary_audio_service.dart';
import 'package:vocabulaire/features/vocabulary/models/card_data.dart';
import 'package:vocabulaire/features/boxes/services/box_sync_service.dart';
import 'package:vocabulaire/features/auth/services/local_ownership_service.dart';
import 'package:vocabulaire/features/vocabulary/services/vocabulary_sync_service.dart';
import 'package:vocabulaire/features/vocabulary/models/vocabulary.dart';

/// Hybrid facade over two box storage backends, addressed by the same
/// [VocabularyBox.id] regardless of where a box lives:
///  - local boxes: the `boxes` Hive box, keyed by [VocabularyBox.id]
///  - online boxes: Firestore, via [BoxSyncService]/[VocabularySyncService]
class BoxRepository {
  BoxRepository({
    Box<VocabularyBox>? localBox,
    LocalOwnershipService? ownership,
    BoxSyncService? boxSync,
    VocabularySyncService? vocabSync,
    VocabularyAudioService? audio,
  }) : _localBox = localBox ?? Hive.box<VocabularyBox>('boxes'),
       _ownership = ownership ?? LocalOwnershipService.instance,
       _boxSync = boxSync ?? BoxSyncService.instance,
       _vocabSync = vocabSync ?? VocabularySyncService.instance,
       _audio = audio ?? VocabularyAudioService.instance;

  final Box<VocabularyBox> _localBox;
  final LocalOwnershipService _ownership;
  final BoxSyncService _boxSync;
  final VocabularySyncService _vocabSync;
  final VocabularyAudioService _audio;

  /// All boxes across both backends.
  List<VocabularyBox> get boxes => [..._localBoxes, ..._onlineBoxes];

  /// Local boxes of groups owned by the signed-in account.
  List<VocabularyBox> get _localBoxes {
    final groupIds = _ownership.ownLocalGroupIds();
    return _localBox.values
        .where((b) => b.id.isNotEmpty && groupIds.contains(b.groupId))
        .toList();
  }

  bool _isOwnLocal(VocabularyBox? box) =>
      box != null &&
      box.id.isNotEmpty &&
      _ownership.ownLocalGroupIds().contains(box.groupId);

  List<VocabularyBox> get _onlineBoxes => _boxSync.boxes
      .map((b) => b.copyWith(vocabularies: _vocabSync.cachedVocabularies(b.id)))
      .toList();

  int get length => boxes.length;

  List<MapEntry<String, VocabularyBox>> get entries =>
      boxes.map((b) => MapEntry(b.id, b)).toList();

  bool _isLocal(String boxId) => _isOwnLocal(_localBox.get(boxId));

  /// Whether box [boxId] currently lives in local storage
  bool isLocal(String boxId) => _isLocal(boxId);

  VocabularyBox? getBox(String boxId) {
    final local = _localBox.get(boxId);
    if (_isOwnLocal(local)) return local;

    final online = _boxSync.getBox(boxId);
    if (online == null) return null;
    return online.copyWith(vocabularies: _vocabSync.cachedVocabularies(boxId));
  }

  /// Boxes belonging to group [groupId], across both backends.
  List<VocabularyBox> boxesForGroup(String groupId) =>
      boxes.where((b) => b.groupId == groupId).toList();

  /// Number of boxes per group id.
  static Map<String, int> countByGroup(
    List<MapEntry<String, VocabularyBox>> boxes,
  ) {
    final counts = <String, int>{};
    for (final entry in boxes) {
      counts.update(entry.value.groupId, (n) => n + 1, ifAbsent: () => 1);
    }
    return counts;
  }

  /// Adds new boxes, either as an online or local box.
  /// A box with the name '[box.name] copy' is created if a box with the same
  /// name already exists within the same group.
  Future<void> addBoxes(
    List<VocabularyBox> importBoxes, {
    bool online = false,
  }) async {
    final namesByGroup = <String, List<String>>{};
    for (final finalBox in importBoxes) {
      VocabularyBox box = finalBox.copyWith();
      final names = namesByGroup.putIfAbsent(
        box.groupId,
        () => boxesForGroup(box.groupId).map((b) => b.name).toList(),
      );
      String boxName = box.name;
      while (names.contains(boxName)) {
        boxName = "$boxName copy";
        box = box.copyWith(name: boxName);
      }
      names.add(boxName);
      if (online) {
        _boxSync.ensureVocabularyQuota(box.vocabularies.length);
        _queueWrite(_boxSync.addBox(box, box.groupId));
        if (box.vocabularies.isNotEmpty) {
          _queueWrite(
            _vocabSync.addVocabularies(box.groupId, box.id, box.vocabularies),
          );
          for (final vocabulary in box.vocabularies) {
            _audio.enqueueUpload(box.groupId, box.id, vocabulary.id);
          }
        }
      } else {
        await _localBox.put(box.id, box);
      }
    }
    return;
  }

  /// Lets [write] finish in the background.
  void _queueWrite(Future<void> write) {
    unawaited(
      write.catchError((Object error) {
        debugPrint('BoxRepository: write failed: $error');
      }),
    );
  }

  /// Creates the box described by [draft], stored like its group.
  Future<VocabularyBox> createBox(BoxDraft draft) async {
    final box = draft.toNewBox();
    final groupId = draft.groupId;
    final online = groupId != null && !GroupRepository().isLocal(groupId);
    await addBoxes([box], online: online);
    return box;
  }

  /// Stores the details of [draft] in the box it was created from, if that
  /// still exists.
  void applyDraft(BoxDraft draft) {
    final id = draft.id;
    if (id == null) return;
    final box = getBox(id);
    if (box != null) updateBox(id, draft.applyTo(box));
  }

  /// Deletes box with [boxId] regardless of their backend.
  void deleteBox(String boxId) {
    final box = getBox(boxId);
    if (box == null) return;

    if (_isLocal(boxId)) {
      _localBox.delete(boxId);
      unawaited(_audio.deleteLocalAll(box.vocabularies));
    } else {
      _boxSync.softDeleteBox(box.groupId, boxId);
    }
  }

  /// Updates box with [boxId] regardless of their backend.
  void updateBox(String boxId, VocabularyBox updatedBox) {
    final box = getBox(boxId);
    if (box == null) return;

    if (_isLocal(boxId)) {
      _localBox.put(boxId, updatedBox);
    } else {
      _boxSync.updateBoxFields(
        updatedBox.groupId,
        boxId,
        updatedBox.toFirestore(),
      );
    }
  }

  /// Resets the new-cards counter of box [boxId] if it belongs to a previous
  /// day. Returns the current box.
  VocabularyBox? resetDailyLimitIfStale(String boxId) {
    final box = getBox(boxId);
    if (box == null) return null;
    if (box.newCardsReviewedToday == 0 || !box.isDailyLimitStale) return box;

    final reset = box.copyWith(newCardsReviewedToday: 0);
    updateBox(boxId, reset);
    return reset;
  }

  /// Counts a new card as reviewed today, and stamps
  /// [VocabularyBox.lastNewVocabularyReview] on the 0 -> 1 transition.
  void recordNewCardReviewed(String boxId) {
    final box = getBox(boxId);
    if (box == null) return;

    final wasZero = box.newCardsReviewedToday == 0;
    if (_isLocal(boxId)) {
      _localBox.put(
        boxId,
        box.copyWith(
          newCardsReviewedToday: box.newCardsReviewedToday + 1,
          dailyLimitResetDate: wasZero ? DateTime.now() : null,
        ),
      );
    } else {
      _boxSync.incrementNewCardsReviewedToday(
        box.groupId,
        boxId,
        resetToday: wasZero,
      );
    }
  }

  /// Returns a [ValueNotifier] that recomputes whenever any of the given
  /// boxes change.
  ValueNotifier<List<MapEntry<String, VocabularyBox>>> listenableForKeys(
    List<String> boxIds,
  ) => _listenable(
    () => [
      for (final id in boxIds)
        if (getBox(id) case final box?) MapEntry(id, box),
    ],
    localBoxes: _localBox.listenable(keys: boxIds),
    watches: boxIds.toSet().contains,
  );

  /// Returns a [ValueNotifier] that recomputes whenever any box changes.
  ValueNotifier<List<MapEntry<String, VocabularyBox>>> listenableForAll() =>
      _listenable(() => entries, localBoxes: _localBox.listenable());

  /// Returns a [ValueNotifier] that recomputes whenever any box belonging to
  /// group [groupId] changes.
  ValueNotifier<List<MapEntry<String, VocabularyBox>>> listenableForGroup(
    String groupId,
  ) => _listenable(
    () => entries.where((e) => e.value.groupId == groupId).toList(),
    localBoxes: _localBox.listenable(),
  );

  _BoxesNotifier _listenable(
    List<MapEntry<String, VocabularyBox>> Function() getter, {
    required Listenable localBoxes,
    bool Function(String boxId)? watches,
  }) => _BoxesNotifier(
    getter,
    localBoxListenable: localBoxes,
    boxSyncListenable: _boxSync.listenable,
    vocabSync: _vocabSync,
    watches: watches ?? (_) => true,
  );

  /// Adds the given [Vocabulary] to the box indicated by [boxId].
  Future<void> addVocabularyToBox(String boxId, Vocabulary vocabulary) async {
    final box = getBox(boxId);
    if (box == null) throw StateError('Box with id $boxId not found');

    if (_isLocal(boxId)) {
      final vocabularies = List<Vocabulary>.from(box.vocabularies)
        ..add(vocabulary);
      await _localBox.put(boxId, box.copyWith(vocabularies: vocabularies));
    } else {
      _boxSync.ensureVocabularyQuota(1);
      _queueWrite(_vocabSync.addVocabulary(box.groupId, boxId, vocabulary));
    }
  }

  /// Moves [vocabulary] from box [fromBoxId] to box [toBoxId], keeping its
  /// audio. The vocabulary stays in the source box if its recording cannot be
  /// downloaded or adding it fails.
  Future<void> moveVocabulary(
    String fromBoxId,
    String toBoxId,
    Vocabulary vocabulary,
  ) async {
    final target = getBox(toBoxId);
    if (target == null) throw StateError('Box with id $toBoxId not found');
    final online = !_isLocal(toBoxId);

    // Removing it from an online box also deletes the online recording.
    final source = getBox(fromBoxId);
    if (source != null && !_isLocal(fromBoxId)) {
      await _audio.ensureLocal(
        source.groupId,
        fromBoxId,
        source.vocabularies.where((v) => v.id == vocabulary.id),
      );
    }

    // The recording has to be uploaded again for the new box.
    await addVocabularyToBox(
      toBoxId,
      online ? vocabulary.copyWith(audioSynced: false) : vocabulary,
    );
    removeVocabularyFromBox(fromBoxId, vocabulary.id, keepAudio: true);

    if (online) {
      _audio.enqueueUpload(target.groupId, toBoxId, vocabulary.id);
    }
  }

  void removeVocabularyFromBox(
    String boxId,
    String id, {
    bool keepAudio = false,
  }) {
    final box = getBox(boxId);
    if (box == null) throw StateError('Box with id $boxId not found');

    if (_isLocal(boxId)) {
      final updated = box.copyWith(
        vocabularies: List<Vocabulary>.from(box.vocabularies)
          ..removeWhere((v) => v.id == id),
      );
      _localBox.put(boxId, updated);
    } else {
      _vocabSync.softDeleteVocabulary(box.groupId, boxId, id);
      _audio.cancelUpload(id);
    }

    if (!keepAudio) unawaited(_audio.deleteLocal(id));
  }

  void updateVocabularyInBox(String boxId, Vocabulary updatedVocabulary) {
    final box = getBox(boxId);
    if (box == null) throw StateError('Box with id $boxId not found');

    if (_isLocal(boxId)) {
      final full = List<Vocabulary>.from(box.vocabularies);
      final idx = full.indexWhere((v) => v.id == updatedVocabulary.id);

      // if vocabulary not in box idx is -1
      if (idx < 0) {
        throw StateError(
          'Vocabulary with id ${updatedVocabulary.id} not found in box with id $boxId',
        );
      }

      full[idx] = updatedVocabulary;
      _localBox.put(boxId, box.copyWith(vocabularies: full));
    } else {
      _vocabSync.updateVocabulary(box.groupId, boxId, updatedVocabulary);
    }
  }

  /// Creates vocabulary with a fresh id.
  Vocabulary createVocabulary() {
    return Vocabulary(
      word: "",
      meaning: "",
      example: "",
      cardData: newCardData(),
      id: const Uuid().v4(),
    );
  }
}

/// A ValueNotifier that recomputes its value whenever a box changes,
/// including the vocabularies of the online boxes accepted by [_watches].
class _BoxesNotifier
    extends ValueNotifier<List<MapEntry<String, VocabularyBox>>> {
  final List<MapEntry<String, VocabularyBox>> Function() _getter;
  final bool Function(String boxId) _watches;
  final Listenable _localBoxListenable;
  final ValueListenable<List<VocabularyBox>> _boxSyncListenable;
  final VocabularySyncService _vocabSync;

  final Map<String, ValueListenable<List<Vocabulary>>> _onlineListenables = {};

  _BoxesNotifier(
    List<MapEntry<String, VocabularyBox>> Function() getter, {
    required bool Function(String boxId) watches,
    required Listenable localBoxListenable,
    required ValueListenable<List<VocabularyBox>> boxSyncListenable,
    required VocabularySyncService vocabSync,
  }) : _getter = getter,
       _watches = watches,
       _localBoxListenable = localBoxListenable,
       _boxSyncListenable = boxSyncListenable,
       _vocabSync = vocabSync,
       super(getter()) {
    _localBoxListenable.addListener(_recompute);
    _boxSyncListenable.addListener(_onBoxSyncChanged);
    _syncOnlineSubscriptions();
  }

  void _recompute() => value = _getter();

  void _onBoxSyncChanged() {
    _syncOnlineSubscriptions();
    _recompute();
  }

  /// Reconciles the online boxes we hold a [_vocabSync] reference for with
  /// the current [_boxSyncListenable] value, starting listeners for newly
  /// discovered boxes and releasing ones for boxes no longer present.
  void _syncOnlineSubscriptions() {
    final currentBoxes = {
      for (final b in _boxSyncListenable.value)
        if (_watches(b.id)) b.id: b,
    };

    final staleIds = _onlineListenables.keys
        .where((id) => !currentBoxes.containsKey(id))
        .toList(growable: false);
    for (final id in staleIds) {
      _release(id, _onlineListenables.remove(id)!);
    }

    for (final entry in currentBoxes.entries) {
      if (_onlineListenables.containsKey(entry.key)) continue;
      final listenable = _vocabSync.listenableForBox(
        entry.value.groupId,
        entry.key,
      );
      listenable.addListener(_recompute);
      _onlineListenables[entry.key] = listenable;
    }
  }

  void _release(String boxId, ValueListenable<List<Vocabulary>> listenable) {
    listenable.removeListener(_recompute);
    _vocabSync.releaseBox(boxId);
  }

  @override
  void dispose() {
    _localBoxListenable.removeListener(_recompute);
    _boxSyncListenable.removeListener(_onBoxSyncChanged);
    _onlineListenables.forEach(_release);
    _onlineListenables.clear();
    super.dispose();
  }
}
