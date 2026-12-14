import 'package:vocabulaire/features/vocabulary/models/vocabulary.dart';

/// A card proposed by the sentence finder, with the recording to store along.
class SentenceSuggestion {
  final Vocabulary vocabulary;

  /// Location of the recording of the sentence, null if there is none.
  final Uri? audioUrl;

  const SentenceSuggestion({required this.vocabulary, this.audioUrl});
}
