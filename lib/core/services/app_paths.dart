import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class AppPaths {
  static late final Directory _applicationDocumentsBaseDir;
  static late final Directory _applicationSupportBaseDir;
  static late final Directory _applicationTempBaseDir;
  static late final String audioDirPath;
  static late final String audioTempDirPath;

  static Future<void> init() async {
    _applicationDocumentsBaseDir = await getApplicationDocumentsDirectory();
    _applicationSupportBaseDir = await getApplicationSupportDirectory();
    _applicationTempBaseDir = await getTemporaryDirectory();
    audioDirPath = p.join(_applicationDocumentsBaseDir.path, 'audio');
    audioTempDirPath = p.join(_applicationTempBaseDir.path, 'audio_pending');
    final dir = Directory(audioDirPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final tempDir = Directory(audioTempDirPath);
    if (!await tempDir.exists()) {
      await tempDir.create(recursive: true);
    }
    final exportDir = applicationExportBaseDirectory;
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }
  }

  /// Extensions a recording can have: `.m4a` for recorded and generated audio,
  /// `.mp3` for downloaded sentences. Apple's player decides by the file
  /// extension, so a recording keeps the one of its real format.
  static const audioExtensions = ['.m4a', '.mp3'];

  static String audioFilePath(String cardId, {String extension = '.m4a'}) {
    return p.join(audioDirPath, '$cardId$extension');
  }

  /// All places a recording of [cardId] can be stored in.
  static List<File> audioFiles(String cardId) => [
    for (final extension in audioExtensions)
      File(audioFilePath(cardId, extension: extension)),
  ];

  /// The recording of [cardId], or the `.m4a` location if it has none yet.
  static File audioFile(String cardId) {
    final files = audioFiles(cardId);
    return files.firstWhere((f) => f.existsSync(), orElse: () => files.first);
  }

  static String audioTempFilePath(String cardId) {
    return p.join(audioTempDirPath, '$cardId.m4a');
  }

  static File audioTempFile(String cardId) => File(audioTempFilePath(cardId));

  static Directory get applicationExtractDirectory =>
      Directory(p.join(_applicationTempBaseDir.path, 'extracted'));

  static Directory get applicationExportBaseDirectory =>
      Directory(p.join(_applicationSupportBaseDir.path, "export"));

  static Future<Directory> createBoxExportDirectory() async => Directory(
    p.join(applicationExportBaseDirectory.path, Uuid().v4()),
  ).create(recursive: true);

  static Future<Directory> createBulkExportDirectory() async => Directory(
    p.join(_applicationTempBaseDir.path, "bulk_export", Uuid().v4()),
  ).create(recursive: true);
}
