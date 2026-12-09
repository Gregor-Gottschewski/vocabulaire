import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:vocabulaire/core/errors/app_exception.dart';
import 'package:vocabulaire/core/models/app_language.dart';
import 'package:vocabulaire/features/boxes/repositories/box_repository.dart';
import 'package:vocabulaire/features/sentence_finder/controllers/sentence_repository.dart';
import 'package:vocabulaire/features/sentence_finder/controllers/sentence_repository_exception.dart';
import 'package:vocabulaire/features/sentence_finder/models/Sentence.dart';
import 'package:vocabulaire/features/sentence_finder/models/get_sentence_filter.dart';
import 'package:vocabulaire/features/sentence_finder/models/license.dart';
import 'package:vocabulaire/features/sentence_finder/models/search_sentence_filter.dart';
import 'package:vocabulaire/features/sentence_finder/models/sentence_suggestion.dart';
import 'package:vocabulaire/features/vocabulary/services/vocabulary_audio_service.dart';

/// Controller for searching phrase suggestions via a [SentenceRepository].
class SentenceFinderController extends ChangeNotifier {
  final SentenceRepository _repository;
  final BoxRepository _boxes;
  final VocabularyAudioService _audio;
  final http.Client _client;
  final int _targetCount;

  List<SentenceSuggestion> _sentences = const [];
  SentenceRepositoryException? _error;
  bool _isLoading = false;
  bool _disposed = false;

  /// Identifies the latest search; results of older searches are discarded.
  int _searchToken = 0;

  SentenceFinderController({
    required SentenceRepository repository,
    int targetCount = 10,
    BoxRepository? boxes,
    VocabularyAudioService? audio,
    http.Client? client,
  }) : _repository = repository,
       _targetCount = targetCount,
       _boxes = boxes ?? BoxRepository(),
       _audio = audio ?? VocabularyAudioService.instance,
       _client = client ?? http.Client();

  List<SentenceSuggestion> get sentences => _sentences;

  bool get isLoading => _isLoading;

  /// The last error, or null if the last search succeeded.
  SentenceRepositoryException? get error => _error;

  Future<void> search(
    String query,
    Language language,
    Language translationLanguage,
  ) async {
    final token = ++_searchToken;
    final trimmed = query.trim();

    _error = null;
    if (trimmed.isEmpty) {
      _sentences = const [];
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final filter = SearchSentenceFilter(
        query: trimmed,
        language: language,
        license: License.cc_by_20_fr,
        translationLanguage: translationLanguage,
        limit: _targetCount,
      );

      var results = await _repository.searchSentences(filter);
      if (token != _searchToken) return;

      if (results.length < _targetCount) {
        final fallback = await _repository.searchSentences(
          filter.copyWith(isDirectTranslation: false, hasAudio: false),
        );
        if (token != _searchToken) return;
        results = _mergeById(results, fallback).take(_targetCount).toList();
      }

      results.removeWhere(
        (s) => s.translations == null || s.translations!.isEmpty,
      );

      _sentences = results.map((s) => s.toSuggestion()).toList();
      notifyListeners();

      final enriched = await _enrich(results, translationLanguage);
      if (token != _searchToken) return;
      _sentences = enriched;
    } on SentenceRepositoryException catch (e) {
      if (token != _searchToken) return;
      _error = e;
    } finally {
      if (token == _searchToken) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Keeps the order of [primary], appends unseen entries of [secondary].
  List<Sentence> _mergeById(List<Sentence> primary, List<Sentence> secondary) {
    final seen = <int>{};
    return [...primary, ...secondary].where((s) => seen.add(s.id)).toList();
  }

  /// Loads details (audio, translations) per sentence.
  Future<List<SentenceSuggestion>> _enrich(
    List<Sentence> sentences,
    Language translationLanguage,
  ) {
    return Future.wait(
      sentences.map((sentence) async {
        if (sentence.audios.isNotEmpty) return sentence.toSuggestion();
        try {
          final Sentence s = await _repository.getSentence(
            GetSentenceFilter(
              id: sentence.id,
              language: translationLanguage,
              isDirect: false,
            ),
          );
          final hasTranslation = s.translations?.isNotEmpty ?? false;
          return (hasTranslation
                  ? s
                  : s.copyWith(translations: sentence.translations))
              .toSuggestion();
        } on SentenceRepositoryException {
          return sentence.toSuggestion();
        }
      }),
    );
  }

  /// Stores [suggestion] in box [boxId] together with its recording.
  /// A card whose front already exists in the box is skipped.
  ///
  /// Returns false if the card was stored but its recording could not be
  /// downloaded. Throws an [AppException] if the card could not be stored.
  Future<bool> save(SentenceSuggestion suggestion, String boxId) async {
    final vocabulary = suggestion.vocabulary;
    final box = _boxes.getBox(boxId);
    if (box == null) throw AppException(AppError.addVocabularyFailed);
    if (box.vocabularies.any((v) => v.word == vocabulary.word)) return true;

    final audioSaved = await _downloadAudio(suggestion);
    try {
      await _boxes.addVocabularyToBox(boxId, vocabulary);
    } on AppException {
      await _audio.deleteLocal(vocabulary.id);
      rethrow;
    } catch (e) {
      await _audio.deleteLocal(vocabulary.id);
      throw AppException(AppError.addVocabularyFailed, details: e);
    }
    if (audioSaved && !_boxes.isLocal(boxId)) {
      _audio.enqueueUpload(box.groupId, boxId, vocabulary.id);
    }
    return audioSaved || suggestion.audioUrl == null;
  }

  /// Downloads the recording (an MP3 file) to its place in the audio folder.
  /// Into a separate file first, so that an interrupted download is never
  /// mistaken for the recording.
  Future<bool> _downloadAudio(SentenceSuggestion suggestion) async {
    final url = suggestion.audioUrl;
    if (url == null) return false;
    final id = suggestion.vocabulary.id;
    final partial = File('${_audio.newFile(id, extension: '.mp3').path}.part');
    try {
      final response = await _client
          .get(url)
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        return false;
      }
      await partial.writeAsBytes(response.bodyBytes);
      await partial.rename(_audio.newFile(id, extension: '.mp3').path);
      return true;
    } on IOException {
      return _discardAudio(partial);
    } on http.ClientException {
      return _discardAudio(partial);
    } on TimeoutException {
      return _discardAudio(partial);
    }
  }

  Future<bool> _discardAudio(File partial) async {
    if (await partial.exists()) await partial.delete();
    return false;
  }

  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
