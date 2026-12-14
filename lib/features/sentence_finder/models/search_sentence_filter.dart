import 'package:vocabulaire/core/models/app_language.dart';
import 'package:vocabulaire/features/sentence_finder/models/license.dart';
import 'package:vocabulaire/features/sentence_finder/models/sort.dart';

class SearchSentenceFilter {
  final String query;
  final Language language;
  final License license;
  final Language translationLanguage;
  final bool isDirectTranslation;
  final bool isUnapproved;
  final bool isUnapprovedTranslation;
  final bool hasAudio;
  final Sort sort;
  final int limit;

  const SearchSentenceFilter({
    required this.query,
    required this.language,
    required this.license,
    required this.translationLanguage,
    this.isDirectTranslation = true,
    this.isUnapproved = false,
    this.isUnapprovedTranslation = false,
    this.hasAudio = true,
    this.sort = Sort.relevance,
    this.limit = 10,
  });

  Map<String, dynamic> toQueryParams() {
    return {
      "q": query,
      "lang": language.iso639_3,
      "license": license.name,
      "trans:lang": translationLanguage.iso639_3,
      "trans:is_direct": isDirectTranslation ? "yes" : "no",
      "trans:is_unapproved": isUnapprovedTranslation ? "yes" : "no",
      "is_unapproved": isUnapproved ? "yes" : "no",
      "has_audio": hasAudio ? "yes" : "no",
      "sort": sort.s,
      // Without it the API leaves out the recordings.
      "include": "audios",
      "limit": limit.toString(),
    };
  }

  SearchSentenceFilter copyWith({
    String? query,
    Language? language,
    License? license,
    Language? translationLanguage,
    bool? isDirectTranslation,
    bool? isUnapproved,
    bool? isUnapprovedTranslation,
    bool? hasAudio,
    Sort? sort,
    int? limit,
  }) {
    return SearchSentenceFilter(
      query: query ?? this.query,
      language: language ?? this.language,
      license: license ?? this.license,
      translationLanguage: translationLanguage ?? this.translationLanguage,
      isDirectTranslation: isDirectTranslation ?? this.isDirectTranslation,
      isUnapproved: isUnapproved ?? this.isUnapproved,
      isUnapprovedTranslation:
          isUnapprovedTranslation ?? this.isUnapprovedTranslation,
      hasAudio: hasAudio ?? this.hasAudio,
      sort: sort ?? this.sort,
      limit: limit ?? this.limit,
    );
  }
}
