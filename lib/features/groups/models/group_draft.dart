import 'package:uuid/uuid.dart';
import 'package:vocabulaire/core/models/app_language.dart';
import 'package:vocabulaire/core/models/group_type.dart';
import 'package:vocabulaire/features/groups/models/vocabulary_group.dart';

/// Mutable value holder passed through the group-creation flow's steps.
class GroupDraft {
  String? id;
  GroupType type = GroupType.vocabulary;
  String name = '';
  String? sourceLanguage = Language.german.iso639_1;
  String? targetLanguage = Language.french.iso639_1;

  GroupDraft();

  GroupDraft.fromGroup(VocabularyGroup group)
    : id = group.id,
      type = group.groupType,
      name = group.name,
      sourceLanguage = group.sourceLanguage,
      targetLanguage = group.targetLanguage;

  /// Sets the source language, swapping both if it equals the target.
  void chooseSourceLanguage(String code) {
    if (code == targetLanguage) targetLanguage = sourceLanguage;
    sourceLanguage = code;
  }

  /// Sets the target language, swapping both if it equals the source.
  void chooseTargetLanguage(String code) {
    if (code == sourceLanguage) sourceLanguage = targetLanguage;
    targetLanguage = code;
  }

  VocabularyGroup toNewGroup() {
    final isVocabulary = type == GroupType.vocabulary;
    return VocabularyGroup(
      id: const Uuid().v4(),
      name: name,
      type: type.name,
      sourceLanguage: isVocabulary ? sourceLanguage : null,
      targetLanguage: isVocabulary ? targetLanguage : null,
    );
  }
}
