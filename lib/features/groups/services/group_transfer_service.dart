import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:vocabulaire/core/errors/app_exception.dart';
import 'package:vocabulaire/features/auth/services/local_ownership_service.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/boxes/services/box_sync_service.dart';
import 'package:vocabulaire/features/groups/models/vocabulary_group.dart';
import 'package:vocabulaire/features/groups/repositories/group_repository.dart';
import 'package:vocabulaire/features/groups/services/group_sync_service.dart';
import 'package:vocabulaire/features/vocabulary/services/audio_upload_queue_service.dart';
import 'package:vocabulaire/features/vocabulary/services/vocabulary_audio_service.dart';
import 'package:vocabulaire/features/vocabulary/services/vocabulary_sync_service.dart';

/// Moves groups, with their boxes and vocabularies, between local and online
/// storage.
class GroupTransferService {
  GroupTransferService._();

  static final GroupTransferService instance = GroupTransferService._();

  Box<VocabularyGroup> get _localGroups => Hive.box<VocabularyGroup>('groups');
  Box<VocabularyBox> get _localBoxes => Hive.box<VocabularyBox>('boxes');
  GroupRepository get _groups => GroupRepository();
  LocalOwnershipService get _ownership => LocalOwnershipService.instance;
  GroupSyncService get _groupSync => GroupSyncService.instance;
  BoxSyncService get _boxSync => BoxSyncService.instance;
  VocabularySyncService get _vocabSync => VocabularySyncService.instance;
  AudioUploadQueueService get _uploadQueue => AudioUploadQueueService.instance;
  VocabularyAudioService get _audio => VocabularyAudioService.instance;

  final Set<String> _syncingGroupIds = <String>{};
  final Map<String, String> _replacedGroupIds = <String, String>{};

  /// The id group [groupId] got when it was moved online, if it was.
  String? replacementIdFor(String groupId) => _replacedGroupIds[groupId];

  bool _beginSync(String groupId) => _syncingGroupIds.add(groupId);

  void _endSync(String groupId) => _syncingGroupIds.remove(groupId);

  Future<bool> _isConnected() async =>
      (await Connectivity().checkConnectivity()).hasConnectivity;

  List<VocabularyBox> _boxesForGroup(String groupId) => _localBoxes.values
      .where((b) => b.id.isNotEmpty && b.groupId == groupId)
      .toList();

  /// Moves group [groupId] online or back to local storage and returns its
  /// id afterwards. Throws an [AppException] on failure.
  Future<String> setOnline(String groupId, bool online) async {
    try {
      if (online) return await moveGroupOnline(groupId);
      await moveGroupOffline(groupId);
      return groupId;
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(
        online
            ? AppError.moveGroupOnlineFailed
            : AppError.moveGroupOfflineFailed,
        details: e,
      );
    }
  }

  /// Moves a local group online, together with all of its local boxes and
  /// their vocabularies. All-or-nothing: if any step fails (quota, network,
  /// permission), everything already written online for this group is
  /// rolled back and the group/boxes remain fully local.
  Future<String> moveGroupOnline(String groupId) async {
    if (!_groups.isLocal(groupId)) return groupId;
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
          _audio.enqueueUpload(newGroupId, box.id, vocabulary.id);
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
    if (_uploadQueue.queLength != 0) {
      throw AppException(AppError.moveGroupOfflineFailed);
    }
    if (_groups.isLocal(groupId)) return;
    if (!(await _isConnected())) {
      throw AppException(AppError.networkUnavailable);
    }
    if (!_beginSync(groupId)) {
      throw AppException(AppError.moveGroupOfflineFailed);
    }
    try {
      final group = _groups.getGroup(groupId);
      if (group == null) throw StateError('Group with id $groupId not found');

      // Read from the server, the cached lists may not have arrived yet.
      final onlineBoxes = <VocabularyBox>[];
      for (final box in await _boxSync.fetchBoxes(groupId)) {
        final vocabularies = await _vocabSync.fetchVocabularies(
          groupId,
          box.id,
        );
        // Deleting the online group also deletes its recordings.
        await _audio.ensureLocal(groupId, box.id, vocabularies);
        onlineBoxes.add(
          box.copyWith(
            vocabularies: [
              for (final v in vocabularies) v.copyWith(audioSynced: false),
            ],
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
