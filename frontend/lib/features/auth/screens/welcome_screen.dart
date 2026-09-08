import 'package:flutter/material.dart';

import '../../../core/widgets/custom_button.dart';
import '../../../core/services/language_service.dart';
import 'farmer_login_screen.dart';
import 'collector_login_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  // ==========================================================
  // COLORS
  // ==========================================================

  static const Color primaryGreen = Color(0xff218B2A);
  static const Color lightGreen = Color(0xff73D13D);

  // ==========================================================
  // LANGUAGE SERVICE
  // ==========================================================

  LanguageService get languageService => LanguageService.instance;

  // ==========================================================
  // LANGUAGE LABEL
  // ==========================================================

  String get languageLabel {
    return languageService.isSinhala ? 'සිංහල' : 'English';
  }

  // ==========================================================
  // LANGUAGE SELECTION
  // ==========================================================

  void _selectLanguage(String language) {
    final bool wantsSinhala = language == 'si';

    if (wantsSinhala != languageService.isSinhala) {
      languageService.toggleLanguage();
    }

    if (mounted) {
      setState(() {});
    }
  }

  // ==========================================================
  // LANGUAGE DROPDOWN
  // ==========================================================

  Widget _buildLanguageSelector() {
    return PopupMenuButton<String>(
      onSelected: _selectLanguage,

      // Move popup slightly down
      offset: const Offset(0, 52),

      color: Colors.white,

      elevation: 8,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),

      itemBuilder: (context) => [
        // ======================================================
        // SINHALA
        // ======================================================

        PopupMenuItem<String>(
          value: 'si',
          child: Row(
            children: [
              const Text(
                '🇱🇰',
                style: TextStyle(
                  fontSize: 19,
                ),
              ),

              const SizedBox(width: 10),

              Text(
                'සිංහල',
                style: TextStyle(
                  color: languageService.isSinhala
                      ? primaryGreen
                      : Colors.black87,
                  fontSize: 15,
                  fontWeight: languageService.isSinhala
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),

              const Spacer(),

              if (languageService.isSinhala)
                const Icon(
                  Icons.check_circle,
                  color: primaryGreen,
                  size: 19,
                ),
            ],
          ),
        ),

        // ======================================================
        // ENGLISH
        // ======================================================

        PopupMenuItem<String>(
          value: 'en',
          child: Row(
            children: [
              const Text(
                '🇬🇧',
                style: TextStyle(
                  fontSize: 19,
                ),
              ),

              const SizedBox(width: 10),

              Text(
                'English',
                style: TextStyle(
                  color: !languageService.isSinhala
                      ? primaryGreen
                      : Colors.black87,
                  fontSize: 15,
                  fontWeight: !languageService.isSinhala
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),

              const Spacer(),

              if (!languageService.isSinhala)
                const Icon(
                  Icons.check_circle,
                  color: primaryGreen,
                  size: 19,
                ),
            ],
          ),
        ),
      ],

      // ========================================================
      // LANGUAGE BUTTON
      // ========================================================

      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.16),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: Colors.white.withOpacity(.28),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.language,
              color: Colors.white,
              size: 18,
            ),

            const SizedBox(width: 7),

            Text(
              languageLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(width: 3),

            const Icon(
              Icons.keyboard_arrow_down,
              color: Colors.white,
              size: 19,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final bool isSinhala = languageService.isSinhala;

    return Scaffold(
      body: Stack(
        children: [
          // ==========================================================
          // BACKGROUND IMAGE
          // ==========================================================

          Positioned.fill(
            child: Image.asset(
              'assets/images/welcome.png',
              fit: BoxFit.cover,
            ),
          ),

          // ==========================================================
          // DARK OVERLAY
          // ==========================================================

          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.45),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // ==========================================================
                  // TOP SPACING
                  // ==========================================================

                  const SizedBox(height: 18),

                  // ==========================================================
                  // LANGUAGE SELECTOR
                  // ==========================================================

                  Align(
                    alignment: Alignment.topRight,
                    child: _buildLanguageSelector(),
                  ),

                  const Spacer(),

                  // ==========================================================
                  // TITLE
                  // ==========================================================

                  Text(
                    isSinhala
                        ? 'තේ එකතු කිරීම'
                        : 'Tea Collection',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      height: 1,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ==========================================================
                  // SUBTITLE
                  // ==========================================================

                  Text(
                    isSinhala
                        ? 'කළමනාකරණ පද්ධතිය'
                        : 'Management Platform',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: lightGreen,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 22),

                  // ==========================================================
                  // DIVIDER WITH ICON
                  // ==========================================================

                  const Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: lightGreen,
                          thickness: 1.2,
                        ),
                      ),

                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                        child: Icon(
                          Icons.eco,
                          color: lightGreen,
                          size: 24,
                        ),
                      ),

                      Expanded(
                        child: Divider(
                          color: lightGreen,
                          thickness: 1.2,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // ==========================================================
                  // DESCRIPTION
                  // ==========================================================

                  Text(
                    isSinhala
                        ? 'ගොවීන් සහ තේ එකතු කරන්නන් සඳහා\n'
                            'කාර්යක්ෂම තේ එකතු කිරීමේ පද්ධතිය.'
                        : 'Efficient tea collection system for\n'
                            'farmers and tea collectors.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 55),

                  // ==========================================================
                  // FARMER LOGIN BUTTON
                  // ==========================================================

                  SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      title: isSinhala
                          ? 'ගොවි පිවිසුම'
                          : 'Farmer Login',
                      color: primaryGreen,
                      icon: const Icon(
                        Icons.agriculture,
                        color: Colors.white,
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const FarmerLoginScreen(),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 18),

                  // ==========================================================
                  // COLLECTOR LOGIN BUTTON
                  // ==========================================================

                  SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      title: isSinhala
                          ? 'එකතු කරන්නාගේ පිවිසුම'
                          : 'Collector Login',
                      color: primaryGreen,
                      icon: const Icon(
                        Icons.groups,
                        color: Colors.white,
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const CollectorLoginScreen(),
                          ),
                        );
                      },
                    ),
                  ),

                  const Spacer(),

                  // ==========================================================
                  // VERSION
                  // ==========================================================

                  const Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: lightGreen,
                        ),
                      ),

                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                        child: Text(
                          'Version 1.0',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ),

                      Expanded(
                        child: Divider(
                          color: lightGreen,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}