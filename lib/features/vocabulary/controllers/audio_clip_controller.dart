import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:vocabulaire/features/boxes/repositories/box_repository.dart';
import 'package:vocabulaire/features/vocabulary/services/vocabulary_audio_service.dart';

/// Records, generates and plays the recording of the vocabulary being edited.
/// Changes are staged until [commit] is called.
class AudioClipController extends ChangeNotifier {
  AudioClipController({
    required this.groupId,
    required this.boxId,
    required BoxRepository boxes,
    VocabularyAudioService? audio,
  }) : _boxes = boxes,
       _audio = audio ?? VocabularyAudioService.instance;

  static const Duration maxRecordDuration = Duration(seconds: 30);

  static const RecordConfig _recordConfig = RecordConfig(
    encoder: AudioEncoder.aacLc,
    bitRate: 16000,
    sampleRate: 16000,
    numChannels: 1,
  );

  final String groupId;
  final String boxId;
  final BoxRepository _boxes;
  final VocabularyAudioService _audio;

  // Created on first use, as both need the platform.
  AudioRecorder? _recorderInstance;
  AudioPlayer? _playerInstance;
  StreamSubscription<void>? _playerCompleteSubscription;
  Timer? _recordTimer;

  String _vocabularyId = '';
  bool _hasCommitted = false;
  bool _hasPending = false;
  bool _pendingDelete = false;
  bool _isRecording = false;
  bool _isPlaying = false;
  bool _isGenerating = false;
  bool _disposed = false;
  Duration _duration = Duration.zero;

  /// Called when the user staged a change.
  VoidCallback? onModified;

  bool get isRecording => _isRecording;

  bool get isPlaying => _isPlaying;

  bool get isGenerating => _isGenerating;

  Duration get duration => _duration;

  bool get hasRecording => _hasPending || (_hasCommitted && !_pendingDelete);

  AudioRecorder get _recorder => _recorderInstance ??= AudioRecorder();

  AudioPlayer get _player {
    final existing = _playerInstance;
    if (existing != null) return existing;
    final player = AudioPlayer();
    _playerCompleteSubscription = player.onPlayerComplete.listen((_) {
      _isPlaying = false;
      _notify();
    });
    return _playerInstance = player;
  }

  String get _activePath => _hasPending
      ? _audio.pendingFile(_vocabularyId).path
      : _audio.file(_vocabularyId).path;

  /// Switches to the recording of another vocabulary, dropping staged state.
  void load(String vocabularyId, {required bool hasCommitted}) {
    _vocabularyId = vocabularyId;
    _hasCommitted = hasCommitted;
    _hasPending = false;
    _pendingDelete = false;
    _isGenerating = false;
    _duration = Duration.zero;
    _notify();
    if (hasRecording) unawaited(_loadDuration());
  }

  Future<void> _loadDuration() async {
    await _player.setSourceDeviceFile(_activePath);
    if (_disposed) return;
    _duration = await _player.getDuration() ?? Duration.zero;
    _notify();
  }

  Future<bool> hasMicrophonePermission() => _recorder.hasPermission();

  /// Starts recording, capped at [maxRecordDuration].
  Future<void> startRecording() async {
    await _recorder.start(
      _recordConfig,
      path: _audio.pendingFile(_vocabularyId).path,
    );
    _isRecording = true;
    _duration = Duration.zero;
    _recordTimer?.cancel();
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final next = _duration + const Duration(seconds: 1);
      if (next >= maxRecordDuration) {
        unawaited(stopRecording());
        return;
      }
      _duration = next;
      _notify();
    });
    _notify();
  }

  /// Stops the current recording and stages it.
  Future<void> stopRecording() async {
    if (!_isRecording) return;
    _recordTimer?.cancel();
    _isRecording = false;
    await _recorder.stop();
    _stagePending();
  }

  void _stagePending() {
    _hasPending = true;
    _pendingDelete = false;
    onModified?.call();
    _notify();
  }

  Future<void> togglePlayback() async {
    if (!hasRecording) return;
    if (_isPlaying) {
      await stopPlayback();
      return;
    }
    await _player.play(DeviceFileSource(_activePath));
    _isPlaying = true;
    _notify();
  }

  Future<void> stopPlayback() async {
    if (!_isPlaying) return;
    await _playerInstance?.stop();
    _isPlaying = false;
    _notify();
  }

  /// Stages the removal of the shown recording.
  Future<void> delete() async {
    if (!hasRecording) return;
    if (_hasPending) {
      await _audio.discardPending(_vocabularyId);
      _hasPending = false;
    } else {
      _pendingDelete = true;
    }
    _duration = Duration.zero;
    onModified?.call();
    _notify();
  }

  /// Generates a pronunciation of [text]. If the editor moved on in the
  /// meantime, the result is saved directly or dropped if the vocabulary was
  /// never saved.
  Future<void> generate({
    required String text,
    required String languageCode,
  }) async {
    final vocabularyId = _vocabularyId;
    bool isCurrent() => !_disposed && _vocabularyId == vocabularyId;

    await stopPlayback();
    _isGenerating = true;
    _notify();

    try {
      await _audio.synthesize(
        text: text,
        languageCode: languageCode,
        vocabularyId: vocabularyId,
        destination: _audio.pendingFile(vocabularyId),
      );
      if (!isCurrent()) {
        await _settleLateRecording(vocabularyId);
        return;
      }
      _stagePending();
      await _loadDuration();
    } catch (_) {
      if (isCurrent()) rethrow;
    } finally {
      if (isCurrent()) {
        _isGenerating = false;
        _notify();
      }
    }
  }

  Future<void> _settleLateRecording(String vocabularyId) async {
    final exists =
        _boxes.getBox(boxId)?.vocabularies.any((v) => v.id == vocabularyId) ??
        false;
    if (!exists) {
      await _audio.discardPending(vocabularyId);
      return;
    }
    await _audio.commitPending(vocabularyId);
    if (!_boxes.isLocal(boxId)) {
      _audio.enqueueUpload(groupId, boxId, vocabularyId);
    }
  }

  /// Applies the staged change. [wasStored] tells whether the vocabulary
  /// existed before, so that an online copy may exist.
  Future<void> commit({required bool wasStored}) async {
    final vocabularyId = _vocabularyId;
    final online = !_boxes.isLocal(boxId);

    if (_hasPending) {
      await _audio.commitPending(vocabularyId);
      _hasPending = false;
      _hasCommitted = true;
    } else if (_pendingDelete) {
      if (_audio.hasRecording(vocabularyId)) {
        await _audio.deleteLocal(vocabularyId);
        if (wasStored && online) {
          _audio.deleteRemote(groupId, boxId, vocabularyId);
        }
      }
      _pendingDelete = false;
      _hasCommitted = false;
    }

    if (online && hasRecording) {
      _audio.enqueueUpload(groupId, boxId, vocabularyId);
    }
    _notify();
  }

  /// Drops any staged change.
  Future<void> discard() async {
    if (_hasPending) await _audio.discardPending(_vocabularyId);
    _hasPending = false;
    _pendingDelete = false;
  }

  /// Stops recording and playback without staging anything.
  Future<void> shutdown() async {
    if (_isRecording) {
      _recordTimer?.cancel();
      _isRecording = false;
      await _recorderInstance?.stop();
    }
    await _playerInstance?.stop();
    _isPlaying = false;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _recordTimer?.cancel();
    _playerCompleteSubscription?.cancel();
    _recorderInstance?.dispose();
    _playerInstance?.dispose();
    super.dispose();
  }
}
