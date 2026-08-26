import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/services/auth_service.dart';
import 'farmer_login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() =>
      _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final fullNameController =
      TextEditingController();

  final nicController =
      TextEditingController();

  final phoneController =
      TextEditingController();

  final passwordController =
      TextEditingController();

  final confirmPasswordController =
      TextEditingController();

  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool isLoading = false;
  bool agreedToTerms = true;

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
        const SnackBar(
          content: Text(
            'Please agree to the Terms & Conditions',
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
        fullName:
            fullNameController.text.trim(),
        nicNumber:
            nicController.text.trim(),
        phoneNumber:
            phoneController.text.trim(),
        password:
            passwordController.text.trim(),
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

        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              result['message'] ??
                  'Registration submitted successfully. Please wait for administrator approval.',
            ),
            backgroundColor:
                const Color(0xff0B6B2D),
            duration:
                const Duration(seconds: 3),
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
            builder: (context) =>
                const FarmerLoginScreen(),
          ),
        );
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              result['message'] ??
                  'Registration failed',
            ),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Something went wrong. Please try again.',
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
    String fieldName,
  ) {
    if (value == null ||
        value.trim().isEmpty) {
      return '$fieldName is required';
    }

    return null;
  }

  // =========================================================
  // PHONE VALIDATION
  // =========================================================

  String? _validatePhone(String? value) {
    final requiredCheck =
        _validateRequired(
      value,
      'Phone Number',
    );

    if (requiredCheck != null) {
      return requiredCheck;
    }

    final cleanPhone =
        value!.replaceAll(
      RegExp(r'\s+'),
      '',
    );

    if (!RegExp(
      r'^(?:\+94|94|0)?7[0-9]{8}$',
    ).hasMatch(cleanPhone)) {
      return 'Enter a valid Sri Lankan phone number';
    }

    return null;
  }

  // =========================================================
  // NIC VALIDATION
  // =========================================================

  String? _validateNic(String? value) {
    final requiredCheck =
        _validateRequired(
      value,
      'NIC Number',
    );

    if (requiredCheck != null) {
      return requiredCheck;
    }

    final cleanNic =
        value!.trim().toUpperCase();

    final oldNic = RegExp(
      r'^[0-9]{9}[VX]$',
    ).hasMatch(cleanNic);

    final newNic = RegExp(
      r'^[0-9]{12}$',
    ).hasMatch(cleanNic);

    if (!oldNic && !newNic) {
      return 'Enter a valid Sri Lankan NIC '
          '(e.g., 199012345678 or 901234567V)';
    }

    return null;
  }

  // =========================================================
  // PASSWORD VALIDATION
  // =========================================================

  String? _validatePassword(
    String? value,
  ) {
    final requiredCheck =
        _validateRequired(
      value,
      'Password',
    );

    if (requiredCheck != null) {
      return requiredCheck;
    }

    if (value!.length < 6) {
      return 'Minimum 6 characters required';
    }

    return null;
  }

  // =========================================================
  // CONFIRM PASSWORD VALIDATION
  // =========================================================

  String? _validateConfirmPassword(
    String? value,
  ) {
    final requiredCheck =
        _validateRequired(
      value,
      'Confirm Password',
    );

    if (requiredCheck != null) {
      return requiredCheck;
    }

    if (value !=
        passwordController.text) {
      return 'Passwords do not match';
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
        borderRadius:
            BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    final size =
        MediaQuery.of(context).size;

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
            color:
                Colors.black.withOpacity(.35),
          ),

          SafeArea(
            child: SingleChildScrollView(
              physics:
                  const BouncingScrollPhysics(),

              child: Padding(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),

                child: Form(
                  key: _formKey,

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      // =====================================
                      // TOP BAR
                      // =====================================

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .spaceBetween,

                        children: [
                          InkWell(
                            borderRadius:
                                BorderRadius
                                    .circular(50),

                            onTap: () {
                              Navigator.pop(
                                context,
                              );
                            },

                            child: Container(
                              padding:
                                  const EdgeInsets
                                      .all(8),

                              decoration:
                                  const BoxDecoration(
                                color:
                                    Colors.white24,
                                shape:
                                    BoxShape.circle,
                              ),

                              child: const Icon(
                                Icons
                                    .arrow_back_ios_new,
                                color:
                                    Colors.white,
                                size: 20,
                              ),
                            ),
                          ),

                          const Row(
                            children: [
                              Icon(
                                Icons.language,
                                color:
                                    Colors.white,
                                size: 18,
                              ),

                              SizedBox(width: 6),

                              Text(
                                'English',
                                style: TextStyle(
                                  color:
                                      Colors.white,
                                  fontSize: 15,
                                  fontWeight:
                                      FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 45),

                      // =====================================
                      // TITLE
                      // =====================================

                      const Text(
                        'Create Account',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Start your premium financial journey',
                        style: TextStyle(
                          color:
                              Colors.white70,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 30),

                      // =====================================
                      // REGISTER CARD
                      // =====================================

                      ClipRRect(
                        borderRadius:
                            BorderRadius
                                .circular(26),

                        child: BackdropFilter(
                          filter:
                              ImageFilter.blur(
                            sigmaX: 18,
                            sigmaY: 18,
                          ),

                          child: Container(
                            padding:
                                const EdgeInsets
                                    .all(24),

                            decoration:
                                BoxDecoration(
                              color:
                                  Colors.white
                                      .withOpacity(
                                .82,
                              ),

                              borderRadius:
                                  BorderRadius
                                      .circular(26),

                              border:
                                  Border.all(
                                color:
                                    Colors.white54,
                              ),
                            ),

                            child: Column(
                              children: [
                                // ===========================
                                // FULL NAME
                                // ===========================

                                TextFormField(
                                  controller:
                                      fullNameController,

                                  textInputAction:
                                      TextInputAction
                                          .next,

                                  decoration:
                                      _fieldDecoration(
                                    hint:
                                        'Full Name',
                                    icon: Icons
                                        .person_outline,
                                  ),

                                  validator:
                                      (value) =>
                                          _validateRequired(
                                    value,
                                    'Full Name',
                                  ),
                                ),

                                const SizedBox(
                                  height: 18,
                                ),

                                // ===========================
                                // NIC
                                // ===========================

                                TextFormField(
                                  controller:
                                      nicController,

                                  textInputAction:
                                      TextInputAction
                                          .next,

                                  textCapitalization:
                                      TextCapitalization
                                          .characters,

                                  decoration:
                                      _fieldDecoration(
                                    hint:
                                        'NIC Number',
                                    icon: Icons
                                        .badge_outlined,
                                  ),

                                  validator:
                                      _validateNic,
                                ),

                                const SizedBox(
                                  height: 18,
                                ),

                                // ===========================
                                // PHONE
                                // ===========================

                                TextFormField(
                                  controller:
                                      phoneController,

                                  keyboardType:
                                      TextInputType
                                          .phone,

                                  textInputAction:
                                      TextInputAction
                                          .next,

                                  decoration:
                                      _fieldDecoration(
                                    hint:
                                        'Phone Number',
                                    icon: Icons
                                        .person_outline,
                                    suffix:
                                        const Icon(
                                      Icons.call,
                                      color: Colors
                                          .black54,
                                    ),
                                  ),

                                  validator:
                                      _validatePhone,
                                ),

                                const SizedBox(
                                  height: 18,
                                ),

                                // ===========================
                                // PASSWORD
                                // ===========================

                                TextFormField(
                                  controller:
                                      passwordController,

                                  obscureText:
                                      hidePassword,

                                  textInputAction:
                                      TextInputAction
                                          .next,

                                  decoration:
                                      _fieldDecoration(
                                    hint:
                                        'Password',

                                    icon: Icons
                                        .lock_outline,

                                    suffix:
                                        IconButton(
                                      icon: Icon(
                                        hidePassword
                                            ? Icons
                                                .visibility_off_outlined
                                            : Icons
                                                .visibility_outlined,

                                        color: Colors
                                            .black54,
                                      ),

                                      onPressed: () {
                                        setState(
                                          () {
                                            hidePassword =
                                                !hidePassword;
                                          },
                                        );
                                      },
                                    ),
                                  ),

                                  validator:
                                      _validatePassword,
                                ),

                                const SizedBox(
                                  height: 18,
                                ),

                                // ===========================
                                // CONFIRM PASSWORD
                                // ===========================

                                TextFormField(
                                  controller:
                                      confirmPasswordController,

                                  obscureText:
                                      hideConfirmPassword,

                                  textInputAction:
                                      TextInputAction
                                          .done,

                                  decoration:
                                      _fieldDecoration(
                                    hint:
                                        'Confirm Password',

                                    icon: Icons
                                        .lock_outline,

                                    suffix:
                                        IconButton(
                                      icon: Icon(
                                        hideConfirmPassword
                                            ? Icons
                                                .visibility_off_outlined
                                            : Icons
                                                .visibility_outlined,

                                        color: Colors
                                            .black54,
                                      ),

                                      onPressed: () {
                                        setState(
                                          () {
                                            hideConfirmPassword =
                                                !hideConfirmPassword;
                                          },
                                        );
                                      },
                                    ),
                                  ),

                                  validator:
                                      _validateConfirmPassword,
                                ),

                                const SizedBox(
                                  height: 14,
                                ),

                                // ===========================
                                // TERMS
                                // ===========================

                                Row(
                                  children: [
                                    Checkbox(
                                      value:
                                          agreedToTerms,

                                      activeColor:
                                          const Color(
                                        0xff0B6B2D,
                                      ),

                                      onChanged:
                                          (value) {
                                        setState(
                                          () {
                                            agreedToTerms =
                                                value ??
                                                    false;
                                          },
                                        );
                                      },
                                    ),

                                    Expanded(
                                      child:
                                          RichText(
                                        text:
                                            const TextSpan(
                                          style:
                                              TextStyle(
                                            color: Colors
                                                .black87,
                                            fontSize:
                                                13.5,
                                          ),

                                          children: [
                                            TextSpan(
                                              text:
                                                  'I agree to the ',
                                            ),

                                            TextSpan(
                                              text:
                                                  'Terms & Conditions',

                                              style:
                                                  TextStyle(
                                                color:
                                                    Color(
                                                  0xff0B6B2D,
                                                ),

                                                fontWeight:
                                                    FontWeight
                                                        .bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(
                                  height: 10,
                                ),

                                // ===========================
                                // REGISTER BUTTON
                                // ===========================

                                SizedBox(
                                  width:
                                      double.infinity,
                                  height: 55,

                                  child:
                                      ElevatedButton(
                                    onPressed:
                                        isLoading
                                            ? null
                                            : () {
                                                if (_formKey
                                                    .currentState!
                                                    .validate()) {
                                                  _handleRegister();
                                                }
                                              },

                                    style:
                                        ElevatedButton
                                            .styleFrom(
                                      backgroundColor:
                                          const Color(
                                        0xff0B6B2D,
                                      ),

                                      elevation: 0,

                                      shape:
                                          RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius
                                                .circular(
                                          15,
                                        ),
                                      ),
                                    ),

                                    child: isLoading
                                        ? const SizedBox(
                                            height: 22,
                                            width: 22,

                                            child:
                                                CircularProgressIndicator(
                                              color: Colors
                                                  .white,
                                              strokeWidth:
                                                  2.5,
                                            ),
                                          )
                                        : const Text(
                                            'Register',

                                            style:
                                                TextStyle(
                                              fontSize:
                                                  18,

                                              fontWeight:
                                                  FontWeight
                                                      .bold,

                                              color: Colors
                                                  .white,
                                            ),
                                          ),
                                  ),
                                ),

                                const SizedBox(
                                  height: 4,
                                ),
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
                          textAlign:
                              TextAlign.center,

                          text: TextSpan(
                            style:
                                const TextStyle(
                              fontSize: 15,
                            ),

                            children: [
                              const TextSpan(
                                text:
                                    'Already have an account? ',

                                style:
                                    TextStyle(
                                  color:
                                      Colors.white,

                                  fontWeight:
                                      FontWeight
                                          .w500,
                                ),
                              ),

                              WidgetSpan(
                                alignment:
                                    PlaceholderAlignment
                                        .middle,

                                child:
                                    InkWell(
                                  onTap: () {
                                    Navigator
                                        .pushReplacement(
                                      context,

                                      MaterialPageRoute(
                                        builder:
                                            (context) =>
                                                const FarmerLoginScreen(),
                                      ),
                                    );
                                  },

                                  child:
                                      const Padding(
                                    padding:
                                        EdgeInsets
                                            .only(
                                      left: 2,
                                    ),

                                    child: Text(
                                      'Login',

                                      style:
                                          TextStyle(
                                        color:
                                            Color(
                                          0xFF4CAF50,
                                        ),

                                        fontSize:
                                            15,

                                        fontWeight:
                                            FontWeight
                                                .bold,

                                        decoration:
                                            TextDecoration
                                                .underline,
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