import 'dart:ui';
import 'package:flutter/material.dart';

class OtpLoginScreen extends StatefulWidget {
  const OtpLoginScreen({super.key});

  @override
  State<OtpLoginScreen> createState() => _OtpLoginScreenState();
}

class _OtpLoginScreenState extends State<OtpLoginScreen> {
  final TextEditingController phoneController = TextEditingController();

  // Added: Tracks which login method is currently selected
  bool isOtpLogin = true;

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          SizedBox(
            width: size.width,
            height: size.height,
            child: Image.asset(
              "assets/images/login.png",
              fit: BoxFit.cover,
            ),
          ),
          Container(
            color: Colors.black.withOpacity(.35),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 18,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: const BoxDecoration(
                              color: Colors.white24,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const Row(
                          children: [
                            Icon(
                              Icons.language,
                              color: Colors.white,
                            ),
                            SizedBox(width: 5),
                            Text(
                              "සිංහල",
                              style: TextStyle(
                                color: Colors.white,
                              ),
                            )
                          ],
                        )
                      ],
                    ),
                    const SizedBox(height: 45),
                    const Text(
                      "නැවත සාදරයෙන් පිළිගනිමු!",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "ඔබගේ ගිණුමට පිවිසීමට ඉදිරියට යන්න",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Dynamic Toggle Bar
                    Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          // Password Login Tab
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  isOtpLogin = false;
                                });
                              },
                              child: Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: !isOtpLogin
                                      ? const Color(0xff0B6B2D)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  "මුරපදයෙන් පිවිසීම",
                                  style: TextStyle(
                                    color: !isOtpLogin
                                        ? Colors.white
                                        : Colors.black,
                                    fontWeight: !isOtpLogin
                                        ? FontWeight.bold
                                        : FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // OTP Login Tab
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  isOtpLogin = true;
                                });
                              },
                              child: Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isOtpLogin
                                      ? const Color(0xff0B6B2D)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  "OTP මගින් පිවිසීම",
                                  style: TextStyle(
                                    color: isOtpLogin
                                        ? Colors.white
                                        : Colors.black,
                                    fontWeight: isOtpLogin
                                        ? FontWeight.bold
                                        : FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(
                          sigmaX: 18,
                          sigmaY: 18,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.82),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Column(
                            children: [
                              // Dynamically changes input hint based on selection
                              TextField(
                                controller: phoneController,
                                keyboardType: isOtpLogin
                                    ? TextInputType.phone
                                    : TextInputType.text,
                                decoration: InputDecoration(
                                  hintText: isOtpLogin
                                      ? "දුරකථන අංකය"
                                      : "මුරපදය",
                                  prefixIcon: Icon(
                                    isOtpLogin
                                        ? Icons.phone_android
                                        : Icons.lock_outline,
                                    color: const Color(0xff0B6B2D),
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 25),
                              SizedBox(
                                width: double.infinity,
                                height: 55,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        const Color(0xff0B6B2D),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: () {
                                    if (isOtpLogin) {
                                      // TODO : Navigate OTP Verification Screen
                                    } else {
                                      // TODO: Standard Password Login Logic
                                    }
                                  },
                                  // Dynamic Button Text
                                  child: Text(
                                    isOtpLogin
                                        ? "OTP යවන්න"
                                        : "පිවිසෙන්න",
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),

                              // Dynamic Hint Text
                              Text(
                                isOtpLogin
                                    ? "ඔබගේ ලියාපදිංචි දුරකථන අංකයට එක් වරක් පමණක් භාවිත කළ හැකි මුරපදයක් (OTP) යවනු ලැබේ."
                                    : "ඔබගේ ගිණුමට පිවිසීමට සාමාන්‍ය මුරපදය ඇතුළත් කරන්න.",
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    Center(
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 15,
                          ),
                          children: [
                            const TextSpan(
                              text: "ගිණුමක් නැද්ද? ",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: InkWell(
                                onTap: () {
                                  // TODO: Navigate to Register Screen
                                },
                                child: const Text(
                                  "මෙහි ලියාපදිංචි වන්න",
                                  style: TextStyle(
                                    color: Color(0xFF4CAF50),
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    const Center(
                      child: Text(
                        "උදව් අවශ්‍යද?\nතේ එකතු කිරීමේ සහාය අමතන්න",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}