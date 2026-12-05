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
class BoxController {
  final Box<VocabularyBox> _localBox = Hive.box<VocabularyBox>('boxes');
  final LocalOwnershipService _ownership = LocalOwnershipService.instance;
  final BoxSyncService _boxSync = BoxSyncService.instance;
  final VocabularySyncService _vocabSync = VocabularySyncService.instance;
  final VocabularyAudioService _audio = VocabularyAudioService.instance;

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
        if (box.vocabularies.isNotEmpty) {
          await _boxSync.reserveVocabularyQuota(box.vocabularies.length);
        }
        await _boxSync.addBox(box, box.groupId);
        if (box.vocabularies.isNotEmpty) {
          await _vocabSync.addVocabularies(
            box.groupId,
            box.id,
            box.vocabularies,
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
  ) {
    return _MergedBoxesNotifier(
      () => _entriesForKeys(boxIds),
      boxIds: boxIds,
      localBoxListenable: _localBox.listenable(keys: boxIds),
      boxSyncListenable: _boxSync.listenable,
      vocabSync: _vocabSync,
    );
  }

  /// Returns a [ValueNotifier] that recomputes whenever any box changes.
  ValueNotifier<List<MapEntry<String, VocabularyBox>>> listenableForAll() {
    return _MergedAllBoxesNotifier(
      getter: () => entries,
      localBoxListenable: _localBox.listenable(),
      boxSyncListenable: _boxSync.listenable,
      vocabSync: _vocabSync,
    );
  }

  /// Returns a [ValueNotifier] that recomputes whenever any box belonging to
  /// group [groupId] changes.
  ValueNotifier<List<MapEntry<String, VocabularyBox>>> listenableForGroup(
    String groupId,
  ) {
    return _MergedAllBoxesNotifier(
      getter: () => entries.where((e) => e.value.groupId == groupId).toList(),
      localBoxListenable: _localBox.listenable(),
      boxSyncListenable: _boxSync.listenable,
      vocabSync: _vocabSync,
    );
  }

  List<MapEntry<String, VocabularyBox>> _entriesForKeys(List<String> boxIds) {
    return boxIds
        .map((id) => getBox(id))
        .whereType<VocabularyBox>()
        .toList()
        .asMap()
        .entries
        .map((e) => MapEntry(boxIds[e.key], e.value))
        .toList();
  }

  /// Adds the given [Vocabulary] to the box indicated by [boxId].
  Future<void> addVocabularyToBox(String boxId, Vocabulary vocabulary) async {
    final box = getBox(boxId);
    if (box == null) throw StateError('Box with id $boxId not found');

    if (_isLocal(boxId)) {
      final vocabularies = List<Vocabulary>.from(box.vocabularies)
        ..add(vocabulary);
      await _localBox.put(boxId, box.copyWith(vocabularies: vocabularies));
    } else {
      await _boxSync.reserveVocabularyQuota(1);
      await _vocabSync.addVocabulary(box.groupId, boxId, vocabulary);
    }
  }

  /// Moves [vocabulary] from box [fromBoxId] to box [toBoxId], keeping its
  /// audio. The vocabulary stays in the source box if adding it fails.
  Future<void> moveVocabulary(
    String fromBoxId,
    String toBoxId,
    Vocabulary vocabulary,
  ) async {
    final target = getBox(toBoxId);
    if (target == null) throw StateError('Box with id $toBoxId not found');
    final online = !_isLocal(toBoxId);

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

/// A ValueNotifier that recomputes its value whenever any of the boxes
/// identified by [boxIds] changes.
class _MergedBoxesNotifier
    extends ValueNotifier<List<MapEntry<String, VocabularyBox>>> {
  final List<MapEntry<String, VocabularyBox>> Function() _getter;
  final Set<String> _boxIds;
  final Listenable _localBoxListenable;
  final ValueListenable<List<VocabularyBox>> _boxSyncListenable;
  final VocabularySyncService _vocabSync;

  final Map<String, ValueListenable<List<Vocabulary>>> _onlineListenables = {};
  late final VoidCallback _recompute;
  late final VoidCallback _onBoxSyncChanged;

  _MergedBoxesNotifier(
    List<MapEntry<String, VocabularyBox>> Function() getter, {
    required List<String> boxIds,
    required Listenable localBoxListenable,
    required ValueListenable<List<VocabularyBox>> boxSyncListenable,
    required VocabularySyncService vocabSync,
  }) : _getter = getter,
       _boxIds = boxIds.toSet(),
       _localBoxListenable = localBoxListenable,
       _boxSyncListenable = boxSyncListenable,
       _vocabSync = vocabSync,
       super(getter()) {
    _recompute = () => value = _getter();
    _onBoxSyncChanged = () {
      _syncOnlineSubscriptions();
      value = _getter();
    };
    _localBoxListenable.addListener(_recompute);
    _boxSyncListenable.addListener(_onBoxSyncChanged);
    _syncOnlineSubscriptions();
  }

  /// Reconciles the online boxes we hold a [_vocabSync] reference for with
  /// the current [_boxSyncListenable] value, starting listeners for newly
  /// discovered boxes and releasing ones for boxes no longer present.
  void _syncOnlineSubscriptions() {
    final currentBoxes = {
      for (final b in _boxSyncListenable.value)
        if (_boxIds.contains(b.id)) b.id: b,
    };

    final staleIds = _onlineListenables.keys
        .where((id) => !currentBoxes.containsKey(id))
        .toList(growable: false);
    for (final id in staleIds) {
      _onlineListenables.remove(id)!.removeListener(_recompute);
      _vocabSync.releaseBox(id);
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

  @override
  void dispose() {
    _localBoxListenable.removeListener(_recompute);
    _boxSyncListenable.removeListener(_onBoxSyncChanged);
    for (final entry in _onlineListenables.entries) {
      entry.value.removeListener(_recompute);
      _vocabSync.releaseBox(entry.key);
    }
    _onlineListenables.clear();
    super.dispose();
  }
}

/// A ValueNotifier that recomputes its value whenever a box changes.
class _MergedAllBoxesNotifier
    extends ValueNotifier<List<MapEntry<String, VocabularyBox>>> {
  final List<MapEntry<String, VocabularyBox>> Function() _getter;
  final Listenable _localBoxListenable;
  final ValueListenable<List<VocabularyBox>> _boxSyncListenable;
  final VocabularySyncService _vocabSync;

  final Map<String, ValueListenable<List<Vocabulary>>> _onlineListenables = {};
  late final VoidCallback _recompute;
  late final VoidCallback _onBoxSyncChanged;

  _MergedAllBoxesNotifier({
    required List<MapEntry<String, VocabularyBox>> Function() getter,
    required Listenable localBoxListenable,
    required ValueListenable<List<VocabularyBox>> boxSyncListenable,
    required VocabularySyncService vocabSync,
  }) : _getter = getter,
       _localBoxListenable = localBoxListenable,
       _boxSyncListenable = boxSyncListenable,
       _vocabSync = vocabSync,
       super(getter()) {
    _recompute = () => value = _getter();
    _onBoxSyncChanged = () {
      _syncOnlineSubscriptions();
      value = _getter();
    };
    _localBoxListenable.addListener(_recompute);
    _boxSyncListenable.addListener(_onBoxSyncChanged);
    _syncOnlineSubscriptions();
  }

  /// Reconciles the online boxes we hold a [_vocabSync] reference for with
  /// the current [_boxSyncListenable] value, starting listeners for newly
  /// discovered boxes and releasing ones for boxes no longer present.
  void _syncOnlineSubscriptions() {
    final currentBoxes = {for (final b in _boxSyncListenable.value) b.id: b};

    final staleIds = _onlineListenables.keys
        .where((id) => !currentBoxes.containsKey(id))
        .toList(growable: false);
    for (final id in staleIds) {
      _onlineListenables.remove(id)!.removeListener(_recompute);
      _vocabSync.releaseBox(id);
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

  @override
  void dispose() {
    _localBoxListenable.removeListener(_recompute);
    _boxSyncListenable.removeListener(_onBoxSyncChanged);
    for (final entry in _onlineListenables.entries) {
      entry.value.removeListener(_recompute);
      _vocabSync.releaseBox(entry.key);
    }
    _onlineListenables.clear();
    super.dispose();
  }
}
