import 'dart:ui';
import 'package:flutter/material.dart';

import '../../collector/screens/collector_main_nav_screen.dart';
import '../../../core/services/collector_auth_service.dart';
import '../../../core/services/collector_storage_service.dart';
import 'welcome_screen.dart';

class CollectorLoginScreen extends StatefulWidget {
  const CollectorLoginScreen({super.key});

  @override
  State<CollectorLoginScreen> createState() =>
      _CollectorLoginScreenState();
}

class _CollectorLoginScreenState extends State<CollectorLoginScreen> {
  static const Color primaryGreen = Color(0xff0B6B2D);

  final TextEditingController phoneController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  bool rememberMe = true;
  bool obscurePassword = true;
  bool isLoading = false;

  // =========================================================
  // LOGIN
  // =========================================================

  Future<void> _handleLogin() async {
    final phone = phoneController.text.trim();
    final password = passwordController.text.trim();

    if (phone.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter phone number and password',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final result =
          await CollectorAuthService.loginWithPassword(
        phoneNumber: phone,
        password: password,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        final token = result['token']?.toString();
        final collectorData = result['collector'];

        if (token == null ||
            token.isEmpty ||
            collectorData == null) {
          setState(() {
            isLoading = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Invalid login response from server.',
              ),
              backgroundColor: Colors.red,
            ),
          );

          return;
        }

        final collector =
            Map<String, dynamic>.from(collectorData);

        await CollectorStorageService.saveSession(
          token: token,
          collector: collector,
        );

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const CollectorMainNavScreen(),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message']?.toString() ??
                  'Collector login failed.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to login. Please try again.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // =========================================================
  // BACK TO WELCOME
  // =========================================================

  void _goBackToWelcome() {
    if (isLoading) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const WelcomeScreen(),
      ),
      (route) => false,
    );
  }

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // ===================================================
          // BACKGROUND
          // ===================================================

          SizedBox(
            height: size.height,
            width: size.width,
            child: Image.asset(
              'assets/images/login.png',
              fit: BoxFit.cover,
            ),
          ),

          // ===================================================
          // DARK OVERLAY
          // ===================================================

          Container(
            color: Colors.black.withOpacity(0.35),
          ),

