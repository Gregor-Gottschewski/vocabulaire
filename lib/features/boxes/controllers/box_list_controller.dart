import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:vocabulaire/core/errors/app_exception.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/boxes/repositories/box_repository.dart';
import 'package:vocabulaire/features/groups/models/vocabulary_group.dart';
import 'package:vocabulaire/features/groups/repositories/group_repository.dart';
import 'package:vocabulaire/features/groups/services/group_transfer_service.dart';
import 'package:vocabulaire/features/import_export/services/box_import_service.dart';

/// The group shown by the box list, and its boxes. Follows the group when
/// moving it online gives it a new id.
class BoxListController extends ChangeNotifier {
  BoxListController(
    VocabularyGroup group, {
    BoxRepository? boxes,
    GroupRepository? groups,
  }) : _initialGroup = group,
       _groupId = group.id,
       _boxes = boxes ?? BoxRepository(),
       _groups = groups ?? GroupRepository() {
    _boxesNotifier = _boxes.listenableForGroup(_groupId)
      ..addListener(_onChanged);
    _groupsNotifier = _groups.listenableForAll()..addListener(_onChanged);
    _resolve();
  }

  final VocabularyGroup _initialGroup;
  final BoxRepository _boxes;
  final GroupRepository _groups;
  late ValueNotifier<List<MapEntry<String, VocabularyBox>>> _boxesNotifier;
  late final ValueNotifier<List<MapEntry<String, VocabularyGroup>>>
  _groupsNotifier;

  String _groupId;
  VocabularyGroup? _group;
  bool _hasSeenGroup = false;
  bool _followedReplacement = false;

  /// The shown group, null once it was deleted.
  VocabularyGroup? get group => _group;

  List<MapEntry<String, VocabularyBox>> get entries => _boxesNotifier.value;

  List<VocabularyBox> get boxes => _boxes.boxesForGroup(_groupId);

  void _onChanged() {
    _resolve();
    notifyListeners();
  }

  void _resolve() {
    _followReplacedGroup();
    final current = _groups.getGroup(_groupId);
    if (current != null) {
      _hasSeenGroup = true;
      _group = current;
    } else if (!_hasSeenGroup || _followedReplacement) {
      _group = _initialGroup.copyWith(id: _groupId);
    } else {
      _group = null;
    }
  }

  void _followReplacedGroup() {
    final newId = GroupTransferService.instance.replacementIdFor(_groupId);
    if (newId == null) return;
    final old = _boxesNotifier..removeListener(_onChanged);
    _groupId = newId;
    _followedReplacement = true;
    _boxesNotifier = _boxes.listenableForGroup(newId)..addListener(_onChanged);
    // The old notifier may be notifying right now.
    scheduleMicrotask(old.dispose);
  }

  Future<void> deleteGroup() => _groups.deleteGroup(_groupId);

  /// Imports the `.vocab` files at [paths] into the group.
  /// Throws an [AppException] on failure.
  Future<void> importBoxes(Iterable<String> paths) async {
    try {
      final imported = <VocabularyBox>[];
      for (final path in paths) {
        final box = await BoxImportService.importBoxFromFile(path);
        imported.add(box.copyWith(groupId: _groupId));
      }
      await _boxes.addBoxes(imported, online: !_groups.isLocal(_groupId));
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(AppError.importFailed, details: e);
    }
  }

  @override
  void dispose() {
    _boxesNotifier.dispose();
    _groupsNotifier.dispose();
    super.dispose();
  }
}
