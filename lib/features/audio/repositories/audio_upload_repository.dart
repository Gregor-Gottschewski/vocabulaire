import 'package:vocabulaire/features/vocabulary/models/pending_audio_upload.dart';

/// The [WebAudioUploadRepository] manages the audio upload queue.
/// This queue is needed for native implementations to continue audio upload
/// when the app is closed.
/// The web implementation needs this queue to handle background uploads.
abstract class AudioUploadRepository {
  void enqueue(final PendingAudioUpload upload);
  void remove(final String id);
  List<PendingAudioUpload> getQueueImmutable();
}

class WebAudioUploadRepository implements AudioUploadRepository {

  WebAudioUploadRepository._();
  static final WebAudioUploadRepository instance = WebAudioUploadRepository._();

  final List<PendingAudioUpload> _queue = [];

  @override
  void remove(String id) {
    _queue.removeWhere((item) => item.id == id);
  }

  /// Enqueues a new [PendingAudioUpload] to the list.
  /// Duplicates (elements with same id) are added once.
  @override
  void enqueue(PendingAudioUpload upload) {
    if (_queue.any((item) => item.id == upload.id)) {
      return;
    }
    _queue.add(upload);
  }

  @override
  List<PendingAudioUpload> getQueueImmutable() {
    return _queue;
  }

}