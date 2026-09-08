import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/services/language_service.dart';
import 'features/auth/screens/welcome_screen.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final LanguageService languageService = LanguageService.instance;

  @override
  void initState() {
    super.initState();

    languageService.addListener(_onLanguageChanged);
  }

  void _onLanguageChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    languageService.removeListener(_onLanguageChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // ==========================================================
      // LOCALIZATION
      // ==========================================================

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      supportedLocales: const [
        Locale('en'),
        Locale('si'),
      ],

      // ==========================================================
      // DYNAMIC APP LANGUAGE
      // ==========================================================

      locale: Locale(languageService.language),

      // ==========================================================
      // APP
      // ==========================================================

      home: const WelcomeScreen(),
    );
  }
}