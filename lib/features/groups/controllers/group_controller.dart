import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/groups/models/vocabulary_group.dart';
import 'package:vocabulaire/core/errors/app_exception.dart';
import 'package:vocabulaire/core/services/app_paths.dart';
import 'package:vocabulaire/features/vocabulary/services/audio_upload_queue_service.dart';
import 'package:vocabulaire/features/boxes/services/box_sync_service.dart';
import 'package:vocabulaire/features/groups/services/group_sync_service.dart';
import 'package:vocabulaire/features/auth/services/local_ownership_service.dart';
import 'package:vocabulaire/features/vocabulary/services/vocabulary_sync_service.dart';

/// Controller for group operations.
class GroupController {
  final Box<VocabularyGroup> _localGroups = Hive.box<VocabularyGroup>('groups');
  final Box<VocabularyBox> _localBoxes = Hive.box<VocabularyBox>('boxes');
  final LocalOwnershipService _ownership = LocalOwnershipService.instance;
  final GroupSyncService _groupSync = GroupSyncService.instance;
  final BoxSyncService _boxSync = BoxSyncService.instance;
  final VocabularySyncService _vocabSync = VocabularySyncService.instance;
  final AudioUploadQueueService _audioUploadQueue =
      AudioUploadQueueService.instance;

  static final Set<String> _syncingGroupIds = <String>{};

  static final Map<String, String> _replacedGroupIds = <String, String>{};

  String? replacementIdFor(String groupId) => _replacedGroupIds[groupId];

  bool _beginSync(String groupId) => _syncingGroupIds.add(groupId);

  Future<bool> _isConnected() async =>
      (await Connectivity().checkConnectivity()).hasConnectivity;

  void _endSync(String groupId) => _syncingGroupIds.remove(groupId);

  List<VocabularyGroup> get _localGroupList =>
      _localGroups.values.where(_ownership.isOwnLocalGroup).toList();

  /// All groups across both backends.
  List<VocabularyGroup> get groups => [
    ..._localGroupList,
    ..._groupSync.groups,
  ];

  List<MapEntry<String, VocabularyGroup>> get entries =>
      groups.map((g) => MapEntry(g.id, g)).toList();

  /// Whether a group named [name] already exists, excluding [excludeGroupId].
  bool nameExists(String name, {String? excludeGroupId}) {
    final normalized = name.trim().toLowerCase();
    return groups.any(
      (g) =>
          g.id != excludeGroupId && g.name.trim().toLowerCase() == normalized,
    );
  }

  bool _isLocal(String groupId) =>
      _ownership.isOwnLocalGroup(_localGroups.get(groupId));

  /// Whether group [groupId] currently lives in local storage.
  bool isLocal(String groupId) => _isLocal(groupId);

  VocabularyGroup? getGroup(String groupId) {
    final local = _localGroups.get(groupId);
    if (_ownership.isOwnLocalGroup(local)) return local;
    return _groupSync.getGroup(groupId);
  }

  /// Adds new groups, either as online or local groups.
  Future<void> addGroups(
    List<VocabularyGroup> newGroups, {
    bool online = false,
  }) async {
    for (final group in newGroups) {
      if (online) {
        await _groupSync.addGroup(group);
      } else {
        await _localGroups.put(
          group.id,
          group.copyWith(ownerUid: _ownership.currentUid),
        );
      }
    }
  }

  /// Updates the name of group [groupId].
  Future<void> updateGroupName(String groupId, String name) async {
    if (_isLocal(groupId)) {
      final group = getGroup(groupId);
      if (group == null) throw StateError('Group with id $groupId not found');
      await _localGroups.put(groupId, group.copyWith(name: name));
    } else {
      await _groupSync.updateGroupFields(groupId, {'name': name});
    }
  }

  /// Deletes group [groupId] together with all boxes it contains.
  Future<void> deleteGroup(String groupId) async {
    if (_isLocal(groupId)) {
      for (final box in _boxesForGroup(groupId)) {
        await _localBoxes.delete(box.id);
        for (final vocabulary in box.vocabularies) {
          final audio = AppPaths.audioFile(vocabulary.id);
          if (await audio.exists()) await audio.delete();
        }
      }
      await _localGroups.delete(groupId);
    } else {
      await _groupSync.softDeleteGroup(groupId);
    }
  }

  List<VocabularyBox> _boxesForGroup(String groupId) => _localBoxes.values
      .where((b) => b.id.isNotEmpty && b.groupId == groupId)
      .toList();

  /// Returns a [ValueNotifier] that recomputes whenever any group changes.
  ValueNotifier<List<MapEntry<String, VocabularyGroup>>> listenableForAll() {
    return _MergedGroupsNotifier(
      getter: () => entries,
      localGroupsListenable: _localGroups.listenable(),
      groupSyncListenable: _groupSync.listenable,
    );
  }

