import 'package:flutter/widgets.dart';
import 'package:fsrs/fsrs.dart' hide State;
import 'package:uuid/uuid.dart';
import 'package:vocabulaire/core/errors/app_exception.dart';
import 'package:vocabulaire/core/models/group_type.dart';
import 'package:vocabulaire/features/boxes/repositories/box_repository.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/vocabulary/controllers/audio_clip_controller.dart';
import 'package:vocabulaire/features/vocabulary/models/card_data.dart';
import 'package:vocabulaire/features/vocabulary/models/conjugation.dart';
import 'package:vocabulaire/features/vocabulary/models/vocabulary.dart';
import 'package:vocabulaire/features/vocabulary/services/tts_service.dart';
import 'package:vocabulaire/features/vocabulary/services/vocabulary_audio_service.dart';

/// Whether the input of the editor can be saved.
enum SaveCheck { ok, missingInput, duplicate }

/// Input state of one conjugation.
class ConjugationRow {
  ConjugationRow(this.conjugation)
    : temps = TextEditingController(text: conjugation.temps),
      forms = TextEditingController(text: conjugation.forms);

  final Conjugation conjugation;
  final TextEditingController temps;
  final TextEditingController forms;

  String get id => conjugation.id;

  Conjugation toConjugation() =>
      conjugation.copyWith(temps: temps.text.trim(), forms: forms.text.trim());

  void dispose() {
    temps.dispose();
    forms.dispose();
  }
}

/// Controller for creating and editing a vocabulary of one box.
class VocabularyEditorController extends ChangeNotifier {
  VocabularyEditorController({
    required this.boxId,
    required this.box,
    Vocabulary? vocabulary,
    int number = 0,
    BoxRepository? boxes,
    VocabularyAudioService? audioService,
  }) : isEditing = vocabulary != null,
       _number = number,
       _boxes = boxes ?? BoxRepository(),
       _audioService = audioService ?? VocabularyAudioService.instance {
    _vocabulary = vocabulary ?? _boxes.createVocabulary();
    audio = AudioClipController(
      groupId: box.groupId,
      boxId: boxId,
      boxes: _boxes,
      audio: _audioService,
    );

    front.text = _vocabulary.word;
    back.text = _vocabulary.meaning;
    description.text = _vocabulary.example;
    for (final conjugation in _vocabulary.conjugations) {
      _addRow(conjugation);
    }
    for (final controller in [front, back, description]) {
      controller.addListener(_markDirty);
    }

    audio.load(
      _vocabulary.id,
      hasCommitted: isEditing && _audioService.hasRecording(_vocabulary.id),
    );
    audio.onModified = _markDirty;
    audio.addListener(_notify);
  }

  static const int maxConjugations = 4;

  final String boxId;
  final VocabularyBox box;
  final bool isEditing;
  final BoxRepository _boxes;
  final VocabularyAudioService _audioService;
  late final AudioClipController audio;

  final TextEditingController front = TextEditingController();
  final TextEditingController back = TextEditingController();
  final TextEditingController description = TextEditingController();
  final List<ConjugationRow> _rows = [];

  late Vocabulary _vocabulary;
  int _number;
  bool _isDirty = false;
  bool _isSaving = false;
  bool _canForget = true;
  bool _disposed = false;

  Vocabulary get vocabulary => _vocabulary;

  /// Position of a new vocabulary within its box, starting at 0.
  int get number => _number;

  bool get isDirty => _isDirty;

  bool get isSaving => _isSaving;

  /// Whether [forget] and [resetRating] were not used yet.
  bool get canForget => _canForget;

  List<ConjugationRow> get conjugations => List.unmodifiable(_rows);

  bool get supportsConjugations => box.groupType == GroupType.vocabulary;

  bool get canAddConjugation => _rows.length < maxConjugations;

  bool get supportsTts =>
      box.groupType == GroupType.vocabulary && box.targetAppLanguage != null;

  int get backLength => back.text.trim().length;

