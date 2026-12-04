import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';
import 'package:vocabulaire/core/models/app_language.dart';
import 'package:vocabulaire/core/models/group_type.dart';
import 'package:vocabulaire/core/models/hive_types.dart';

part 'vocabulary_group.g.dart';

@HiveType(
  typeId: HiveTypes.vocabularyGroupTypeId,
  adapterName: 'VocabularyGroupAdapter',
)
class VocabularyGroup {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  /// [GroupType.name] of this group. Immutable after creation.
  @HiveField(2)
  final String type;

  /// [AppLanguage.code] of the source language, only set for [GroupType.vocabulary] groups.
  @HiveField(3)
  final String? sourceLanguage;

  /// [AppLanguage.code] of the target language, only set for [GroupType.vocabulary] groups.
  @HiveField(4)
  final String? targetLanguage;

  /// Soft-delete flag for online synchronization.
  @HiveField(5, defaultValue: false)
  final bool deleted;

  /// Firebase uid of the account owning this group, only relevant for local
  /// groups.
  @HiveField(6, defaultValue: '')
  final String ownerUid;

  final int boxCountOnline;

  GroupType get groupType => GroupType.fromName(type);

  AppLanguage? get sourceAppLanguage => AppLanguage.fromCode(sourceLanguage);

  AppLanguage? get targetAppLanguage => AppLanguage.fromCode(targetLanguage);

  VocabularyGroup({
    required this.id,
    required this.name,
    this.type = 'vocabulary',
    this.sourceLanguage,
    this.targetLanguage,
    this.deleted = false,
    this.ownerUid = '',
    this.boxCountOnline = 0,
  });

  VocabularyGroup copyWith({
    String? id,
    String? name,
    String? type,
    String? sourceLanguage,
    String? targetLanguage,
    bool? deleted,
    String? ownerUid,
    int? boxCountOnline,
  }) {
    return VocabularyGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      deleted: deleted ?? this.deleted,
      ownerUid: ownerUid ?? this.ownerUid,
      boxCountOnline: boxCountOnline ?? this.boxCountOnline,
    );
  }

  /// Firestore representation of the group's own fields
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'sourceLanguage': sourceLanguage,
      'targetLanguage': targetLanguage,
    };
  }

  factory VocabularyGroup.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return VocabularyGroup(
      id: data['id'] as String? ?? doc.id,
      name: data['name'] as String,
      type: data['type'] as String? ?? 'vocabulary',
      sourceLanguage: data['sourceLanguage'] as String?,
      targetLanguage: data['targetLanguage'] as String?,
      deleted: data['deleted'] as bool? ?? false,
      boxCountOnline: (data['boxCountOnline'] as num?)?.toInt() ?? 0,
    );
  }
}
