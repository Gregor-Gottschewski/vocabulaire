import 'package:vocabulaire/features/subscription/services/usage_service.dart';

abstract class AudioSyncService {
  Future<void> uploadAudio(String groupId, String boxId, String vocabId);
  Future<void> deleteAudio(String groupId, String boxId, String vocabId);
}

class WebAudioSyncService implements AudioSyncService {
  bool get _isPremium => UsageService.instance.listenable.value.isPremium;

  @override
  Future<void> deleteAudio(String groupId, String boxId, String vocabId) async {
    // TODO: implement deleteAudio
    throw UnimplementedError();
  }

  @override
  Future<void> uploadAudio(String groupId, String boxId, String vocabId) async {
    if (!_isPremium) return;
  }
}