import 'package:fsrs/fsrs.dart';

import 'package:vocabulaire/features/vocabulary/models/conjugation.dart';
import 'package:vocabulaire/features/vocabulary/models/vocabulary.dart';

/// Something that can appear as an independent card in a review session.
sealed class ReviewableItem {
  String get id;

  Map<String, dynamic> get cardData;

  Card get card => Card.fromMap(cardData);

  /// Text shown on the front of the card.
  String get frontText;

  /// Text shown on the back of the card, after reveal.
  String get backText;

  /// The [Vocabulary] this item belongs to (itself, for [VocabularyItem]).
  Vocabulary get parentVocabulary;

  /// A copy of this item with new review data, also contained in its
  /// [parentVocabulary].
  ReviewableItem withCardData(Map<String, dynamic> cardData);
}

class VocabularyItem extends ReviewableItem {
  final Vocabulary vocabulary;

  VocabularyItem(this.vocabulary);

  @override
  String get id => vocabulary.id;

  @override
  Map<String, dynamic> get cardData => vocabulary.cardData;

  @override
  String get frontText => vocabulary.word;

  @override
  String get backText => vocabulary.meaning;

  @override
  Vocabulary get parentVocabulary => vocabulary;

  @override
  VocabularyItem withCardData(Map<String, dynamic> cardData) =>
      VocabularyItem(vocabulary.copyWith(cardData: cardData));
}

class ConjugationItem extends ReviewableItem {
  final Vocabulary parent;
  final Conjugation conjugation;

  ConjugationItem(this.parent, this.conjugation);

  @override
  String get id => conjugation.id;

  @override
  Map<String, dynamic> get cardData => conjugation.cardData;

  @override
  String get frontText => '(${conjugation.temps}) ${parent.word}';

  @override
  String get backText => conjugation.forms;

  @override
  Vocabulary get parentVocabulary => parent;

  @override
  ConjugationItem withCardData(Map<String, dynamic> cardData) {
    final updated = conjugation.copyWith(cardData: cardData);
    final conjugations = parent.conjugations
        .map((c) => c.id == updated.id ? updated : c)
        .toList();
    return ConjugationItem(
      parent.copyWith(conjugations: conjugations),
      updated,
    );
  }
}
