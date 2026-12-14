import 'package:uuid/uuid.dart';
import 'package:vocabulaire/core/models/app_language.dart';
import 'package:vocabulaire/core/models/group_type.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/groups/models/vocabulary_group.dart';

/// Mutable value holder passed through the box-creation flow's steps.
class BoxDraft {
  String? id;
  GroupType type = GroupType.vocabulary;
  String name = '';
  String description = '';
  String? sourceLanguage = Language.german.iso639_1;
  String? targetLanguage = Language.french.iso639_1;
  String? groupId;

  BoxDraft();

  BoxDraft.fromBox(VocabularyBox box)
    : id = box.id,
      type = box.groupType,
      name = box.name,
      description = box.description,
      sourceLanguage = box.sourceLanguage,
      targetLanguage = box.targetLanguage,
      groupId = box.groupId.isEmpty ? null : box.groupId;

  BoxDraft.fromGroup(VocabularyGroup group)
    : groupId = group.id,
      type = group.groupType,
      sourceLanguage = group.sourceLanguage,
      targetLanguage = group.targetLanguage;

  bool get _isVocabulary => type == GroupType.vocabulary;

  VocabularyBox toNewBox() => VocabularyBox(
    id: const Uuid().v4(),
    name: name,
    description: description,
    vocabularies: const [],
    type: type.name,
    sourceLanguage: _isVocabulary ? sourceLanguage : null,
    targetLanguage: _isVocabulary ? targetLanguage : null,
    groupId: groupId ?? '',
  );

  /// [box] with the editable details of this draft.
  VocabularyBox applyTo(VocabularyBox box) => box.copyWith(
    name: name,
    description: description,
    sourceLanguage: _isVocabulary ? sourceLanguage : null,
    targetLanguage: _isVocabulary ? targetLanguage : null,
  );
}