  bool get canGenerateTts =>
      backLength > 0 && backLength <= TtsService.maxChars;

  bool get isTooLongForTts => supportsTts && backLength > TtsService.maxChars;

  void addConjugation() {
    if (!canAddConjugation) return;
    _addRow(
      Conjugation(
        temps: '',
        forms: '',
        cardData: newCardData(),
        id: const Uuid().v4(),
      ),
    );
    _markDirty();
  }

  void removeConjugation(String id) {
    final index = _rows.indexWhere((row) => row.id == id);
    if (index < 0) return;
    _rows.removeAt(index).dispose();
    _markDirty();
  }

  /// Rates the vocabulary as forgotten.
  void forget() => _replaceCard(
    Scheduler().reviewCard(_vocabulary.card, Rating.again).card.toMap(),
  );

  /// Resets the learning progress.
  void resetRating() => _replaceCard(newCardData());

  void _replaceCard(Map<String, dynamic> cardData) {
    _canForget = false;
    _vocabulary = _vocabulary.copyWith(cardData: cardData);
    _markDirty();
  }

  SaveCheck check() {
    final word = front.text.trim();
    if (word.isEmpty || back.text.trim().isEmpty) return SaveCheck.missingInput;
    if (!isEditing) {
      final existing = _boxes.getBox(boxId)?.vocabularies ?? box.vocabularies;
      if (existing.any((v) => v.word == word)) return SaveCheck.duplicate;
    }
    return SaveCheck.ok;
  }

  /// Stores the vocabulary and its recording. Callers have to [check] first.
  /// Throws an [AppException] if the vocabulary could not be stored.
  Future<void> save() async {
    _isSaving = true;
    _notify();
    try {
      await audio.stopRecording();
      _vocabulary = _vocabulary.copyWith(
        word: front.text.trim(),
        meaning: back.text.trim(),
        example: description.text.trim(),
        conjugations: _rows
            .map((row) => row.toConjugation())
            .where((c) => c.temps.isNotEmpty || c.forms.isNotEmpty)
            .toList(),
      );
      try {
        if (isEditing) {
          _boxes.updateVocabularyInBox(boxId, _vocabulary);
        } else {
          await _boxes.addVocabularyToBox(boxId, _vocabulary);
        }
      } on AppException {
        rethrow;
      } catch (e) {
        throw AppException(AppError.addVocabularyFailed, details: e);
      }
      await audio.commit(wasStored: isEditing);
      _isDirty = false;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  /// Clears the input to enter the next new vocabulary.
  void startNext() {
    _vocabulary = _boxes.createVocabulary();
    _number++;
    _canForget = true;
    front.clear();
    back.clear();
    description.clear();
    for (final row in _rows) {
      row.dispose();
    }
    _rows.clear();
    audio.load(_vocabulary.id, hasCommitted: false);
    _isDirty = false;
    _notify();
  }

  Future<void> generateAudio() async {
    final language = box.targetAppLanguage;
    if (!canGenerateTts || language == null) return;
    try {
      await audio.generate(
        text: back.text.trim(),
        languageCode: language.iso639_1,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(AppError.ttsUnknownError, details: e);
    }
  }

  /// Moves the vocabulary into box [targetBoxId].
  /// Throws an [AppException] if it could not be moved.
  Future<void> moveTo(String targetBoxId) async {
    try {
      await _boxes.moveVocabulary(boxId, targetBoxId, _vocabulary);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(AppError.addVocabularyFailed, details: e);
    }
  }

  /// Removes the vocabulary from its box.
  Future<void> delete() async {
    _boxes.removeVocabularyFromBox(boxId, _vocabulary.id);
    await audio.discard();
  }

  void _addRow(Conjugation conjugation) {
    final row = ConjugationRow(conjugation);
    row.temps.addListener(_markDirty);
    row.forms.addListener(_markDirty);
    _rows.add(row);
  }

  void _markDirty() {
    _isDirty = true;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    audio.dispose();
    front.dispose();
    back.dispose();
    description.dispose();
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }
}
