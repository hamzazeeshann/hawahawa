import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hawahawa/firebase_options.dart';
import 'package:hawahawa/constants/colors.dart';
import 'package:hawahawa/screens/splash_screen.dart';
import 'package:hawahawa/providers/settings_provider.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print('Firebase initialization skipped: $e');
  }

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const ProviderScope(child: HawaHawaApp()));
}

class HawaHawaApp extends ConsumerStatefulWidget {
  const HawaHawaApp({super.key});

  @override
  ConsumerState<HawaHawaApp> createState() => _HawaHawaAppState();
}

class _HawaHawaAppState extends ConsumerState<HawaHawaApp> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(settingsProvider.notifier).loadFromStorage();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hawa Hawa',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'BoldPixels',
        primaryColor: kDarkPrimary,
        scaffoldBackgroundColor: kDarkPrimary,
        appBarTheme: const AppBarTheme(
          backgroundColor: kDarkPrimary,
          elevation: 0,
          centerTitle: true,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(
            color: kDarkText,
            fontSize: 18.0,
            fontFamily: 'BoldPixels',
          ),
          bodyMedium: TextStyle(
            color: kDarkText,
            fontSize: 16.0,
            fontFamily: 'BoldPixels',
          ),
          headlineLarge: TextStyle(
            color: kDarkText,
            fontSize: 32.0,
            fontFamily: 'BoldPixels',
            fontWeight: FontWeight.bold,
          ),
          headlineMedium: TextStyle(
            color: kDarkText,
            fontSize: 24.0,
            fontFamily: 'BoldPixels',
          ),
          headlineSmall: TextStyle(
            color: kDarkText,
            fontSize: 20.0,
            fontFamily: 'BoldPixels',
          ),
        ),
        colorScheme: const ColorScheme.dark(
          primary: kDarkPrimary,
          secondary: kDarkAccent,
          surface: kDarkSecondary,
        ),
      ),
      navigatorKey: navigatorKey,
      home: const SplashScreen(reset: false),
    );
  }
}