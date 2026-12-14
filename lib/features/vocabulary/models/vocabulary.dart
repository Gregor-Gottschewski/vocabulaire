import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fsrs/fsrs.dart';
import 'package:hive/hive.dart';

import 'package:vocabulaire/features/vocabulary/models/conjugation.dart';
import 'package:vocabulaire/core/models/firestore_converters.dart';

part 'vocabulary.g.dart';

/// A model representing a vocabulary word.
/// It contains the word itself, its meaning, an example sentence, and an id.
@HiveType(typeId: 0, adapterName: 'VocabularyAdapter')
class Vocabulary {
  @HiveField(0)
  final String word;

  @HiveField(1)
  final String meaning;

  @HiveField(2)
  final String example;

  @HiveField(3)
  final Map<String, dynamic> cardData;

  @HiveField(4)
  final String id;

  /// Whether the locally recorded/generated audio for this vocabulary has
  /// been uploaded to Firebase Storage.
  @HiveField(5, defaultValue: false)
  final bool audioSynced;

  /// Conjugated forms of this vocabulary, each reviewed independently.
  @HiveField(6, defaultValue: <Conjugation>[])
  final List<Conjugation> conjugations;

  Card get card => Card.fromMap(cardData);

  Vocabulary({
    required this.word,
    required this.meaning,
    required this.example,
    required this.cardData,
    required this.id,
    this.audioSynced = false,
    this.conjugations = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'word': word,
      'meaning': meaning,
      'example': example,
      'cardData': cardData,
      'id': id,
      'conjugations': conjugations.map((c) => c.toMap()).toList(),
    };
  }

  factory Vocabulary.fromMap(Map<String, dynamic> map) {
    return Vocabulary(
      word: map['word'] as String,
      meaning: map['meaning'] as String,
      example: map['example'] as String,
      cardData: Map<String, dynamic>.from(map['cardData'] as Map),
      id: map['id'] as String,
      conjugations:
          (map['conjugations'] as List<dynamic>?)
              ?.map(
                (c) => Conjugation.fromMap(Map<String, dynamic>.from(c as Map)),
              )
              .toList() ??
          [],
    );
  }

  /// Firestore representation of the core vocabulary fields.
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'word': word,
      'meaning': meaning,
      'example': example,
      'card': FirestoreConverters.cardDataToFirestore(cardData),
      'audioSynced': audioSynced,
      'conjugations': conjugations.map((c) => c.toFirestore()).toList(),
    };
  }

  factory Vocabulary.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Vocabulary(
      word: data['word'] as String,
      meaning: data['meaning'] as String,
      example: data['example'] as String,
      cardData: FirestoreConverters.cardDataFromFirestore(
        Map<String, dynamic>.from(data['card'] as Map),
      ),
      id: data['id'] as String? ?? doc.id,
      audioSynced: data['audioSynced'] as bool? ?? false,
      conjugations:
          (data['conjugations'] as List<dynamic>?)
              ?.map(
                (c) => Conjugation.fromFirestore(
                  Map<String, dynamic>.from(c as Map),
                ),
              )
              .toList() ??
          [],
    );
  }

  Vocabulary copyWith({
    String? word,
    String? meaning,
    String? example,
    Map<String, dynamic>? cardData,
    String? id,
    bool? audioSynced,
    List<Conjugation>? conjugations,
  }) {
    return Vocabulary(
      word: word ?? this.word,
      meaning: meaning ?? this.meaning,
      example: example ?? this.example,
      cardData: cardData ?? this.cardData,
      id: id ?? this.id,
      audioSynced: audioSynced ?? this.audioSynced,
      conjugations: conjugations ?? this.conjugations,
    );
  }
}
