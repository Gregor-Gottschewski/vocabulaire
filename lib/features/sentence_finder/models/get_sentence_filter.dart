import 'package:vocabulaire/core/models/app_language.dart';

/// Which translations to return along with a sentence.
enum Showtrans {
  all("all"),
  none("none");

  final String s;

  const Showtrans(this.s);
}

/// Parameters for `GET /v1/sentences/{id}` of the Tatoeba API.
class GetSentenceFilter {
  final int id;
  final Showtrans showtrans;

  /// Limit translations to this language. Null means every language.
  final Language? language;
  final bool isDirect;
  final bool isUnapproved;

  const GetSentenceFilter({
    required this.id,
    this.showtrans = Showtrans.all,
    this.language,
    this.isDirect = true,
    this.isUnapproved = false,
  });

  /// Query parameters (the id is part of the path, not the query).
  Map<String, dynamic> toQueryParams() {
    final language = this.language;
    // Without "include" the API leaves out the recordings.
    if (showtrans == Showtrans.none) {
      return {"showtrans": showtrans.s, "include": "audios"};
    }

    return {
      "include": "audios",
      if (language != null) "showtrans:lang": language.iso639_3,
      "showtrans:is_direct": isDirect ? "yes" : "no",
      "showtrans:is_unapproved": isUnapproved ? "yes" : "no",
    };
  }
}
