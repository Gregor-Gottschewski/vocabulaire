import 'package:uuid/uuid.dart';
import 'package:vocabulaire/features/sentence_finder/models/audio.dart';
import 'package:vocabulaire/features/sentence_finder/models/license.dart';
import 'package:vocabulaire/features/sentence_finder/models/sentence_suggestion.dart';
import 'package:vocabulaire/features/sentence_finder/models/translation.dart';
import 'package:vocabulaire/features/vocabulary/models/card_data.dart';
import 'package:vocabulaire/features/vocabulary/models/vocabulary.dart';

/// [Sentence] represents a sentences returned by the Tatoeba API.
/// See [Get a sentence](https://api.dev.tatoeba.org/openapi#?route=get-/v1/sentences/-id-) in the Tatoeba API.
class Sentence {
  /// Identifier of the sentence
  final int id;

  /// Text or phrase
  final String phrase;

  /// Language code (ISO 639-3) of the language
  final String language;

  /// Sentences that are direct or indirect translations of the parent sentence objet
  final List<Translation>? translations;

  /// Owner of the phrase, can be null
  final String? owner;

  /// License of the phrase: CC BY 2.0 FR, CC0 1.0 and PROBLEM
  final License license;

  /// Whether this sentence is marked as unapproved (if value is true)
  final bool isUnapproved;

  final List<Audio> audios;

  const Sentence({
    required this.id,
    required this.phrase,
    required this.license,
    this.audios = const [],
    this.translations = const [],
    this.owner,
    required this.language,
    required this.isUnapproved,
  });

  factory Sentence.fromJson(Map<String, dynamic> json) {
    return Sentence(
      id: json["id"],
      phrase: json["text"],
      license: License.fromString(json["license"]),
      owner: json["owner"],
      language: json["lang"],
      audios: (json["audios"] as List<dynamic>? ?? [])
          .map((e) => Audio.fromJson(e as Map<String, dynamic>))
          .toList(),
      translations: (json["translations"] as List<dynamic>? ?? [])
          .map((e) => Translation.fromJson(e as Map<String, dynamic>))
          .toList(),
      isUnapproved: json["is_unapproved"],
    );
  }

  Sentence copyWith({
    int? id,
    String? phrase,
    String? language,
    List<Translation>? translations,
    String? owner,
    License? license,
    bool? isUnapproved,
    List<Audio>? audios,
  }) {
    return Sentence(
      id: id ?? this.id,
      phrase: phrase ?? this.phrase,
      language: language ?? this.language,
      translations: translations ?? this.translations,
      owner: owner ?? this.owner,
      license: license ?? this.license,
      isUnapproved: isUnapproved ?? this.isUnapproved,
      audios: audios ?? this.audios,
    );
  }

  /// Card of this sentence: the first translation is the front (source
  /// language), the sentence itself the back (target language).
  Vocabulary toVocabulary() {
    final translation = (translations?.isNotEmpty ?? false)
        ? translations!.first.text
        : "";

    String owners = "";
    if (owner != null && owner!.isNotEmpty) {
      owners = "By $owner;";
    }
    if (audios.isNotEmpty) {
      owners += "Audio by ${audios.first.author}";
    }

    return Vocabulary(
      word: translation,
      meaning: phrase,
      example: owners,
      cardData: newCardData(),
      id: const Uuid().v4(),
    );
  }

  /// Card together with the URL of the first recording, if there is one.
  SentenceSuggestion toSuggestion() => SentenceSuggestion(
    vocabulary: toVocabulary(),
    audioUrl: audios.isEmpty ? null : audios.first.downloadUrl,
  );
}
