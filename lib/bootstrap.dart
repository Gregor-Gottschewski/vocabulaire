import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart'
    show PlatformDispatcher, debugPrint, kDebugMode, kIsWeb, kReleaseMode;
import 'package:flutter/widgets.dart';
import 'package:vocabulaire/app/app.dart';
import 'package:vocabulaire/flavors.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:vocabulaire/features/settings/controllers/settings_controller.dart';
import 'package:vocabulaire/features/settings/models/app_settings.dart';
import 'package:vocabulaire/core/services/app_paths.dart';
import 'package:vocabulaire/features/vocabulary/models/conjugation.dart';
import 'package:vocabulaire/features/vocabulary/models/pending_audio_upload.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/groups/models/vocabulary_group.dart';
import 'package:vocabulaire/features/vocabulary/models/vocabulary.dart';

/// When enabled, the local Firebase emulator will be used
const bool _useFirebaseEmulator = bool.fromEnvironment('USE_FIREBASE_EMULATOR');
const bool _useDebugProvider = bool.fromEnvironment('USE_DEBUG_PROVIDER');
const String _debugToken = String.fromEnvironment('DEBUG_TOKEN');

Future<void> bootstrap(Flavor flavor) async {
  WidgetsFlutterBinding.ensureInitialized();
  FlavorConfig.init(flavor);
  await Firebase.initializeApp(options: FlavorConfig.instance.firebaseOptions);

  FlutterError.onError = (errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  if (kDebugMode && _useFirebaseEmulator) {
    FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
    await FirebaseStorage.instance.useStorageEmulator('localhost', 9199);
    await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
    FirebaseFunctions.instanceFor(
      region: 'europe-west1',
    ).useFunctionsEmulator('localhost', 5001);
  }

  await FirebaseAppCheck.instance.activate(
    providerApple: kReleaseMode || !_useDebugProvider
        ? const AppleAppAttestWithDeviceCheckFallbackProvider()
        : const AppleDebugProvider(debugToken: _debugToken),
    providerWeb: kReleaseMode || !_useDebugProvider
        ? null
        : WebDebugProvider(),
  );

  if (!kIsWeb) {
    await Hive.initFlutter();
    await AppPaths.init();

    Hive.registerAdapter(VocabularyAdapter());
    Hive.registerAdapter(VocabularyBoxAdapter());
    Hive.registerAdapter(AppSettingsAdapter());
    Hive.registerAdapter(PendingAudioUploadAdapter());
    Hive.registerAdapter(ConjugationAdapter());
    Hive.registerAdapter(VocabularyGroupAdapter());

    try {
      await Hive.openBox<VocabularyBox>('boxes');
      await Hive.openBox<VocabularyGroup>('groups');
      await Hive.openBox<AppSettings>(SettingsController.settingsBoxName);
      await Hive.openBox<PendingAudioUpload>('pendingAudioUploads');
    } on FileSystemException catch (_) {
      debugPrint(
        "Hive box file locked. Another instance of Vocabulaire is running.",
      );
      exit(1);
    }
  }

  runApp(const MyApp());
}
