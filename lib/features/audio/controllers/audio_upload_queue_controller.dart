import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:vocabulaire/features/audio/repositories/audio_upload_repository.dart';
import 'package:vocabulaire/features/vocabulary/models/pending_audio_upload.dart';
import 'package:vocabulaire/features/vocabulary/services/audio_sync_service.dart';

abstract class AudioUploadQueueController {
  void attach();
  void detach();
  void enqueue(final PendingAudioUpload upload);
}

class WebAudioUploadQueueController implements AudioUploadQueueController {

  final AudioUploadRepository _repository = WebAudioUploadRepository.instance;
  final AudioSyncService _audioSyncService = AudioSyncService.instance;

  @override
  void attach() {
    // TODO: implement attach
  }

  @override
  void detach() {
    // TODO: implement detach
  }

  @override
  void enqueue(PendingAudioUpload upload) {
    _repository.enqueue(upload);
  }

  void _upload() async {
    try {
      final uploads = _repository.getQueueImmutable();
      for (final PendingAudioUpload upload in uploads) {
        await _audioSync.uploadAudio(entry.groupId, entry.boxId, entry.id);
        _repository.remove(upload.id);
      }
    }
  }
}

class NativeAudioUploadQueueController implements AudioUploadQueueController {
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  @override
  void attach() {
    // TODO: implement attach
  }

  @override
  void detach() {
    // TODO: implement detach
  }

  @override
  void enqueue(PendingAudioUpload upload) {

  }
}