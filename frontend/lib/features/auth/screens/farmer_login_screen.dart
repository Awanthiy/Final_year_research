import 'dart:ui';
import 'package:flutter/material.dart';

import 'register_screen.dart';
import '../../../core/widgets/main_nav_screen.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/storage_service.dart';

class FarmerLoginScreen extends StatefulWidget {
  const FarmerLoginScreen({super.key});

  @override
  State<FarmerLoginScreen> createState() => _FarmerLoginScreenState();
}

class _FarmerLoginScreenState extends State<FarmerLoginScreen> {
  bool rememberMe = true;
  bool obscurePassword = true;
  bool isLoading = false;

  // true = Password Login
  // false = OTP Login
  bool isPasswordLogin = true;

  // OTP has been sent
  bool otpSent = false;

  final TextEditingController phoneController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  final TextEditingController otpController =
      TextEditingController();

  /* =========================================================
     PASSWORD LOGIN
  ========================================================= */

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
      final result = await AuthService.loginWithPassword(
        phoneNumber: phone,
        password: password,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        await StorageService.saveSession(
          token: result['token'],
          farmer: result['farmer'],
        );

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const MainNavScreen(),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message']?.toString() ??
                  'Login failed',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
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

  /* =========================================================
     SEND OTP

     BACKEND WILL BE CONNECTED AFTERWARDS
  ========================================================= */

  Future<void> _sendOtp() async {
    final phone = phoneController.text.trim();

    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter your phone number',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    /*
      BACKEND TODO

      Later replace this temporary section with:

      final result = await AuthService.sendLoginOtp(
        phoneNumber: phone,
      );

      if (result['success'] != true) {
        ...
      }
    */

    await Future.delayed(
      const Duration(milliseconds: 700),
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
      otpSent = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'OTP sent successfully',
        ),
        backgroundColor: Color(0xff0B6B2D),
      ),
    );
  }

  /* =========================================================
     VERIFY OTP

     BACKEND WILL BE CONNECTED AFTERWARDS
  ========================================================= */

  Future<void> _handleOtpLogin() async {
    final phone = phoneController.text.trim();
    final otp = otpController.text.trim();

    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter your phone number',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (otp.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter the OTP',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'OTP must be 6 digits',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    /*
      BACKEND TODO

      Later replace this temporary section with:

      final result = await AuthService.verifyLoginOtp(
        phoneNumber: phone,
        otp: otp,
      );

      if (result['success'] == true) {

        await StorageService.saveSession(
          token: result['token'],
          farmer: result['farmer'],
        );

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const MainNavScreen(),
          ),
        );
      }
    */

    await Future.delayed(
      const Duration(milliseconds: 700),
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'OTP verification will be connected to the backend.',
        ),
        backgroundColor: Color(0xff0B6B2D),
      ),
    );
  }

  /* =========================================================
     SWITCH PASSWORD / OTP
  ========================================================= */

  void _switchLoginType(bool passwordLogin) {
    setState(() {
      isPasswordLogin = passwordLogin;
      otpSent = false;
      otpController.clear();
    });
  }

  /* =========================================================
     DISPOSE
  ========================================================= */

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    otpController.dispose();
    super.dispose();
  }

  /* =========================================================
     BUILD
  ========================================================= */

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          /* ===================================================
             BACKGROUND
          =================================================== */

          SizedBox(
            height: size.height,
            width: size.width,
            child: Image.asset(
              'assets/images/login.png',
              fit: BoxFit.cover,
            ),
          ),

          /* ===================================================
             DARK OVERLAY
          =================================================== */

          Container(
            color: Colors.black.withOpacity(.35),
          ),

          /* ===================================================
             SAFE AREA
          =================================================== */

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
                    /* =========================================
                       TOP BAR
                    ========================================= */

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          borderRadius:
                              BorderRadius.circular(50),
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Container(
                            padding:
                                const EdgeInsets.all(8),
                            decoration:
                                const BoxDecoration(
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

                        const Row(
                          children: [
                            Icon(
                              Icons.language,
                              color: Colors.white,
                              size: 18,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'English',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight:
                                    FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    /* =========================================
                       WELCOME
                    ========================================= */

                    const SizedBox(height: 45),

                    const Text(
                      'Welcome Back!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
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

                    const SizedBox(height: 32),

                    /* =========================================
                       PASSWORD / OTP TOGGLE

                       IMPORTANT:
                       THIS IS OUTSIDE THE GLASS CARD
                    ========================================= */

                    Container(
                      height: 60,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          /* ===============================
                             PASSWORD
                          =============================== */

                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                _switchLoginType(true);
                              },
                              child: AnimatedContainer(
                                duration:
                                    const Duration(
                                  milliseconds: 180,
                                ),
                                decoration: BoxDecoration(
                                  color: isPasswordLogin
                                      ? const Color(
                                          0xff0B6B2D,
                                        )
                                      : Colors.transparent,
                                  borderRadius:
                                      BorderRadius.circular(
                                    16,
                                  ),
                                ),
                                alignment:
                                    Alignment.center,
                                child: Text(
                                  'Password',
                                  style: TextStyle(
                                    color: isPasswordLogin
                                        ? Colors.white
                                        : Colors.black87,
                                    fontSize: 15,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          /* ===============================
                             OTP LOGIN
                          =============================== */

                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                _switchLoginType(false);
                              },
                              child: AnimatedContainer(
                                duration:
                                    const Duration(
                                  milliseconds: 180,
                                ),
                                decoration: BoxDecoration(
                                  color: !isPasswordLogin
                                      ? const Color(
                                          0xff0B6B2D,
                                        )
                                      : Colors.transparent,
                                  borderRadius:
                                      BorderRadius.circular(
                                    16,
                                  ),
                                ),
                                alignment:
                                    Alignment.center,
                                child: Text(
                                  'OTP Login',
                                  style: TextStyle(
                                    color: !isPasswordLogin
                                        ? Colors.white
                                        : Colors.black87,
                                    fontSize: 15,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    /* =========================================
                       LOGIN CARD
                    ========================================= */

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
                                .withOpacity(.82),
                            borderRadius:
                                BorderRadius.circular(26),
                            border: Border.all(
                              color: Colors.white54,
                            ),
                          ),
                          child: Column(
                            children: [
                              /* =================================
                                 PHONE
                              ================================= */

                              TextFormField(
                                controller:
                                    phoneController,
                                keyboardType:
                                    TextInputType.phone,
                                decoration:
                                    InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white,
                                  hintText:
                                      'Phone Number',
                                  hintStyle:
                                      const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 14,
                                  ),
                                  prefixIcon:
                                      const Icon(
                                    Icons.person_outline,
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
                                ),
                              ),

                              const SizedBox(height: 18),

                              /* =================================
                                 PASSWORD LOGIN
                              ================================= */

                              if (isPasswordLogin) ...[
                                TextFormField(
                                  controller:
                                      passwordController,
                                  obscureText:
                                      obscurePassword,
                                  decoration:
                                      InputDecoration(
                                    filled: true,
                                    fillColor:
                                        Colors.white,
                                    hintText: 'Password',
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
                                  ),
                                ),

                                const SizedBox(height: 14),

                                /* =========================
                                   REMEMBER / FORGOT
                                ========================= */

                                Row(
                                  children: [
                                    Transform.scale(
                                      scale: .9,
                                      child: Checkbox(
                                        value:
                                            rememberMe,
                                        activeColor:
                                            const Color(
                                          0xff0B6B2D,
                                        ),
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
                                        // TODO:
                                        // Forgot Password
                                      },
                                      child:
                                          const Text(
                                        'Forgot Password?',
                                        style:
                                            TextStyle(
                                          color:
                                              Color(
                                            0xff0B6B2D,
                                          ),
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

                                /* =========================
                                   LOGIN BUTTON
                                ========================= */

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
                                          const Color(
                                        0xff0B6B2D,
                                      ),
                                      disabledBackgroundColor:
                                          const Color(
                                        0xff0B6B2D,
                                      ).withOpacity(.6),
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
                              ]

                              /* =================================
                                 OTP LOGIN
                              ================================= */

                              else ...[
                                /* ===============================
                                   OTP NOT SENT
                                =============================== */

                                if (!otpSent) ...[
                                  const SizedBox(height: 2),

                                  const Align(
                                    alignment:
                                        Alignment
                                            .centerLeft,
                                    child: Text(
                                      'We will send a 6-digit OTP to your phone number.',
                                      style: TextStyle(
                                        color:
                                            Colors.black54,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(
                                      height: 18),

                                  SizedBox(
                                    width:
                                        double.infinity,
                                    height: 55,
                                    child:
                                        ElevatedButton(
                                      onPressed:
                                          isLoading
                                              ? null
                                              : _sendOtp,
                                      style:
                                          ElevatedButton
                                              .styleFrom(
                                        backgroundColor:
                                            const Color(
                                          0xff0B6B2D,
                                        ),
                                        disabledBackgroundColor:
                                            const Color(
                                          0xff0B6B2D,
                                        ).withOpacity(.6),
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
                                              'Send OTP',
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
                                ]

                                /* ===============================
                                   OTP SENT
                                =============================== */

                                else ...[
                                  TextFormField(
                                    controller:
                                        otpController,
                                    keyboardType:
                                        TextInputType
                                            .number,
                                    maxLength: 6,
                                    textAlign:
                                        TextAlign.center,
                                    style:
                                        const TextStyle(
                                      fontSize: 20,
                                      fontWeight:
                                          FontWeight.bold,
                                      letterSpacing: 7,
                                    ),
                                    decoration:
                                        InputDecoration(
                                      counterText: '',
                                      filled: true,
                                      fillColor:
                                          Colors.white,
                                      hintText:
                                          'Enter OTP',
                                      hintStyle:
                                          const TextStyle(
                                        color:
                                            Colors.grey,
                                        fontSize: 14,
                                        letterSpacing:
                                            0,
                                      ),
                                      prefixIcon:
                                          const Icon(
                                        Icons
                                            .lock_outline,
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
                                    ),
                                  ),

                                  const SizedBox(
                                      height: 8),

                                  /* =========================
                                     RESEND OTP
                                  ========================= */

                                  Align(
                                    alignment:
                                        Alignment
                                            .centerRight,
                                    child: TextButton(
                                      onPressed:
                                          isLoading
                                              ? null
                                              : _sendOtp,
                                      style:
                                          TextButton
                                              .styleFrom(
                                        padding:
                                            EdgeInsets
                                                .zero,
                                      ),
                                      child:
                                          const Text(
                                        'Resend OTP',
                                        style:
                                            TextStyle(
                                          color:
                                              Color(
                                            0xff0B6B2D,
                                          ),
                                          fontSize: 13,
                                          fontWeight:
                                              FontWeight
                                                  .bold,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(
                                      height: 8),

                                  /* =========================
                                     VERIFY & LOGIN
                                  ========================= */

                                  SizedBox(
                                    width:
                                        double.infinity,
                                    height: 55,
                                    child:
                                        ElevatedButton(
                                      onPressed:
                                          isLoading
                                              ? null
                                              : _handleOtpLogin,
                                      style:
                                          ElevatedButton
                                              .styleFrom(
                                        backgroundColor:
                                            const Color(
                                          0xff0B6B2D,
                                        ),
                                        disabledBackgroundColor:
                                            const Color(
                                          0xff0B6B2D,
                                        ).withOpacity(.6),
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
                                              'Verify & Login',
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
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),

                    /* =========================================
                       REGISTER
                    ========================================= */

                    const SizedBox(height: 20),

                    Center(
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 15,
                          ),
                          children: [
                            const TextSpan(
                              text:
                                  "Don't have an account? ",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight:
                                    FontWeight.w500,
                              ),
                            ),
                            WidgetSpan(
                              alignment:
                                  PlaceholderAlignment
                                      .middle,
                              child: InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) =>
                                              const RegisterScreen(),
                                    ),
                                  );
                                },
                                child: const Padding(
                                  padding:
                                      EdgeInsets.only(
                                    left: 2,
                                  ),
                                  child: Text(
                                    'Register Here',
                                    style: TextStyle(
                                      color:
                                          Color(0xFF4CAF50),
                                      fontSize: 15,
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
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