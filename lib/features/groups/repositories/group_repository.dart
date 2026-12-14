import 'dart:async';
import 'package:vocabulaire/features/subscription/services/usage_service.dart';
import 'package:vocabulaire/features/groups/models/group_draft.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/groups/models/vocabulary_group.dart';
import 'package:vocabulaire/features/vocabulary/services/vocabulary_audio_service.dart';
import 'package:vocabulaire/features/groups/services/group_sync_service.dart';
import 'package:vocabulaire/features/auth/services/local_ownership_service.dart';

/// Access to groups, wherever they are stored.
class GroupRepository {
  GroupRepository({
    Box<VocabularyGroup>? localGroups,
    Box<VocabularyBox>? localBoxes,
    LocalOwnershipService? ownership,
    GroupSyncService? groupSync,
  }) : _localGroups = localGroups ?? Hive.box<VocabularyGroup>('groups'),
       _localBoxes = localBoxes ?? Hive.box<VocabularyBox>('boxes'),
       _ownership = ownership ?? LocalOwnershipService.instance,
       _groupSync = groupSync ?? GroupSyncService.instance;

  final Box<VocabularyGroup> _localGroups;
  final Box<VocabularyBox> _localBoxes;
  final LocalOwnershipService _ownership;
  final GroupSyncService _groupSync;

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

  /// Lets [write] finish in the background, as it only completes once the
  /// server has acknowledged it, which does not happen while offline.
  void _queueWrite(Future<void> write) {
    unawaited(
      write.catchError((Object error) {
        debugPrint('GroupRepository: write failed: $error');
      }),
    );
  }

  /// Adds new groups, either as online or local groups.
  Future<void> addGroups(
    List<VocabularyGroup> newGroups, {
    bool online = false,
  }) async {
    for (final group in newGroups) {
      if (online) {
        _queueWrite(_groupSync.addGroup(group));
      } else {
        await _localGroups.put(
          group.id,
          group.copyWith(ownerUid: _ownership.currentUid),
        );
      }
    }
  }

  /// Creates the group described by [draft]. Only Premium users can create
  /// online groups.
  Future<VocabularyGroup> createGroup(
    GroupDraft draft, {
    required bool saveOnline,
  }) async {
    final group = draft.toNewGroup();
    final isPremium = UsageService.instance.listenable.value.isPremium;
    await addGroups([group], online: isPremium && saveOnline);
    return group;
  }

  /// Updates the name of group [groupId].
  Future<void> updateGroupName(String groupId, String name) async {
    if (_isLocal(groupId)) {
      final group = getGroup(groupId);
      if (group == null) throw StateError('Group with id $groupId not found');
      await _localGroups.put(groupId, group.copyWith(name: name));
    } else {
      _queueWrite(_groupSync.updateGroupFields(groupId, {'name': name}));
    }
  }

  /// Deletes group [groupId] together with all boxes it contains.
  Future<void> deleteGroup(String groupId) async {
    if (_isLocal(groupId)) {
      for (final box in _boxesForGroup(groupId)) {
        await _localBoxes.delete(box.id);
        await VocabularyAudioService.instance.deleteLocalAll(box.vocabularies);
      }
      await _localGroups.delete(groupId);
    } else {
      _queueWrite(_groupSync.softDeleteGroup(groupId));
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
