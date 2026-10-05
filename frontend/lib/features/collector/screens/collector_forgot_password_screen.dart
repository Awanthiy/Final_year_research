import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/services/collector_auth_service.dart';
import '../../../core/services/language_service.dart';

class CollectorForgotPasswordScreen extends StatefulWidget {
  final String? initialPhone;

  const CollectorForgotPasswordScreen({
    super.key,
    this.initialPhone,
  });

  @override
  State<CollectorForgotPasswordScreen> createState() =>
      _CollectorForgotPasswordScreenState();
}

class _CollectorForgotPasswordScreenState
    extends State<CollectorForgotPasswordScreen> {
  // ==========================================================
  // COLORS
  // ==========================================================

  static const Color primaryGreen = Color(0xff0B6B2D);
  static const Color darkText = Color(0xff18211D);

  // ==========================================================
  // CONTROLLERS
  // ==========================================================

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // ==========================================================
  // STATE
  // ==========================================================

  bool isLoading = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  int currentStep = 1;
  String? resetToken;

  // ==========================================================
  // LANGUAGE
  // ==========================================================

  LanguageService get languageService => LanguageService.instance;

  bool get isSinhala => languageService.isSinhala;

  /// Short helper: t(sinhala, english)
  String t(String si, String en) => isSinhala ? si : en;

  @override
  void initState() {
    super.initState();

    // Rebuild whenever the language changes
    languageService.addListener(_onLanguageChanged);

    // Use the phone that was already typed on the login screen
    final initial = widget.initialPhone?.trim();
    if (initial != null && initial.isNotEmpty) {
      phoneController.text = initial;
    }
  }

  void _onLanguageChanged() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    languageService.removeListener(_onLanguageChanged);

    phoneController.dispose();
    otpController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  // ==========================================================
  // TEXT
  // ==========================================================

  String get title => t('මුරපදය නැවත සකසන්න', 'Reset Password');

  String get subtitle => t(
        'ඔබගේ Collector ගිණුමේ මුරපදය නැවත සකසන්න',
        'Reset your collector account password',
      );

  String get phoneTitle => t('දුරකථන අංකය', 'Phone Number');

  String get phoneDescription => t(
        'ඔබගේ ලියාපදිංචි දුරකථන අංකය ඇතුළත් කරන්න. අපි ඔබට OTP එකක් එවන්නෙමු.',
        'Enter your registered phone number. We will send you a verification OTP.',
      );

  String get phoneHint => t('දුරකථන අංකය', 'Phone Number');

  String get sendOtpText => t('OTP යවන්න', 'Send OTP');

  String get otpTitle => t('OTP තහවුරු කරන්න', 'Verify OTP');

  String get otpDescription => t(
        'ඔබගේ දුරකථනයට එවූ ඉලක්කම් 6ක OTP එක ඇතුළත් කරන්න.',
        'Enter the 6-digit OTP sent to your registered phone number.',
      );

  String get otpHint => t('OTP ඇතුළත් කරන්න', 'Enter OTP');

  String get verifyOtpText => t('OTP තහවුරු කරන්න', 'Verify OTP');

  String get resendOtpText => t('OTP නැවත යවන්න', 'Resend OTP');

  String get passwordTitle => t('නව මුරපදයක් සාදන්න', 'Create New Password');

  String get passwordDescription => t(
        'ඔබගේ ගිණුම සඳහා නව මුරපදයක් ඇතුළත් කරන්න.',
        'Enter a new password for your collector account.',
      );

  String get passwordHint => t('නව මුරපදය', 'New Password');

  String get confirmPasswordHint =>
      t('මුරපදය තහවුරු කරන්න', 'Confirm Password');

  String get resetPasswordText =>
      t('මුරපදය යාවත්කාලීන කරන්න', 'Reset Password');

  String get backToLoginText =>
      t('පිවිසුම වෙත ආපසු යන්න', 'Back to Login');

  String get successTitle => t(
        'මුරපදය සාර්ථකව වෙනස් කරන ලදී!',
        'Password Reset Successful!',
      );

  String get successDescription => t(
        'ඔබගේ Collector ගිණුමේ මුරපදය සාර්ථකව යාවත්කාලීන කර ඇත. දැන් නව මුරපදයෙන් පිවිසිය හැක.',
        'Your collector account password has been successfully updated. You can now login with your new password.',
      );

  String get stepPhoneLabel => t('දුරකථනය', 'Phone');
  String get stepOtpLabel => 'OTP';
  String get stepPasswordLabel => t('මුරපදය', 'Password');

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
            height: 1.4,
          ),
        ),
        backgroundColor: isError ? Colors.red : primaryGreen,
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
  // PHONE VALIDATION
  // ==========================================================

  bool _isValidPhone(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'[\s-]'), '');

    return RegExp(
      r'^(?:0?7\d{8}|947\d{8}|\+947\d{8})$',
    ).hasMatch(cleaned);
  }

  // ==========================================================
  // SEND FORGOT PASSWORD OTP
  // ==========================================================

  Future<void> _sendOtp() async {
    final phone = phoneController.text.trim();

    if (phone.isEmpty) {
      _showMessage(
        t('කරුණාකර දුරකථන අංකය ඇතුළත් කරන්න',
            'Please enter your phone number'),
        isError: true,
      );
      return;
    }

    if (!_isValidPhone(phone)) {
      _showMessage(
        t('කරුණාකර වලංගු දුරකථන අංකයක් ඇතුළත් කරන්න',
            'Please enter a valid phone number'),
        isError: true,
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final result = await CollectorAuthService.sendForgotPasswordOtp(
        phoneNumber: phone,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        setState(() {
          currentStep = 2;
          otpController.clear();
        });

        _showMessage(
          result['message']?.toString() ??
              t('OTP එක සාර්ථකව යවන ලදී', 'OTP sent successfully'),
        );
      } else {
        _showMessage(
          result['message']?.toString() ??
              t('OTP යැවීමට නොහැකි විය', 'Failed to send OTP'),
          isError: true,
        );
      }
    } catch (error) {
      debugPrint('COLLECTOR FORGOT PASSWORD SEND OTP ERROR: $error');

      if (!mounted) return;

      _showMessage(
        t('OTP යැවීමට නොහැකි විය. නැවත උත්සාහ කරන්න.',
            'Unable to send OTP. Please try again.'),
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
  // VERIFY FORGOT PASSWORD OTP
  // ==========================================================

  Future<void> _verifyOtp() async {
    final phone = phoneController.text.trim();
    final otp = otpController.text.trim();

    if (otp.isEmpty) {
      _showMessage(
        t('කරුණාකර OTP එක ඇතුළත් කරන්න', 'Please enter the OTP'),
        isError: true,
      );
      return;
    }

    if (!RegExp(r'^\d{6}$').hasMatch(otp)) {
      _showMessage(
        t('OTP එකේ ඉලක්කම් 6ක් තිබිය යුතුය',
            'OTP must contain exactly 6 digits'),
        isError: true,
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final result = await CollectorAuthService.verifyForgotPasswordOtp(
        phoneNumber: phone,
        otp: otp,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        final token = result['reset_token']?.toString();

        if (token == null || token.isEmpty) {
          _showMessage(
            t('Reset token එක ලබාගත නොහැකි විය.',
                'Reset token could not be received.'),
            isError: true,
          );
          return;
        }

        setState(() {
          resetToken = token;
          currentStep = 3;
        });

        _showMessage(
          result['message']?.toString() ??
              t('OTP සාර්ථකව තහවුරු කරන ලදී', 'OTP verified successfully'),
        );
      } else {
        _showMessage(
          result['message']?.toString() ??
              t('OTP තහවුරු කිරීම අසාර්ථකයි', 'OTP verification failed'),
          isError: true,
        );
      }
    } catch (error) {
      debugPrint('COLLECTOR FORGOT PASSWORD VERIFY OTP ERROR: $error');

      if (!mounted) return;

      _showMessage(
        t('OTP තහවුරු කිරීමට නොහැකි විය. නැවත උත්සාහ කරන්න.',
            'Unable to verify OTP. Please try again.'),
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
  // RESET PASSWORD
  // ==========================================================

  Future<void> _resetPassword() async {
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (resetToken == null || resetToken!.isEmpty) {
      _showMessage(
        t('Reset session එක අවලංගුයි. නැවත ආරම්භ කරන්න.',
            'Reset session is invalid. Please start again.'),
        isError: true,
      );
      return;
    }

    if (password.isEmpty || confirmPassword.isEmpty) {
      _showMessage(
        t('කරුණාකර මුරපද දෙකම ඇතුළත් කරන්න',
            'Please enter both passwords'),
        isError: true,
      );
      return;
    }

    if (password.length < 6) {
      _showMessage(
        t('මුරපදය අවම වශයෙන් අක්ෂර 6ක් විය යුතුය',
            'Password must be at least 6 characters'),
        isError: true,
      );
      return;
    }

    if (password != confirmPassword) {
      _showMessage(
        t('මුරපද දෙක එකිනෙකට ගැලපෙන්නේ නැත', 'Passwords do not match'),
        isError: true,
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final result = await CollectorAuthService.resetPassword(
        resetToken: resetToken!,
        newPassword: password,
        confirmPassword: confirmPassword,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        setState(() {
          currentStep = 4;
        });

        _showMessage(
          result['message']?.toString() ??
              t('මුරපදය සාර්ථකව යාවත්කාලීන කරන ලදී',
                  'Password reset successfully'),
        );
      } else {
        _showMessage(
          result['message']?.toString() ??
              t('මුරපදය යාවත්කාලීන කිරීමට නොහැකි විය',
                  'Failed to reset password'),
          isError: true,
        );
      }
    } catch (error) {
      debugPrint('COLLECTOR RESET PASSWORD SCREEN ERROR: $error');

      if (!mounted) return;

      _showMessage(
        t('මුරපදය යාවත්කාලීන කිරීමට නොහැකි විය. නැවත උත්සාහ කරන්න.',
            'Unable to reset password. Please try again.'),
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
  // NAVIGATION
  // ==========================================================

  void _goBack() {
    if (isLoading) return;

    if (currentStep > 1 && currentStep < 4) {
      setState(() {
        currentStep--;
      });
      return;
    }

    Navigator.pop(context);
  }

  void _backToLogin() {
    if (isLoading) return;

    Navigator.pop(context);
  }

  // ==========================================================
  // INPUT DECORATION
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
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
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
          disabledBackgroundColor: primaryGreen.withOpacity(.60),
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
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  // ==========================================================
  // STEP INDICATOR
  // ==========================================================

  Widget _buildStepIndicator() {
    return Row(
      children: [
        _buildStepCircle(number: 1, label: stepPhoneLabel),
        _buildStepLine(active: currentStep >= 2),
        _buildStepCircle(number: 2, label: stepOtpLabel),
        _buildStepLine(active: currentStep >= 3),
        _buildStepCircle(number: 3, label: stepPasswordLabel),
      ],
    );
  }

  Widget _buildStepCircle({
    required int number,
    required String label,
  }) {
    final bool completed = currentStep > number;
    final bool active = currentStep == number;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 36,
          width: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: completed || active ? primaryGreen : Colors.grey.shade300,
          ),
          alignment: Alignment.center,
          child: completed
              ? const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 19,
                )
              : Text(
                  number.toString(),
                  style: TextStyle(
                    color: active ? Colors.white : Colors.black54,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight:
                active || completed ? FontWeight.bold : FontWeight.w500,
            color: active || completed ? primaryGreen : Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine({
    required bool active,
  }) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(
          bottom: 22,
          left: 5,
          right: 5,
        ),
        color: active ? primaryGreen : Colors.grey.shade300,
      ),
    );
  }

  // ==========================================================
  // SHARED HEADING
  // ==========================================================

  Widget _stepHeading(String heading, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: darkText,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          description,
          style: const TextStyle(
            fontSize: 13,
            height: 1.6,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  // ==========================================================
  // STEP 1 - PHONE
  // ==========================================================

  Widget _buildPhoneStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepHeading(phoneTitle, phoneDescription),
        TextFormField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          enabled: !isLoading,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s-]')),
          ],
          decoration: _inputDecoration(
            hintText: phoneHint,
            prefixIcon: Icons.phone_outlined,
          ),
        ),
        const SizedBox(height: 22),
        _buildPrimaryButton(
          text: sendOtpText,
          loading: isLoading,
          onPressed: _sendOtp,
        ),
      ],
    );
  }

  // ==========================================================
  // STEP 2 - OTP
  // ==========================================================

  Widget _buildOtpStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepHeading(otpTitle, otpDescription),
        TextFormField(
          controller: otpController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          enabled: !isLoading,
          textAlign: TextAlign.center,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          decoration: _inputDecoration(
            hintText: otpHint,
            prefixIcon: Icons.lock_outline,
          ).copyWith(
            counterText: '',
          ),
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            letterSpacing: 7,
          ),
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: isLoading ? null : _sendOtp,
            child: Text(
              resendOtpText,
              style: const TextStyle(
                color: primaryGreen,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _buildPrimaryButton(
          text: verifyOtpText,
          loading: isLoading,
          onPressed: _verifyOtp,
        ),
      ],
    );
  }

  // ==========================================================
  // STEP 3 - NEW PASSWORD
  // ==========================================================

  Widget _buildPasswordStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepHeading(passwordTitle, passwordDescription),
        TextFormField(
          controller: passwordController,
          obscureText: obscurePassword,
          enabled: !isLoading,
          decoration: _inputDecoration(
            hintText: passwordHint,
            prefixIcon: Icons.lock_outline,
            suffixIcon: IconButton(
              onPressed: isLoading
                  ? null
                  : () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
              icon: Icon(
                obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Colors.black54,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: confirmPasswordController,
          obscureText: obscureConfirmPassword,
          enabled: !isLoading,
          decoration: _inputDecoration(
            hintText: confirmPasswordHint,
            prefixIcon: Icons.lock_reset_outlined,
            suffixIcon: IconButton(
              onPressed: isLoading
                  ? null
                  : () {
                      setState(() {
                        obscureConfirmPassword = !obscureConfirmPassword;
                      });
                    },
              icon: Icon(
                obscureConfirmPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Colors.black54,
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        _buildPrimaryButton(
          text: resetPasswordText,
          loading: isLoading,
          onPressed: _resetPassword,
        ),
      ],
    );
  }

  // ==========================================================
  // STEP 4 - SUCCESS
  // ==========================================================

  Widget _buildSuccessStep() {
    return Column(
      children: [
        Container(
          height: 82,
          width: 82,
          decoration: BoxDecoration(
            color: const Color(0xffEAF6EE),
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xffCDE8D5),
            ),
          ),
          child: const Icon(
            Icons.check_rounded,
            color: primaryGreen,
            size: 48,
          ),
        ),
        const SizedBox(height: 22),
        Text(
          successTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: darkText,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          successDescription,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            height: 1.7,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 28),
        _buildPrimaryButton(
          text: backToLoginText,
          loading: false,
          onPressed: _backToLogin,
        ),
      ],
    );
  }

  // ==========================================================
  // CURRENT CONTENT
  // ==========================================================

  Widget _buildCurrentStep() {
    switch (currentStep) {
      case 1:
        return _buildPhoneStep();
      case 2:
        return _buildOtpStep();
      case 3:
        return _buildPasswordStep();
      case 4:
        return _buildSuccessStep();
      default:
        return _buildPhoneStep();
    }
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // BACKGROUND
          SizedBox(
            height: size.height,
            width: size.width,
            child: Image.asset(
              'assets/images/login.png',
              fit: BoxFit.cover,
            ),
          ),

          // DARK OVERLAY
          Container(
            color: Colors.black.withOpacity(.35),
          ),

          // CONTENT
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // BACK BUTTON
                    InkWell(
                      borderRadius: BorderRadius.circular(50),
                      onTap: _goBack,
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

                    const SizedBox(height: 35),

                    // TITLE
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 31,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // CARD
                    ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(
                          sigmaX: 18,
                          sigmaY: 18,
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.84),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: Colors.white54,
                            ),
                          ),
                          child: Column(
                            children: [
                              if (currentStep < 4) ...[
                                _buildStepIndicator(),
                                const SizedBox(height: 30),
                              ],
                              _buildCurrentStep(),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // FOOTER
                    if (currentStep < 4)
                      Center(
                        child: TextButton(
                          onPressed: isLoading ? null : _backToLogin,
                          child: Text(
                            backToLoginText,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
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