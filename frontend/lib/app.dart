import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/services/language_service.dart';
import 'features/auth/screens/welcome_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LanguageService.instance,
      builder: (context, child) {
        final bool isSinhala = LanguageService.instance.isSinhala;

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

          // This makes Flutter's built-in widgets follow the
          // selected language as well.
          locale: Locale(
            isSinhala ? 'si' : 'en',
          ),

          // ==========================================================
          // APP
          // ==========================================================

          home: const WelcomeScreen(),
        );
      },
    );
  }
}