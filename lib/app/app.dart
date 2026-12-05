import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/app/session_coordinator.dart';
import 'package:vocabulaire/app/views/home_page.dart';
import 'package:vocabulaire/core/theme/app_theme.dart';
import 'package:vocabulaire/features/auth/views/login_view.dart';
import 'package:vocabulaire/features/auth/views/verify_email_view.dart';
import 'package:vocabulaire/flavors.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  final SessionCoordinator _session = SessionCoordinator();
  StreamSubscription<User?>? _authSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _authSub = FirebaseAuth.instance.userChanges().listen(
      (user) => _session.userChanged(signedIn: _isVerified(user)),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _authSub?.cancel();
    _session.dispose();
    super.dispose();
  }

  bool _isVerified(User? user) => user != null && user.emailVerified;

  /// Refreshes the user and tokens before restarting the services.
  Future<void> _resume() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await user.reload();
      } catch (_) {}
    }
    if (!_isVerified(user)) return;
    try {
      await Future.wait([
        user!.getIdToken(true),
        FirebaseAppCheck.instance.getToken(true),
      ]);
    } catch (_) {}
    _session.resume();
  }

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    switch (state) {
      case AppLifecycleState.resumed:
        await _resume();
      case AppLifecycleState.paused:
        _session.pause();
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: FlavorConfig.instance.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: const [Locale('en'), Locale('de'), Locale('fr')],
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.userChanges(),
        initialData: FirebaseAuth.instance.currentUser,
        builder: (context, snapshot) {
          final user = snapshot.data;
          if (user == null) return const LoginView();
          if (!user.emailVerified) return const VerifyEmailView();
          return const MyHomePage();
        },
      ),
    );
  }
}
