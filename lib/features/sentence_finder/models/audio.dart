import 'package:vocabulaire/features/sentence_finder/models/license.dart';

/// [Audio] contains metadata about a recording.
class Audio {
  final int id;
  final String author;
  final License license;
  final Uri downloadUrl;

  const Audio({
    required this.id,
    required this.author,
    required this.license,
    required this.downloadUrl,
  });

  factory Audio.fromJson(Map<String, dynamic> json) {
    return Audio(
      id: json["id"],
      author: json["author"] as String? ?? "",
      license: License.fromString(json["license"] as String? ?? ""),
      downloadUrl: downloadUrlOf(json["id"]),
    );
  }

  /// The `download_url` given by the API answers with 404 at the moment, so the
  /// file is loaded from the website instead.
  static Uri downloadUrlOf(int id) =>
      Uri.https("tatoeba.org", "/audio/download/$id");
}
