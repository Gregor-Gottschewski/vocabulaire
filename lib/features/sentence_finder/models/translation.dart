import 'package:vocabulaire/features/sentence_finder/models/license.dart';

class Translation {
  /// Whether this translation is direct (if value is true) or indirect
  final bool isDirect;
  final int id;
  final String text;
  final String? language;
  final License license;
  final String? owner;
  final bool isUnapproved;

  const Translation({
    required this.isDirect,
    required this.id,
    required this.text,
    this.language,
    required this.license,
    this.owner,
    required this.isUnapproved,
  });

  factory Translation.fromJson(Map<String, dynamic> json) {
    return Translation(
      isDirect: json["is_direct"],
      id: json["id"],
      text: json["text"],
      language: json["lang"],
      license: License.fromString(json["license"]),
      owner: json["owner"],
      isUnapproved: json["is_unapproved"],
    );
  }
}
