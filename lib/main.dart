import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

import 'package:dgi_dashboard/firebase_options.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';
import 'package:dgi_dashboard/screens/auth/login_screen.dart';
import 'package:dgi_dashboard/screens/dashboard/dashboard_screen.dart';
import 'package:dgi_dashboard/screens/auth/terms_screen.dart';
import 'package:dgi_dashboard/services/user_storage_service.dart';

import 'package:flutter/foundation.dart';

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();

    // Set preferred orientation only for mobile
    if (!kIsWeb) {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    }

    // Initialize Hive
    await UserStorageService.init();

    // Initialize Firebase. On Android the native side may already have created
    // the default app from google-services.json; reuse it instead of failing.
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } on FirebaseException catch (e) {
      if (e.code != 'duplicate-app') rethrow;
    }

    // Enable Firebase App Check
    // On Web, this requires a ReCaptcha site key.
    // Commenting out for now to ensure the app runs on Web.
    if (!kIsWeb) {
      await FirebaseAppCheck.instance.activate(
        androidProvider: AndroidProvider.debug,
        appleProvider: AppleProvider.debug,
      );
    } else {
      // For web, you MUST provide a webProvider or it might crash during debug in some environments
      // If you have a ReCaptcha V3 site key, use it here.
      // await FirebaseAppCheck.instance.activate(
      //   webProvider: ReCaptchaV3Provider('YOUR_SITE_KEY'),
      // );
    }

    runApp(const MyApp());
  } catch (e) {
    debugPrint('Initialization error: $e');
    // Still try to run the app if possible, or show a crash screen
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(child: SelectableText('Failed to initialize: $e')),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Check if user is logged in via Hive
    final isLoggedIn = UserStorageService.isLoggedIn();

    return MaterialApp(
      title: 'Decograph Interiors Dashboard',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: isLoggedIn ? '/dashboard' : '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/work': (context) =>
            const DashboardScreen(initialSelectedMenu: 'Work'),
        '/clientele': (context) =>
            const DashboardScreen(initialSelectedMenu: 'Clientele'),
        '/enquiries': (context) =>
            const DashboardScreen(initialSelectedMenu: 'Enquiries'),
        '/categories': (context) =>
            const DashboardScreen(initialSelectedMenu: 'Categories'),
        '/terms': (context) => const TermsScreen(),
      },
    );
  }
}
