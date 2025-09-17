// lib/main.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Features
import 'package:starsense/src/features/chart/chart_page.dart';
import 'package:starsense/src/features/compatibility/compatibility_page.dart';
import 'package:starsense/src/features/onboarding/profile_setup_page.dart';
import 'package:starsense/src/features/onboarding/sign_in_page.dart';
import 'package:starsense/src/features/onboarding/sign_up_page.dart';
import 'package:starsense/src/features/profile/profile_page.dart';
import 'package:starsense/src/features/settings/settings_controller.dart';
import 'package:starsense/src/features/settings/settings_page.dart';
import 'src/features/home/home_page.dart';
import 'src/models/profile_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase init (different for web vs mobile)
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyASiM70qf3FdTAmVTkLJFZQoRSvP9h02As",
        authDomain: "starsense-d8933.firebaseapp.com",
        projectId: "starsense-d8933",
        storageBucket: "starsense-d8933.appspot.com",
        messagingSenderId: "472414783502",
        appId: "1:472414783502:web:c5ccc0b0cecd636189d45f",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  // Hive init
  await Hive.initFlutter();
  Hive.registerAdapter(ProfileModelAdapter());
  await Hive.openBox<ProfileModel>('profiles');
  await Hive.openBox('session'); // 👈 session storage

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

/// Check if session is still valid
Future<String> getInitialRoute() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return '/sign-in';

  final box = Hive.box('session');
  final lastExit = DateTime.tryParse(box.get('lastExit', defaultValue: '') ?? '');
  if (lastExit != null) {
    final diff = DateTime.now().difference(lastExit);
    if (diff.inMinutes <= 5) {
      return '/home';
    }
  }
  return '/sign-in';
}

/// Save exit time
class SessionManager with WidgetsBindingObserver {
  void init() {
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.inactive) {
      final box = Hive.box('session');
      box.put('lastExit', DateTime.now().toIso8601String());
    }
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String? initialRoute;

  @override
  void initState() {
    super.initState();
    SessionManager().init();
    _init();
  }

  Future<void> _init() async {
    final route = await getInitialRoute();
    setState(() {
      initialRoute = route;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (initialRoute == null) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final router = GoRouter(
      initialLocation: initialRoute, // 👈 dynamic start
      routes: [
        GoRoute(path: '/sign-in', builder: (_, __) => const SignInPage()),
        GoRoute(path: '/sign-up', builder: (_, __) => const SignUpPage()),
        GoRoute(path: '/profile-setup', builder: (_, __) => const ProfileSetupPage()),
        GoRoute(path: '/home', builder: (_, __) => const HomePage()),
        GoRoute(path: '/chart', builder: (_, __) => const ChartPage()),
        GoRoute(path: '/profile', builder: (_, __) => const ProfilePage()),
        GoRoute(path: '/settings', builder: (_, __) => const SettingsPage()),
        GoRoute(path: '/compatibility', builder: (_, __) => const CompatibilityPage()),
      ],
    );

    return Consumer(
      builder: (context, ref, _) {
        final settings = ref.watch(settingsProvider);

        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'StarSense',
          themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            primarySwatch: Colors.deepPurple,
            useMaterial3: true,
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            primarySwatch: Colors.deepPurple,
            useMaterial3: true,
            brightness: Brightness.dark,
          ),
          routerConfig: router,
        );
      },
    );
  }
}
