import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/vocabulary/models/vocabulary.dart';

/// A vocabulary together with the box containing it.
typedef BoxVocabulary = ({
  String boxKey,
  VocabularyBox box,
  Vocabulary vocabulary,
});

/// The vocabularies of all [boxes], sorted by word.
List<BoxVocabulary> listVocabularies(
  List<MapEntry<String, VocabularyBox>> boxes,
) =>
    [
      for (final entry in boxes)
        for (final vocabulary in entry.value.vocabularies)
          (boxKey: entry.key, box: entry.value, vocabulary: vocabulary),
    ]..sort(
      (a, b) =>
          _sortKey(a.vocabulary.word).compareTo(_sortKey(b.vocabulary.word)),
    );

final _specialCharacters = RegExp(r'[()\[\]{}!?"]');

/// The [word] as used for sorting: lowercase and without special characters.
String _sortKey(String word) =>
    word.toLowerCase().replaceAll(_specialCharacters, '').trim();

/// The [items] whose word or meaning contains [query], ignoring case.
List<BoxVocabulary> searchVocabularies(
  List<BoxVocabulary> items,
  String query,
) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) return items;
  return items
      .where(
        (item) =>
            item.vocabulary.word.toLowerCase().contains(normalized) ||
            item.vocabulary.meaning.toLowerCase().contains(normalized),
      )
      .toList();
}