  /// Moves a local group online, together with all of its local boxes and
  /// their vocabularies. All-or-nothing: if any step fails (quota, network,
  /// permission), everything already written online for this group is
  /// rolled back and the group/boxes remain fully local.
  Future<String> moveGroupOnline(String groupId) async {
    if (!_isLocal(groupId)) return groupId;
    if (!(await _isConnected())) {
      throw AppException(AppError.networkUnavailable);
    }
    if (!_beginSync(groupId)) {
      throw AppException(AppError.moveGroupOnlineFailed);
    }
    try {
      final localGroup = _localGroups.get(groupId);
      if (localGroup == null) {
        throw StateError('Group with id $groupId not found');
      }

      final boxes = _boxesForGroup(groupId);

      _groupSync.ensureGroupQuota();
      _groupSync.ensureBoxQuota(groupId, boxes.length);
      final totalVocabularies = boxes.fold<int>(
        0,
        (sum, box) => sum + box.vocabularies.length,
      );
      if (totalVocabularies > 0) {
        await _boxSync.reserveVocabularyQuota(totalVocabularies);
      }

      final newGroupId = const Uuid().v4();
      final onlineGroup = localGroup.copyWith(id: newGroupId);

      final syncedBoxIds = <String>[];
      try {
        await _groupSync.addGroup(onlineGroup);

        for (final box in boxes) {
          final onlineBox = box.copyWith(groupId: newGroupId);
          await _boxSync.addBox(onlineBox, newGroupId);
          syncedBoxIds.add(box.id);
          await _vocabSync.addVocabularies(
            newGroupId,
            box.id,
            box.vocabularies,
          );
        }
      } catch (error) {
        for (final boxId in syncedBoxIds) {
          await _boxSync.softDeleteBox(newGroupId, boxId);
        }
        await _groupSync.softDeleteGroup(newGroupId);
        rethrow;
      }

      _replacedGroupIds[groupId] = newGroupId;
      for (final box in boxes) {
        await _localBoxes.delete(box.id);
        for (final vocabulary in box.vocabularies) {
          if (AppPaths.audioFile(vocabulary.id).existsSync()) {
            _audioUploadQueue.enqueue(newGroupId, box.id, vocabulary.id);
          }
        }
      }
      await _localGroups.delete(groupId);
      return newGroupId;
    } finally {
      _endSync(groupId);
    }
  }

  /// Moves an online group back to local storage, together with all of its
  /// boxes and their vocabularies.
  Future<void> moveGroupOffline(String groupId) async {
    if (_audioUploadQueue.queLength != 0) {
      throw AppException(AppError.moveGroupOfflineFailed);
    }
    if (_isLocal(groupId)) return;
    if (!(await _isConnected())) {
      throw AppException(AppError.networkUnavailable);
    }
    if (!_beginSync(groupId)) {
      throw AppException(AppError.moveGroupOfflineFailed);
    }
    try {
      final group = getGroup(groupId);
      if (group == null) throw StateError('Group with id $groupId not found');

      // Read from the server, the cached lists may not have arrived yet.
      final onlineBoxes = <VocabularyBox>[];
      for (final box in await _boxSync.fetchBoxes(groupId)) {
        onlineBoxes.add(
          box.copyWith(
            vocabularies: await _vocabSync.fetchVocabularies(groupId, box.id),
          ),
        );
      }

      for (final box in onlineBoxes) {
        await _localBoxes.put(box.id, box.copyWith(deleted: false));
      }

      await _localGroups.put(
        groupId,
        group.copyWith(deleted: false, ownerUid: _ownership.currentUid),
      );
      await _groupSync.softDeleteGroup(groupId);
    } finally {
      _endSync(groupId);
    }
  }
}

/// A ValueNotifier that recomputes its value whenever a group changes.
class _MergedGroupsNotifier
    extends ValueNotifier<List<MapEntry<String, VocabularyGroup>>> {
  final List<MapEntry<String, VocabularyGroup>> Function() _getter;
  final Listenable _localGroupsListenable;
  final ValueListenable<List<VocabularyGroup>> _groupSyncListenable;
  late final VoidCallback _recompute;

  _MergedGroupsNotifier({
    required List<MapEntry<String, VocabularyGroup>> Function() getter,
    required Listenable localGroupsListenable,
    required ValueListenable<List<VocabularyGroup>> groupSyncListenable,
  }) : _getter = getter,
       _localGroupsListenable = localGroupsListenable,
       _groupSyncListenable = groupSyncListenable,
       super(getter()) {
    _recompute = () => value = _getter();
    _localGroupsListenable.addListener(_recompute);
    _groupSyncListenable.addListener(_recompute);
  }

  @override
  void dispose() {
    _localGroupsListenable.removeListener(_recompute);
    _groupSyncListenable.removeListener(_recompute);
    super.dispose();
  }
}
