import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/services/language_service.dart';
import 'farmer_login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final fullNameController = TextEditingController();
  final nicController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool isLoading = false;
  bool agreedToTerms = true;

  // =========================================================
  // LANGUAGE SERVICE
  // =========================================================

  LanguageService get languageService => LanguageService.instance;

  bool get isSinhala => languageService.isSinhala;

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void dispose() {
    fullNameController.dispose();
    nicController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  // =========================================================
  // REGISTER
  // =========================================================

  Future<void> _handleRegister() async {
    if (!agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSinhala
                ? 'කරුණාකර නියමයන් සහ කොන්දේසි සඳහා එකඟ වන්න'
                : 'Please agree to the Terms and Conditions',
          ),
        ),
      );

      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final result = await AuthService.register(
        fullName: fullNameController.text.trim(),
        nicNumber: nicController.text.trim(),
        phoneNumber: phoneController.text.trim(),
        password: passwordController.text.trim(),
        district: null,
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      if (result['success'] == true) {
        /*
         * IMPORTANT:
         *
         * DO NOT SAVE TOKEN HERE.
         *
         * Newly registered farmer:
         *
         * status = pending
         *
         * Admin must approve the farmer before
         * the farmer can login.
         */

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message'] ??
                  (isSinhala
                      ? 'ලියාපදිංචිය සාර්ථකව ඉදිරිපත් කරන ලදී. පරිපාලක අනුමැතිය ලැබෙන තෙක් රැඳී සිටින්න.'
                      : 'Registration submitted successfully. Please wait for administrator approval before logging in.'),
            ),
            backgroundColor: const Color(0xff0B6B2D),
            duration: const Duration(seconds: 3),
          ),
        );

        /*
         * Small delay so user can see the
         * registration message before going
         * back to Login.
         */

        await Future.delayed(
          const Duration(milliseconds: 900),
        );

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const FarmerLoginScreen(),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message'] ??
                  (isSinhala
                      ? 'ලියාපදිංචිය අසාර්ථකයි'
                      : 'Registration failed'),
            ),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSinhala
                ? 'යම් දෝෂයක් සිදුවී ඇත. කරුණාකර නැවත උත්සාහ කරන්න.'
                : 'Something went wrong. Please try again.',
          ),
        ),
      );
    }
  }

  // =========================================================
  // REQUIRED VALIDATION
  // =========================================================

  String? _validateRequired(
    String? value,
    String sinhalaFieldName,
    String englishFieldName,
  ) {
    if (value == null || value.trim().isEmpty) {
      return isSinhala
          ? '$sinhalaFieldName අනිවාර්ය වේ'
          : '$englishFieldName is required';
    }

    return null;
  }

  // =========================================================
  // PHONE VALIDATION
  // =========================================================

  String? _validatePhone(String? value) {
    final requiredCheck = _validateRequired(
      value,
      'දුරකථන අංකය',
      'Phone number',
    );

    if (requiredCheck != null) {
      return requiredCheck;
    }

    final cleanPhone = value!.replaceAll(
      RegExp(r'\s+'),
      '',
    );

    if (!RegExp(
      r'^(?:\+94|94|0)?7[0-9]{8}$',
    ).hasMatch(cleanPhone)) {
      return isSinhala
          ? 'වලංගු ශ්‍රී ලංකා දුරකථන අංකයක් ඇතුළත් කරන්න'
          : 'Please enter a valid Sri Lankan phone number';
    }

    return null;
  }

  // =========================================================
  // NIC VALIDATION
  // =========================================================

  String? _validateNic(String? value) {
    final requiredCheck = _validateRequired(
      value,
      'ජාතික හැඳුනුම්පත් අංකය',
      'NIC number',
    );

    if (requiredCheck != null) {
      return requiredCheck;
    }

    final cleanNic = value!.trim().toUpperCase();

    final oldNic = RegExp(
      r'^[0-9]{9}[VX]$',
    ).hasMatch(cleanNic);

    final newNic = RegExp(
      r'^[0-9]{12}$',
    ).hasMatch(cleanNic);

    if (!oldNic && !newNic) {
      return isSinhala
          ? 'වලංගු ශ්‍රී ලංකා ජාතික හැඳුනුම්පත් අංකයක් ඇතුළත් කරන්න '
              '(උදා: 199012345678 හෝ 901234567V)'
          : 'Please enter a valid Sri Lankan NIC number '
              '(e.g. 199012345678 or 901234567V)';
    }

    return null;
  }

  // =========================================================
  // PASSWORD VALIDATION
  // =========================================================

  String? _validatePassword(
    String? value,
  ) {
    final requiredCheck = _validateRequired(
      value,
      'මුරපදය',
      'Password',
    );

    if (requiredCheck != null) {
      return requiredCheck;
    }

    if (value!.length < 6) {
      return isSinhala
          ? 'අවම වශයෙන් අක්ෂර 6ක් අවශ්‍ය වේ'
          : 'Password must be at least 6 characters';
    }

    return null;
  }

  // =========================================================
  // CONFIRM PASSWORD VALIDATION
  // =========================================================

  String? _validateConfirmPassword(
    String? value,
  ) {
    final requiredCheck = _validateRequired(
      value,
      'මුරපදය තහවුරු කරන්න',
      'Confirm password',
    );

    if (requiredCheck != null) {
      return requiredCheck;
    }

    if (value != passwordController.text) {
      return isSinhala
          ? 'මුරපද දෙක සමාන නොවේ'
          : 'Passwords do not match';
    }

    return null;
  }

  // =========================================================
  // FIELD DECORATION
  // =========================================================

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      hintText: hint,
      hintStyle: const TextStyle(
        color: Colors.grey,
        fontSize: 14,
      ),
      prefixIcon: Icon(
        icon,
        color: Colors.black54,
      ),
      suffixIcon: suffix,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final bool sinhala = isSinhala;

    return Scaffold(
      body: Stack(
        children: [
          // =================================================
          // BACKGROUND
          // =================================================

          SizedBox(
            height: size.height,
            width: size.width,
            child: Image.asset(
              'assets/images/login.png',
              fit: BoxFit.cover,
            ),
          ),

          // =================================================
          // OVERLAY
          // =================================================

          Container(
            color: Colors.black.withOpacity(.35),
          ),

          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // =====================================
                      // TOP BAR
                      // =====================================

                      Row(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(50),
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: Colors.white24,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_back_ios_new,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 45),

                      // =====================================
                      // TITLE
                      // =====================================

                      Text(
                        sinhala
                            ? 'ගිණුමක් සාදන්න'
                            : 'Create Account',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        sinhala
                            ? 'ඔබගේ වටිනා මූල්‍ය ගමන ආරම්භ කරන්න'
                            : 'Start your valuable financial journey',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 30),

                      // =====================================
                      // REGISTER CARD
                      // =====================================

                      ClipRRect(
                        borderRadius: BorderRadius.circular(26),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(
                            sigmaX: 18,
                            sigmaY: 18,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(.82),
                              borderRadius: BorderRadius.circular(26),
                              border: Border.all(
                                color: Colors.white54,
                              ),
                            ),
                            child: Column(
                              children: [
                                // ===========================
                                // FULL NAME
                                // ===========================

                                TextFormField(
                                  controller: fullNameController,
                                  textInputAction:
                                      TextInputAction.next,
                                  decoration: _fieldDecoration(
                                    hint: sinhala
                                        ? 'සම්පූර්ණ නම'
                                        : 'Full Name',
                                    icon: Icons.person_outline,
                                  ),
                                  validator: (value) =>
                                      _validateRequired(
                                    value,
                                    'සම්පූර්ණ නම',
                                    'Full name',
                                  ),
                                ),

                                const SizedBox(height: 18),

                                // ===========================
                                // NIC
                                // ===========================

                                TextFormField(
                                  controller: nicController,
                                  textInputAction:
                                      TextInputAction.next,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  decoration: _fieldDecoration(
                                    hint: sinhala
                                        ? 'ජාතික හැඳුනුම්පත් අංකය'
                                        : 'NIC Number',
                                    icon: Icons.badge_outlined,
                                  ),
                                  validator: _validateNic,
                                ),

                                const SizedBox(height: 18),

                                // ===========================
                                // PHONE
                                // ===========================

                                TextFormField(
                                  controller: phoneController,
                                  keyboardType:
                                      TextInputType.phone,
                                  textInputAction:
                                      TextInputAction.next,
                                  decoration: _fieldDecoration(
                                    hint: sinhala
                                        ? 'දුරකථන අංකය'
                                        : 'Phone Number',
                                    icon: Icons.person_outline,
                                    suffix: const Icon(
                                      Icons.call,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  validator: _validatePhone,
                                ),

                                const SizedBox(height: 18),

                                // ===========================
                                // PASSWORD
                                // ===========================

                                TextFormField(
                                  controller: passwordController,
                                  obscureText: hidePassword,
                                  textInputAction:
                                      TextInputAction.next,
                                  decoration: _fieldDecoration(
                                    hint: sinhala
                                        ? 'මුරපදය'
                                        : 'Password',
                                    icon: Icons.lock_outline,
                                    suffix: IconButton(
                                      icon: Icon(
                                        hidePassword
                                            ? Icons
                                                .visibility_off_outlined
                                            : Icons
                                                .visibility_outlined,
                                        color: Colors.black54,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          hidePassword =
                                              !hidePassword;
                                        });
                                      },
                                    ),
                                  ),
                                  validator: _validatePassword,
                                ),

                                const SizedBox(height: 18),

                                // ===========================
                                // CONFIRM PASSWORD
                                // ===========================

                                TextFormField(
                                  controller:
                                      confirmPasswordController,
                                  obscureText:
                                      hideConfirmPassword,
                                  textInputAction:
                                      TextInputAction.done,
                                  decoration: _fieldDecoration(
                                    hint: sinhala
                                        ? 'මුරපදය තහවුරු කරන්න'
                                        : 'Confirm Password',
                                    icon: Icons.lock_outline,
                                    suffix: IconButton(
                                      icon: Icon(
                                        hideConfirmPassword
                                            ? Icons
                                                .visibility_off_outlined
                                            : Icons
                                                .visibility_outlined,
                                        color: Colors.black54,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          hideConfirmPassword =
                                              !hideConfirmPassword;
                                        });
                                      },
                                    ),
                                  ),
                                  validator:
                                      _validateConfirmPassword,
                                ),

                                const SizedBox(height: 14),

                                // ===========================
                                // TERMS
                                // ===========================

                                Row(
                                  children: [
                                    Checkbox(
                                      value: agreedToTerms,
                                      activeColor:
                                          const Color(0xff0B6B2D),
                                      onChanged: (value) {
                                        setState(() {
                                          agreedToTerms =
                                              value ?? false;
                                        });
                                      },
                                    ),
                                    Expanded(
                                      child: RichText(
                                        text: TextSpan(
                                          style: const TextStyle(
                                            color: Colors.black87,
                                            fontSize: 13.5,
                                          ),
                                          children: [
                                            TextSpan(
                                              text: sinhala
                                                  ? 'මම '
                                                  : 'I agree to the ',
                                            ),
                                            TextSpan(
                                              text: sinhala
                                                  ? 'නියමයන් සහ කොන්දේසි'
                                                  : 'Terms and Conditions',
                                              style: const TextStyle(
                                                color:
                                                    Color(0xff0B6B2D),
                                                fontWeight:
                                                    FontWeight.bold,
                                              ),
                                            ),
                                            TextSpan(
                                              text: sinhala
                                                  ? ' සඳහා එකඟ වෙමි'
                                                  : '',
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 10),

                                // ===========================
                                // REGISTER BUTTON
                                // ===========================

                                SizedBox(
                                  width: double.infinity,
                                  height: 55,
                                  child: ElevatedButton(
                                    onPressed: isLoading
                                        ? null
                                        : () {
                                            if (_formKey
                                                .currentState!
                                                .validate()) {
                                              _handleRegister();
                                            }
                                          },
                                    style:
                                        ElevatedButton.styleFrom(
                                      backgroundColor:
                                          const Color(0xff0B6B2D),
                                      elevation: 0,
                                      shape:
                                          RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(15),
                                      ),
                                    ),
                                    child: isLoading
                                        ? const SizedBox(
                                            height: 22,
                                            width: 22,
                                            child:
                                                CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2.5,
                                            ),
                                          )
                                        : Text(
                                            sinhala
                                                ? 'ලියාපදිංචි වන්න'
                                                : 'Register',
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight:
                                                  FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                  ),
                                ),

                                const SizedBox(height: 4),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      // =====================================
                      // LOGIN LINK
                      // =====================================

                      Center(
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: const TextStyle(
                              fontSize: 15,
                            ),
                            children: [
                              TextSpan(
                                text: sinhala
                                    ? 'දැනටමත් ගිණුමක් තිබේද? '
                                    : 'Already have an account? ',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              WidgetSpan(
                                alignment:
                                    PlaceholderAlignment.middle,
                                child: InkWell(
                                  onTap: () {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const FarmerLoginScreen(),
                                      ),
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                      left: 2,
                                    ),
                                    child: Text(
                                      sinhala
                                          ? 'පිවිසෙන්න'
                                          : 'Login',
                                      style: const TextStyle(
                                        color: Color(0xFF4CAF50),
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        decoration:
                                            TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
