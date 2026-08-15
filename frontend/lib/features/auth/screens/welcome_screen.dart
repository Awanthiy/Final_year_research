import 'package:flutter/material.dart';
import '../../../core/widgets/custom_button.dart';
import 'farmer_login_screen.dart';
import 'collector_login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/welcome.png',
              fit: BoxFit.cover,
            ),
          ),

          // Dark Overlay
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.45),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Spacer(),

                  // Title
                  const Text(
                    "Tea Collection",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      height: 1,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Subtitle
                  const Text(
                    "Management Platform",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xff73D13D),
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Divider with Icon
                  const Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: Color(0xff73D13D),
                          thickness: 1.2,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Icon(
                          Icons.eco,
                          color: Color(0xff73D13D),
                          size: 24,
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: Color(0xff73D13D),
                          thickness: 1.2,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // Description
                  const Text(
                    "Efficient tea collection system for\n"
                    "farmers and tea collectors.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 55),

                  // Farmer Login Button
                  SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      title: "Farmer Login",
                      color: const Color(0xff218B2A),
                      icon: const Icon(
                        Icons.agriculture,
                        color: Colors.white,
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const FarmerLoginScreen(),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Collector Login Button
                  SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      title: "Collector Login",
                      color: const Color(0xff218B2A),
                      icon: const Icon(
                        Icons.groups,
                        color: Colors.white,
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CollectorLoginScreen(),
                          ),
                        );
                      },
                    ),
                  ),

                  const Spacer(),

                  // Version
                  const Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: Color(0xff73D13D),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          "Version 1.0",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: Color(0xff73D13D),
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