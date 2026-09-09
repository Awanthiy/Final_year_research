import 'dart:ui';

import 'package:flutter/material.dart';

import '../../collector/screens/collector_main_nav_screen.dart';
import '../../../core/services/collector_auth_service.dart';
import '../../../core/services/collector_storage_service.dart';
import '../../../core/services/language_service.dart';
import '../../collector/screens/collector_forgot_password_screen.dart';

import 'welcome_screen.dart';

class CollectorLoginScreen extends StatefulWidget {
  const CollectorLoginScreen({super.key});

  @override
  State<CollectorLoginScreen> createState() =>
      _CollectorLoginScreenState();
}

class _CollectorLoginScreenState
    extends State<CollectorLoginScreen> {
  // ==========================================================
  // COLORS
  // ==========================================================

  static const Color primaryGreen = Color(0xff0B6B2D);

  // ==========================================================
  // CONTROLLERS
  // ==========================================================

  final TextEditingController phoneController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  final TextEditingController otpController =
      TextEditingController();

  // ==========================================================
  // STATE
  // ==========================================================

  bool rememberMe = true;
  bool obscurePassword = true;
  bool isLoading = false;

  // true  = Password Login
  // false = OTP Login
  bool isPasswordLogin = true;

  bool otpSent = false;

  // ==========================================================
  // LANGUAGE
  // ==========================================================

  LanguageService get languageService =>
      LanguageService.instance;

  bool get isSinhala =>
      languageService.isSinhala;

  // ==========================================================
  // LANGUAGE TEXT
  // ==========================================================

  String get welcomeTitle {
    return isSinhala
        ? 'නැවත සාදරයෙන් පිළිගනිමු!'
        : 'Welcome Back!';
  }

  String get welcomeSubtitle {
    return isSinhala
        ? 'ඔබගේ එකතුකරු ගිණුමට පිවිසීමට ඇතුළු වන්න'
        : 'Login to continue to your collector account';
  }

  String get passwordTab {
    return isSinhala
        ? 'මුරපදය'
        : 'Password';
  }

  String get otpTab {
    return isSinhala
        ? 'OTP පිවිසුම'
        : 'OTP Login';
  }

  String get phoneHint {
    return isSinhala
        ? 'දුරකථන අංකය'
        : 'Phone Number';
  }

  String get passwordHint {
    return isSinhala
        ? 'මුරපදය'
        : 'Password';
  }

  String get rememberText {
    return isSinhala
        ? 'මාව මතක තබා ගන්න'
        : 'Remember Me';
  }

  String get forgotPasswordText {
    return isSinhala
        ? 'මුරපදය අමතකද?'
        : 'Forgot Password?';
  }

  String get loginText {
    return isSinhala
        ? 'පිවිසෙන්න'
        : 'Login';
  }

  String get otpDescription {
    return isSinhala
        ? 'ඔබගේ ලියාපදිංචි දුරකථන අංකයට ඉලක්කම් 6ක OTP එකක් එවන්නෙමු.'
        : 'We will send a 6-digit OTP to your registered phone number.';
  }

  String get sendOtpText {
    return isSinhala
        ? 'OTP යවන්න'
        : 'Send OTP';
  }

  String get otpHint {
    return isSinhala
        ? 'OTP ඇතුළත් කරන්න'
        : 'Enter OTP';
  }

  String get resendOtpText {
    return isSinhala
        ? 'OTP නැවත යවන්න'
        : 'Resend OTP';
  }

  String get verifyLoginText {
    return isSinhala
        ? 'තහවුරු කර පිවිසෙන්න'
        : 'Verify & Login';
  }

  String get adminMessage {
    return isSinhala
        ? 'එකතුකරුවන්ගේ ගිණුම් පරිපාලකවරයා විසින් කළමනාකරණය කරනු ලැබේ.'
        : 'Collector accounts are managed by the administrator.';
  }

  // ==========================================================
  // SNACKBAR
  // ==========================================================

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor:
            isError ? Colors.red : primaryGreen,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // ==========================================================
  // PASSWORD LOGIN
  // ==========================================================

  Future<void> _handleLogin() async {
    final phone = phoneController.text.trim();
    final password = passwordController.text.trim();

    if (phone.isEmpty || password.isEmpty) {
      _showMessage(
        isSinhala
            ? 'කරුණාකර දුරකථන අංකය සහ මුරපදය ඇතුළත් කරන්න'
            : 'Please enter your phone number and password',
        isError: true,
      );
      return;
    }

    if (!_isValidPhone(phone)) {
      _showMessage(
        isSinhala
            ? 'කරුණාකර වලංගු දුරකථන අංකයක් ඇතුළත් කරන්න'
            : 'Please enter a valid phone number',
        isError: true,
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
            collectorData == null ||
            collectorData is! Map) {
          _showMessage(
            isSinhala
                ? 'සේවාදායකයෙන් ලැබුණු පිවිසුම් ප්‍රතිචාරය වලංගු නොවේ.'
                : 'The login response received from the server is invalid.',
            isError: true,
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
        _showMessage(
          result['message']?.toString() ??
              (isSinhala
                  ? 'එකතුකරුගේ පිවිසුම අසාර්ථකයි.'
                  : 'Collector login failed.'),
          isError: true,
        );
      }
    } catch (error) {
      if (!mounted) return;

      debugPrint(
        'COLLECTOR LOGIN ERROR: $error',
      );

      _showMessage(
        isSinhala
            ? 'පිවිසීමට නොහැක. කරුණාකර නැවත උත්සාහ කරන්න.'
            : 'Unable to login. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ==========================================================
  // SEND OTP
  // ==========================================================

  Future<void> _sendOtp() async {
    final phone = phoneController.text.trim();

    if (phone.isEmpty) {
      _showMessage(
        isSinhala
            ? 'කරුණාකර ඔබගේ දුරකථන අංකය ඇතුළත් කරන්න'
            : 'Please enter your phone number',
        isError: true,
      );
      return;
    }

    if (!_isValidPhone(phone)) {
      _showMessage(
        isSinhala
            ? 'කරුණාකර වලංගු දුරකථන අංකයක් ඇතුළත් කරන්න'
            : 'Please enter a valid phone number',
        isError: true,
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final result =
          await CollectorAuthService.sendLoginOtp(
        phoneNumber: phone,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        setState(() {
          otpSent = true;
          otpController.clear();
        });

        _showMessage(
          isSinhala
              ? 'OTP එක ඔබගේ දුරකථනයට සාර්ථකව යවන ලදී'
              : 'OTP sent successfully to your phone',
        );
      } else {
        _showMessage(
          result['message']?.toString() ??
              (isSinhala
                  ? 'OTP යැවීමට නොහැකි විය'
                  : 'Failed to send OTP'),
          isError: true,
        );
      }
    } catch (error) {
      if (!mounted) return;

      debugPrint(
        'COLLECTOR SEND OTP ERROR: $error',
      );

      _showMessage(
        isSinhala
            ? 'OTP යැවීමට නොහැකි විය. නැවත උත්සාහ කරන්න.'
            : 'Unable to send OTP. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ==========================================================
  // VERIFY OTP LOGIN
  // ==========================================================

  Future<void> _handleOtpLogin() async {
    final phone = phoneController.text.trim();
    final otp = otpController.text.trim();

    if (phone.isEmpty) {
      _showMessage(
        isSinhala
            ? 'කරුණාකර ඔබගේ දුරකථන අංකය ඇතුළත් කරන්න'
            : 'Please enter your phone number',
        isError: true,
      );
      return;
    }

    if (!_isValidPhone(phone)) {
      _showMessage(
        isSinhala
            ? 'කරුණාකර වලංගු දුරකථන අංකයක් ඇතුළත් කරන්න'
            : 'Please enter a valid phone number',
        isError: true,
      );
      return;
    }

    if (otp.isEmpty) {
      _showMessage(
        isSinhala
            ? 'කරුණාකර OTP එක ඇතුළත් කරන්න'
            : 'Please enter the OTP',
        isError: true,
      );
      return;
    }

    if (!RegExp(r'^\d{6}$').hasMatch(otp)) {
      _showMessage(
        isSinhala
            ? 'OTP එකේ ඉලක්කම් 6ක් තිබිය යුතුය'
            : 'OTP must contain exactly 6 digits',
        isError: true,
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final result =
          await CollectorAuthService.verifyLoginOtp(
        phoneNumber: phone,
        otp: otp,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        final token = result['token']?.toString();
        final collectorData = result['collector'];

        if (token == null || token.isEmpty) {
          _showMessage(
            isSinhala
                ? 'Login token එක ලබාගත නොහැකි විය. නැවත උත්සාහ කරන්න.'
                : 'Login token could not be received. Please try again.',
            isError: true,
          );
          return;
        }

        if (collectorData == null ||
            collectorData is! Map) {
          _showMessage(
            isSinhala
                ? 'එකතුකරුගේ තොරතුරු ලබාගත නොහැකි විය.'
                : 'Collector information could not be received.',
            isError: true,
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
        _showMessage(
          result['message']?.toString() ??
              (isSinhala
                  ? 'OTP තහවුරු කිරීම අසාර්ථකයි'
                  : 'OTP verification failed'),
          isError: true,
        );
      }
    } catch (error) {
      if (!mounted) return;

      debugPrint(
        'COLLECTOR VERIFY OTP ERROR: $error',
      );

      _showMessage(
        isSinhala
            ? 'OTP තහවුරු කිරීමට නොහැකි විය. නැවත උත්සාහ කරන්න.'
            : 'Unable to verify OTP. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ==========================================================
  // PHONE VALIDATION
  // ==========================================================

  bool _isValidPhone(String phone) {
    final cleaned =
        phone.replaceAll(RegExp(r'[\s-]'), '');

    return RegExp(
      r'^(?:0?7\d{8}|947\d{8}|\+947\d{8})$',
    ).hasMatch(cleaned);
  }

  // ==========================================================
  // SWITCH PASSWORD / OTP
  // ==========================================================

  void _switchLoginType(bool passwordLogin) {
    if (isLoading) return;

    setState(() {
      isPasswordLogin = passwordLogin;
      otpSent = false;
      otpController.clear();
    });
  }

  // ==========================================================
  // FORGOT PASSWORD
  // ==========================================================

  void _openForgotPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            CollectorForgotPasswordScreen(
          initialPhone:
              phoneController.text.trim(),
        ),
      ),
    );
  }

  // ==========================================================
  // BACK TO WELCOME
  // ==========================================================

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

  // ==========================================================
  // INPUT DECORATION
  // SAME AS FARMER LOGIN
  // ==========================================================

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      hintText: hintText,
      hintStyle: const TextStyle(
        color: Colors.grey,
        fontSize: 14,
      ),
      prefixIcon: Icon(
        prefixIcon,
        color: Colors.black54,
      ),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: primaryGreen,
          width: 1.2,
        ),
      ),
    );
  }

  // ==========================================================
  // PRIMARY BUTTON
  // SAME AS FARMER LOGIN
  // ==========================================================

  Widget _buildPrimaryButton({
    required String text,
    required bool loading,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          disabledBackgroundColor:
              primaryGreen.withOpacity(.60),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: loading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                text,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  // ==========================================================
  // DISPOSE
  // ==========================================================

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    otpController.dispose();

    super.dispose();
  }

  // ==========================================================
  // BUILD
  // EXACT FARMER LOGIN UI STRUCTURE
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // ========================================================
          // BACKGROUND
          // ========================================================

          SizedBox(
            height: size.height,
            width: size.width,
            child: Image.asset(
              'assets/images/login.png',
              fit: BoxFit.cover,
            ),
          ),

          // ========================================================
          // DARK OVERLAY
          // ========================================================

          Container(
            color: Colors.black.withOpacity(.35),
          ),

          // ========================================================
          // SAFE AREA
          // ========================================================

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
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    // ====================================================
                    // BACK BUTTON
                    // EXACT FARMER STYLE
                    // ====================================================

                    Row(
                      children: [
                        InkWell(
                          borderRadius:
                              BorderRadius.circular(50),
                          onTap: _goBackToWelcome,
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
                      ],
                    ),

                    // ====================================================
                    // WELCOME
                    // EXACT FARMER POSITION
                    // ====================================================

                    const SizedBox(
                      height: 45,
                    ),

                    Text(
                      welcomeTitle,
                      style:
                          const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(
                      height: 8,
                    ),

                    Text(
                      welcomeSubtitle,
                      style:
                          const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),

                    // ====================================================
                    // IMPORTANT:
                    // NO COLLECTOR PORTAL BADGE
                    // SAME AS FARMER
                    // ====================================================

                    const SizedBox(
                      height: 32,
                    ),

                    // ====================================================
                    // PASSWORD / OTP TOGGLE
                    // EXACT SAME AS FARMER
                    // ====================================================

                    Container(
                      height: 60,
                      width: double.infinity,
                      decoration:
                          BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(
                          16,
                        ),
                      ),
                      child: Row(
                        children: [
                          // ==============================================
                          // PASSWORD TAB
                          // ==============================================

                          Expanded(
                            child:
                                GestureDetector(
                              onTap: () {
                                _switchLoginType(
                                  true,
                                );
                              },
                              child:
                                  AnimatedContainer(
                                duration:
                                    const Duration(
                                  milliseconds: 180,
                                ),
                                decoration:
                                    BoxDecoration(
                                  color:
                                      isPasswordLogin
                                          ? primaryGreen
                                          : Colors
                                              .transparent,
                                  borderRadius:
                                      BorderRadius
                                          .circular(
                                    16,
                                  ),
                                ),
                                alignment:
                                    Alignment.center,
                                child: Text(
                                  passwordTab,
                                  style:
                                      TextStyle(
                                    color:
                                        isPasswordLogin
                                            ? Colors
                                                .white
                                            : Colors
                                                .black87,
                                    fontSize: 15,
                                    fontWeight:
                                        FontWeight
                                            .bold,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // ==============================================
                          // OTP TAB
                          // ==============================================

                          Expanded(
                            child:
                                GestureDetector(
                              onTap: () {
                                _switchLoginType(
                                  false,
                                );
                              },
                              child:
                                  AnimatedContainer(
                                duration:
                                    const Duration(
                                  milliseconds: 180,
                                ),
                                decoration:
                                    BoxDecoration(
                                  color:
                                      !isPasswordLogin
                                          ? primaryGreen
                                          : Colors
                                              .transparent,
                                  borderRadius:
                                      BorderRadius
                                          .circular(
                                    16,
                                  ),
                                ),
                                alignment:
                                    Alignment.center,
                                child: Text(
                                  otpTab,
                                  style:
                                      TextStyle(
                                    color:
                                        !isPasswordLogin
                                            ? Colors
                                                .white
                                            : Colors
                                                .black87,
                                    fontSize: 15,
                                    fontWeight:
                                        FontWeight
                                            .bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ====================================================
                    // EXACT FARMER SPACING
                    // ====================================================

                    const SizedBox(
                      height: 28,
                    ),

                    // ====================================================
                    // LOGIN CARD
                    // EXACT FARMER STYLE
                    // ====================================================

                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(
                        26,
                      ),
                      child:
                          BackdropFilter(
                        filter:
                            ImageFilter.blur(
                          sigmaX: 18,
                          sigmaY: 18,
                        ),
                        child:
                            Container(
                          padding:
                              const EdgeInsets
                                  .fromLTRB(
                            24,
                            22,
                            24,
                            22,
                          ),
                          decoration:
                              BoxDecoration(
                            color: Colors.white
                                .withOpacity(
                              .82,
                            ),
                            borderRadius:
                                BorderRadius
                                    .circular(
                              26,
                            ),
                            border:
                                Border.all(
                              color:
                                  Colors.white54,
                            ),
                          ),
                          child:
                              Column(
                            children: [
                              // ==========================================
                              // PHONE NUMBER
                              // ==========================================

                              TextFormField(
                                controller:
                                    phoneController,
                                keyboardType:
                                    TextInputType
                                        .phone,
                                decoration:
                                    _inputDecoration(
                                  hintText:
                                      phoneHint,
                                  prefixIcon:
                                      Icons
                                          .person_outline,
                                  suffixIcon:
                                      const Icon(
                                    Icons.call,
                                    color:
                                        Colors
                                            .black54,
                                  ),
                                ),
                                onChanged:
                                    (_) {
                                  if (otpSent) {
                                    setState(() {
                                      otpSent =
                                          false;
                                      otpController
                                          .clear();
                                    });
                                  }
                                },
                              ),

                              const SizedBox(
                                height: 18,
                              ),

                              // ==========================================
                              // PASSWORD LOGIN
                              // ==========================================

                              if (isPasswordLogin) ...[
                                TextFormField(
                                  controller:
                                      passwordController,
                                  obscureText:
                                      obscurePassword,
                                  enabled:
                                      !isLoading,
                                  textInputAction:
                                      TextInputAction
                                          .done,
                                  onFieldSubmitted:
                                      (_) {
                                    if (!isLoading) {
                                      _handleLogin();
                                    }
                                  },
                                  decoration:
                                      _inputDecoration(
                                    hintText:
                                        passwordHint,
                                    prefixIcon:
                                        Icons
                                            .lock_outline,
                                    suffixIcon:
                                        IconButton(
                                      icon:
                                          Icon(
                                        obscurePassword
                                            ? Icons
                                                .visibility_off_outlined
                                            : Icons
                                                .visibility_outlined,
                                        color:
                                            Colors
                                                .black54,
                                      ),
                                      onPressed:
                                          isLoading
                                              ? null
                                              : () {
                                                  setState(
                                                    () {
                                                      obscurePassword =
                                                          !obscurePassword;
                                                    },
                                                  );
                                                },
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  height: 14,
                                ),

                                // ==========================================
                                // REMEMBER / FORGOT
                                // EXACT FARMER STYLE
                                // ==========================================

                                Row(
                                  children: [
                                    Transform.scale(
                                      scale: .9,
                                      child:
                                          Checkbox(
                                        value:
                                            rememberMe,
                                        activeColor:
                                            primaryGreen,
                                        onChanged:
                                            isLoading
                                                ? null
                                                : (value) {
                                                    setState(
                                                      () {
                                                        rememberMe =
                                                            value ??
                                                                false;
                                                      },
                                                    );
                                                  },
                                      ),
                                    ),

                                    Flexible(
                                      child:
                                          Text(
                                        rememberText,
                                        style:
                                            const TextStyle(
                                          fontSize:
                                              13,
                                          fontWeight:
                                              FontWeight
                                                  .w500,
                                        ),
                                      ),
                                    ),

                                    const Spacer(),

                                    TextButton(
                                      onPressed:
                                          isLoading
                                              ? null
                                              : _openForgotPassword,
                                      child:
                                          Text(
                                        forgotPasswordText,
                                        style:
                                            const TextStyle(
                                          color:
                                              primaryGreen,
                                          fontSize:
                                              13,
                                          fontWeight:
                                              FontWeight
                                                  .bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(
                                  height: 12,
                                ),

                                // ==========================================
                                // LOGIN BUTTON
                                // ==========================================

                                _buildPrimaryButton(
                                  text: loginText,
                                  loading:
                                      isLoading,
                                  onPressed:
                                      _handleLogin,
                                ),
                              ]

                              // ==========================================
                              // OTP LOGIN
                              // ==========================================

                              else ...[
                                if (!otpSent) ...[
                                  Align(
                                    alignment:
                                        Alignment
                                            .centerLeft,
                                    child:
                                        Text(
                                      otpDescription,
                                      style:
                                          const TextStyle(
                                        color:
                                            Colors
                                                .black54,
                                        fontSize:
                                            13,
                                        height:
                                            1.4,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 18,
                                  ),

                                  _buildPrimaryButton(
                                    text:
                                        sendOtpText,
                                    loading:
                                        isLoading,
                                    onPressed:
                                        _sendOtp,
                                  ),
                                ] else ...[
                                  TextFormField(
                                    controller:
                                        otpController,
                                    keyboardType:
                                        TextInputType
                                            .number,
                                    enabled:
                                        !isLoading,
                                    maxLength: 6,
                                    textAlign:
                                        TextAlign
                                            .center,
                                    textInputAction:
                                        TextInputAction
                                            .done,
                                    onFieldSubmitted:
                                        (_) {
                                      if (!isLoading) {
                                        _handleOtpLogin();
                                      }
                                    },
                                    style:
                                        const TextStyle(
                                      fontSize:
                                          20,
                                      fontWeight:
                                          FontWeight
                                              .bold,
                                      letterSpacing:
                                          7,
                                    ),
                                    decoration:
                                        _inputDecoration(
                                      hintText:
                                          otpHint,
                                      prefixIcon:
                                          Icons
                                              .lock_outline,
                                    ).copyWith(
                                      counterText:
                                          '',
                                      hintStyle:
                                          const TextStyle(
                                        color:
                                            Colors
                                                .grey,
                                        fontSize:
                                            14,
                                        letterSpacing:
                                            0,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 8,
                                  ),

                                  Align(
                                    alignment:
                                        Alignment
                                            .centerRight,
                                    child:
                                        TextButton(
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
                                        minimumSize:
                                            Size
                                                .zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize
                                                .shrinkWrap,
                                      ),
                                      child:
                                          Text(
                                        resendOtpText,
                                        style:
                                            const TextStyle(
                                          color:
                                              primaryGreen,
                                          fontSize:
                                              13,
                                          fontWeight:
                                              FontWeight
                                                  .bold,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 12,
                                  ),

                                  _buildPrimaryButton(
                                    text:
                                        verifyLoginText,
                                    loading:
                                        isLoading,
                                    onPressed:
                                        _handleOtpLogin,
                                  ),
                                ],
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),

                    // ====================================================
                    // COLLECTOR ADMIN MESSAGE
                    // REGISTER SECTION එක වෙනුවට
                    // ====================================================

                    const SizedBox(
                      height: 20,
                    ),

                    Center(
                      child: Text(
                        adminMessage,
                        textAlign:
                            TextAlign.center,
                        style: TextStyle(
                          color: Colors.white
                              .withOpacity(.80),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 22,
                    ),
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