          // ===================================================
          // CONTENT
          // ===================================================

          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    // =================================================
                    // TOP BAR
                    // =================================================

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        // BACK BUTTON
                        InkWell(
                          borderRadius:
                              BorderRadius.circular(50),
                          onTap: _goBackToWelcome,
                          child: Container(
                            padding:
                                const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: Colors.white
                                  .withOpacity(0.20),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white
                                    .withOpacity(0.25),
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new,
                              color: Colors.white,
                              size: 19,
                            ),
                          ),
                        ),

                        // LANGUAGE
                        Container(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white
                                .withOpacity(0.15),
                            borderRadius:
                                BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white
                                  .withOpacity(0.20),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize:
                                MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.language,
                                color: Colors.white,
                                size: 17,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'English',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight:
                                      FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // =================================================
                    // WELCOME
                    // =================================================

                    const SizedBox(height: 45),

                    const Text(
                      'Welcome Back!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Login to continue to your account',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),

                    // =================================================
                    // COLLECTOR LABEL
                    // =================================================

                    const SizedBox(height: 25),

                    Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white
                            .withOpacity(0.15),
                        borderRadius:
                            BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white
                              .withOpacity(0.25),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize:
                            MainAxisSize.min,
                        children: [
                          Icon(
                            Icons
                                .local_shipping_outlined,
                            color: Colors.white,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Collector Portal',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight:
                                  FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // =================================================
                    // LOGIN CARD
                    // =================================================

                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(26),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(
                          sigmaX: 18,
                          sigmaY: 18,
                        ),
                        child: Container(
                          padding:
                              const EdgeInsets.fromLTRB(
                            24,
                            22,
                            24,
                            22,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white
                                .withOpacity(0.84),
                            borderRadius:
                                BorderRadius.circular(26),
                            border: Border.all(
                              color: Colors.white
                                  .withOpacity(0.60),
                            ),
                          ),
                          child: Column(
                            children: [
                              // =====================================
                              // PHONE
                              // =====================================

                              TextFormField(
                                controller:
                                    phoneController,
                                keyboardType:
                                    TextInputType.phone,
                                textInputAction:
                                    TextInputAction.next,
                                decoration:
                                    InputDecoration(
                                  filled: true,
                                  fillColor:
                                      Colors.white,
                                  hintText:
                                      'Phone Number',
                                  hintStyle:
                                      const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 14,
                                  ),
                                  prefixIcon:
                                      const Icon(
                                    Icons
                                        .person_outline,
                                    color:
                                        Colors.black54,
                                  ),
                                  suffixIcon:
                                      const Icon(
                                    Icons.call,
                                    color:
                                        Colors.black54,
                                  ),
                                  border:
                                      OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius
                                            .circular(
                                      15,
                                    ),
                                    borderSide:
                                        BorderSide.none,
                                  ),
                                  enabledBorder:
                                      OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius
                                            .circular(
                                      15,
                                    ),
                                    borderSide:
                                        BorderSide.none,
                                  ),
                                  focusedBorder:
                                      OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius
                                            .circular(
                                      15,
                                    ),
                                    borderSide:
                                        const BorderSide(
                                      color:
                                          primaryGreen,
                                      width: 1.2,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 18),

                              // =====================================
                              // PASSWORD
                              // =====================================

                              TextFormField(
                                controller:
                                    passwordController,
                                obscureText:
                                    obscurePassword,
                                textInputAction:
                                    TextInputAction.done,
                                onFieldSubmitted: (_) {
                                  if (!isLoading) {
                                    _handleLogin();
                                  }
                                },
                                decoration:
                                    InputDecoration(
                                  filled: true,
                                  fillColor:
                                      Colors.white,
                                  hintText:
                                      'Password',
                                  hintStyle:
                                      const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 14,
                                  ),
                                  prefixIcon:
                                      const Icon(
                                    Icons.lock_outline,
                                    color:
                                        Colors.black54,
                                  ),
                                  suffixIcon:
                                      IconButton(
                                    icon: Icon(
                                      obscurePassword
                                          ? Icons
                                              .visibility_off_outlined
                                          : Icons
                                              .visibility_outlined,
                                      color:
                                          Colors.black54,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        obscurePassword =
                                            !obscurePassword;
                                      });
                                    },
                                  ),
                                  border:
                                      OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius
                                            .circular(
                                      15,
                                    ),
                                    borderSide:
                                        BorderSide.none,
                                  ),
                                  enabledBorder:
                                      OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius
                                            .circular(
                                      15,
                                    ),
                                    borderSide:
                                        BorderSide.none,
                                  ),
                                  focusedBorder:
                                      OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius
                                            .circular(
                                      15,
                                    ),
                                    borderSide:
                                        const BorderSide(
                                      color:
                                          primaryGreen,
                                      width: 1.2,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              // =====================================
                              // REMEMBER / FORGOT
                              // =====================================

                              Row(
                                children: [
                                  Transform.scale(
                                    scale: 0.9,
                                    child: Checkbox(
                                      value:
                                          rememberMe,
                                      activeColor:
                                          primaryGreen,
                                      onChanged:
                                          (value) {
                                        setState(() {
                                          rememberMe =
                                              value ??
                                                  false;
                                        });
                                      },
                                    ),
                                  ),

                                  const Text(
                                    'Remember Me',
                                    style:
                                        TextStyle(
                                      fontSize: 13,
                                      fontWeight:
                                          FontWeight
                                              .w500,
                                    ),
                                  ),

                                  const Spacer(),

                                  TextButton(
                                    onPressed: () {
                                      ScaffoldMessenger
                                              .of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Please contact the administrator to reset your password.',
                                          ),
                                        ),
                                      );
                                    },
                                    child:
                                        const Text(
                                      'Forgot Password?',
                                      style:
                                          TextStyle(
                                        color:
                                            primaryGreen,
                                        fontSize: 13,
                                        fontWeight:
                                            FontWeight
                                                .bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              // =====================================
                              // LOGIN BUTTON
                              // =====================================

                              SizedBox(
                                width:
                                    double.infinity,
                                height: 55,
                                child:
                                    ElevatedButton(
                                  onPressed:
                                      isLoading
                                          ? null
                                          : _handleLogin,
                                  style:
                                      ElevatedButton
                                          .styleFrom(
                                    backgroundColor:
                                        primaryGreen,
                                    disabledBackgroundColor:
                                        primaryGreen
                                            .withOpacity(
                                      0.60,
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
                                          'Login',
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
                            ],
                          ),
                        ),
                      ),
                    ),

                    // =================================================
                    // ADMIN MESSAGE
                    // =================================================

                    const SizedBox(height: 20),

                    Center(
                      child: Text(
                        'Collector accounts are managed by the administrator.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white
                              .withOpacity(0.80),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),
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