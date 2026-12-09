import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:vocabulaire/features/sentence_finder/controllers/sentence_repository_exception.dart';
import 'package:vocabulaire/features/sentence_finder/models/Sentence.dart';
import 'package:http/http.dart' as http;
import 'package:vocabulaire/features/sentence_finder/models/get_sentence_filter.dart';
import 'package:vocabulaire/features/sentence_finder/models/search_sentence_filter.dart';

abstract class SentenceRepository {
  Future<List<Sentence>> searchSentences(SearchSentenceFilter filter);

  /// Throws [SentenceNotFoundException] if the sentence does not exist.
  Future<Sentence> getSentence(GetSentenceFilter filter);
}

class ApiSentenceRepository implements SentenceRepository {
  static const tatoebaApi = "api.tatoeba.org";
  static const _timeout = Duration(seconds: 10);

  final http.Client _client;

  ApiSentenceRepository({http.Client? client})
    : _client = client ?? http.Client();

  @override
  Future<Sentence> getSentence(GetSentenceFilter filter) async {
    final uri = Uri.https(
      tatoebaApi,
      "/v1/sentences/${filter.id}",
      filter.toQueryParams(),
    );
    final body = await _getJson(uri);

    try {
      return Sentence.fromJson(body['data'] as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw InvalidResponseException(e);
    }
  }

  @override
  Future<List<Sentence>> searchSentences(SearchSentenceFilter filter) async {
    final uri = Uri.https(tatoebaApi, "/v1/sentences", filter.toQueryParams());
    final body = await _getJson(uri);

    try {
      return (body['data'] as List<dynamic>)
          .map((e) => Sentence.fromJson(e as Map<String, dynamic>))
          .toList();
    } on TypeError catch (e) {
      // Missing/null required field or wrong type.
      throw InvalidResponseException(e);
    }
  }

  /// Performs a GET request and returns the decoded JSON object.
  /// Throws a [SentenceRepositoryException] on any failure.
  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(_timeout);
    } on TimeoutException {
      throw const RequestTimeoutException();
    } on SocketException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    }

    final status = response.statusCode;
    if (status == 429) {
      final seconds = int.tryParse(response.headers['retry-after'] ?? '');
      throw RateLimitException(
        retryAfter: seconds == null ? null : Duration(seconds: seconds),
      );
    }
    if (status == 404) throw const SentenceNotFoundException();
    if (status >= 500) throw ServerException(status);
    if (status != 200) throw BadRequestException(status);

    try {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException catch (e) {
      throw InvalidResponseException(e);
    } on TypeError catch (e) {
      throw InvalidResponseException(e);
    }
  }
}
