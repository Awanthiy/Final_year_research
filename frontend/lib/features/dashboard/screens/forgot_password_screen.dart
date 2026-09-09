import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/services/auth_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final String initialPhone;

  const ForgotPasswordScreen({
    super.key,
    this.initialPhone = '',
  });

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends State<ForgotPasswordScreen> {
  // ==========================================================
  // CONTROLLERS
  // ==========================================================

  late final TextEditingController phoneController;

  final TextEditingController otpController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  final TextEditingController confirmPasswordController =
      TextEditingController();

  // ==========================================================
  // STATE
  // ==========================================================

  int currentStep = 0;

  bool isLoading = false;

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  String? resetToken;

  // ==========================================================
  // COLORS
  // ==========================================================

  static const Color primaryGreen =
      Color(0xFF1E7A3A);

  static const Color lightGreen =
      Color(0xFF63A66F);

  static const Color darkText =
      Color(0xFF183522);

  // ==========================================================
  // INIT
  // ==========================================================

  @override
  void initState() {
    super.initState();

    phoneController =
        TextEditingController(
      text: widget.initialPhone,
    );
  }

  // ==========================================================
  // DISPOSE
  // ==========================================================

  @override
  void dispose() {
    phoneController.dispose();
    otpController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  // ==========================================================
  // SEND OTP
  // ==========================================================

  Future<void> _sendOtp() async {
    final phone =
        phoneController.text.trim();

    if (phone.isEmpty) {
      _showMessage(
        'Please enter your phone number.',
        isError: true,
      );
      return;
    }

    if (phone.length < 9) {
      _showMessage(
        'Please enter a valid phone number.',
        isError: true,
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    final result =
        await AuthService.sendForgotPasswordOtp(
      phoneNumber: phone,
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    if (result['success'] == true) {
      setState(() {
        currentStep = 1;
        resetToken = null;
        otpController.clear();
      });

      _showMessage(
        'OTP sent successfully.',
      );
    } else {
      _showMessage(
        result['message'] ??
            'Failed to send OTP.',
        isError: true,
      );
    }
  }

  // ==========================================================
  // VERIFY OTP
  // ==========================================================

  Future<void> _verifyOtp() async {
    final phone =
        phoneController.text.trim();

    final otp =
        otpController.text.trim();

    if (otp.isEmpty) {
      _showMessage(
        'Please enter the OTP.',
        isError: true,
      );
      return;
    }

    if (otp.length != 6) {
      _showMessage(
        'OTP must contain 6 digits.',
        isError: true,
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    final result =
        await AuthService.verifyForgotPasswordOtp(
      phoneNumber: phone,
      otp: otp,
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    // ========================================================
    // OTP VERIFIED
    // ========================================================

    if (result['success'] == true) {
      final dynamic token =
          result['reset_token'];

      // ======================================================
      // TOKEN MUST EXIST
      // ======================================================

      if (token == null ||
          token.toString().trim().isEmpty) {
        _showMessage(
          'Reset session could not be created. Please request a new OTP.',
          isError: true,
        );
        return;
      }

      // ======================================================
      // SAVE RESET TOKEN
      // ======================================================

      setState(() {
        resetToken =
            token.toString().trim();

        currentStep = 2;
      });

      _showMessage(
        'OTP verified successfully.',
      );
    } else {
      _showMessage(
        result['message'] ??
            'Invalid OTP.',
        isError: true,
      );
    }
  }

  // ==========================================================
  // RESET PASSWORD
  // ==========================================================

  Future<void> _resetPassword() async {
    final password =
        passwordController.text;

    final confirmPassword =
        confirmPasswordController.text;

    if (password.isEmpty ||
        confirmPassword.isEmpty) {
      _showMessage(
        'Please fill both password fields.',
        isError: true,
      );
      return;
    }

    if (password.length < 6) {
      _showMessage(
        'Password must be at least 6 characters.',
        isError: true,
      );
      return;
    }

    if (password != confirmPassword) {
      _showMessage(
        'Passwords do not match.',
        isError: true,
      );
      return;
    }

    // ========================================================
    // CHECK RESET TOKEN
    // ========================================================

    final token =
        resetToken?.trim();

    if (token == null ||
        token.isEmpty) {
      _showMessage(
        'Reset session expired. Please start again.',
        isError: true,
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    final result =
        await AuthService.resetPassword(
      resetToken: token,
      newPassword: password,
      confirmPassword: confirmPassword,
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    // ========================================================
    // PASSWORD RESET SUCCESS
    // ========================================================

    if (result['success'] == true) {
      // Clear token immediately
      setState(() {
        resetToken = null;
      });

      _showMessage(
        'Password reset successfully.',
      );

      await Future.delayed(
        const Duration(
          milliseconds: 700,
        ),
      );

      if (!mounted) return;

      Navigator.pop(context);
    } else {
      _showMessage(
        result['message'] ??
            'Failed to reset password.',
        isError: true,
      );
    }
  }

  // ==========================================================
  // MESSAGE
  // ==========================================================

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(message),
        behavior:
            SnackBarBehavior.floating,
        backgroundColor:
            isError
                ? Colors.red.shade700
                : primaryGreen,
        shape:
            RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(12),
        ),
      ),
    );
  }

  // ==========================================================
  // BACK
  // ==========================================================

  void _goBackStep() {
    if (currentStep == 0) {
      Navigator.pop(context);
      return;
    }

    setState(() {
      currentStep--;
    });
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/login.png',
            fit: BoxFit.cover,
          ),

          Container(
            color:
                Colors.black.withOpacity(0.48),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 30,
                ),
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(
                    maxWidth: 460,
                  ),
                  child: ClipRRect(
                    borderRadius:
                        BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter:
                          ImageFilter.blur(
                        sigmaX: 18,
                        sigmaY: 18,
                      ),
                      child: Container(
                        padding:
                            const EdgeInsets.all(26),
                        decoration:
                            BoxDecoration(
                          color: Colors.white
                              .withOpacity(0.93),
                          borderRadius:
                              BorderRadius.circular(30),
                          border: Border.all(
                            color: Colors.white
                                .withOpacity(0.5),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black
                                  .withOpacity(0.20),
                              blurRadius: 30,
                              offset:
                                  const Offset(
                                0,
                                15,
                              ),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            IconButton(
                              onPressed:
                                  _goBackStep,
                              icon:
                                  const Icon(
                                Icons
                                    .arrow_back_ios_new_rounded,
                                size: 20,
                              ),
                              padding:
                                  EdgeInsets.zero,
                              constraints:
                                  const BoxConstraints(),
                              color: darkText,
                            ),

                            const SizedBox(
                              height: 22,
                            ),

                            Center(
                              child: Container(
                                width: 72,
                                height: 72,
                                decoration:
                                    BoxDecoration(
                                  color:
                                      primaryGreen
                                          .withOpacity(
                                    0.12,
                                  ),
                                  shape:
                                      BoxShape.circle,
                                ),
                                child:
                                    const Icon(
                                  Icons
                                      .lock_reset_rounded,
                                  size: 38,
                                  color:
                                      primaryGreen,
                                ),
                              ),
                            ),

                            const SizedBox(
                              height: 22,
                            ),

                            Center(
                              child: Text(
                                _getTitle(),
                                textAlign:
                                    TextAlign.center,
                                style:
                                    const TextStyle(
                                  fontSize: 27,
                                  fontWeight:
                                      FontWeight.w800,
                                  color: darkText,
                                ),
                              ),
                            ),

                            const SizedBox(
                              height: 8,
                            ),

                            Center(
                              child: Text(
                                _getSubtitle(),
                                textAlign:
                                    TextAlign.center,
                                style:
                                    TextStyle(
                                  fontSize: 14,
                                  height: 1.5,
                                  color: Colors
                                      .grey.shade600,
                                ),
                              ),
                            ),

                            const SizedBox(
                              height: 30,
                            ),

                            _buildStepIndicator(),

                            const SizedBox(
                              height: 30,
                            ),

                            AnimatedSwitcher(
                              duration:
                                  const Duration(
                                milliseconds: 250,
                              ),
                              child:
                                  _buildCurrentStep(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // TITLE
  // ==========================================================

  String _getTitle() {
    switch (currentStep) {
      case 1:
        return 'Verify OTP';

      case 2:
        return 'Create New Password';

      default:
        return 'Forgot Password?';
    }
  }

  // ==========================================================
  // SUBTITLE
  // ==========================================================

  String _getSubtitle() {
    switch (currentStep) {
      case 1:
        return 'Enter the 6-digit OTP sent to your registered phone number.';

      case 2:
        return 'Create a strong new password for your farmer account.';

      default:
        return 'Enter your registered phone number and we’ll send you a verification code.';
    }
  }

  // ==========================================================
  // STEP INDICATOR
  // ==========================================================

  Widget _buildStepIndicator() {
    return Row(
      children: [
        _stepCircle(
          number: '1',
          active: currentStep >= 0,
        ),
        _stepLine(
          active: currentStep >= 1,
        ),
        _stepCircle(
          number: '2',
          active: currentStep >= 1,
        ),
        _stepLine(
          active: currentStep >= 2,
        ),
        _stepCircle(
          number: '3',
          active: currentStep >= 2,
        ),
      ],
    );
  }

  Widget _stepCircle({
    required String number,
    required bool active,
  }) {
    return Container(
      width: 32,
      height: 32,
      decoration:
          BoxDecoration(
        color: active
            ? primaryGreen
            : Colors.grey.shade200,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          number,
          style: TextStyle(
            color: active
                ? Colors.white
                : Colors.grey.shade500,
            fontWeight:
                FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _stepLine({
    required bool active,
  }) {
    return Expanded(
      child: Container(
        height: 2,
        margin:
            const EdgeInsets.symmetric(
          horizontal: 7,
        ),
        color: active
            ? primaryGreen
            : Colors.grey.shade200,
      ),
    );
  }

  // ==========================================================
  // CURRENT STEP
  // ==========================================================

  Widget _buildCurrentStep() {
    switch (currentStep) {
      case 1:
        return _buildOtpStep();

      case 2:
        return _buildPasswordStep();

      default:
        return _buildPhoneStep();
    }
  }

  // ==========================================================
  // PHONE STEP
  // ==========================================================

  Widget _buildPhoneStep() {
    return Column(
      key:
          const ValueKey('phone'),
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        _buildLabel(
          'Registered Phone Number',
        ),

        const SizedBox(
          height: 9,
        ),

        _buildTextField(
          controller:
              phoneController,
          hint:
              'Enter your phone number',
          icon:
              Icons.phone_outlined,
          keyboardType:
              TextInputType.phone,
        ),

        const SizedBox(
          height: 24,
        ),

        _buildButton(
          text: 'Send OTP',
          icon:
              Icons.sms_outlined,
          onPressed:
              isLoading
                  ? null
                  : _sendOtp,
        ),
      ],
    );
  }

  // ==========================================================
  // OTP STEP
  // ==========================================================

  Widget _buildOtpStep() {
    return Column(
      key:
          const ValueKey('otp'),
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        _buildLabel(
          'Verification Code',
        ),

        const SizedBox(
          height: 9,
        ),

        _buildTextField(
          controller:
              otpController,
          hint:
              'Enter 6-digit OTP',
          icon:
              Icons.password_rounded,
          keyboardType:
              TextInputType.number,
          maxLength: 6,
        ),

        const SizedBox(
          height: 24,
        ),

        _buildButton(
          text: 'Verify OTP',
          icon:
              Icons.verified_outlined,
          onPressed:
              isLoading
                  ? null
                  : _verifyOtp,
        ),

        const SizedBox(
          height: 14,
        ),

        Center(
          child: TextButton(
            onPressed:
                isLoading
                    ? null
                    : _sendOtp,
            child: const Text(
              'Resend OTP',
              style:
                  TextStyle(
                color:
                    primaryGreen,
                fontWeight:
                    FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // PASSWORD STEP
  // ==========================================================

  Widget _buildPasswordStep() {
    return Column(
      key:
          const ValueKey('password'),
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        _buildLabel(
          'New Password',
        ),

        const SizedBox(
          height: 9,
        ),

        _buildTextField(
          controller:
              passwordController,
          hint:
              'Enter new password',
          icon:
              Icons.lock_outline_rounded,
          obscureText:
              obscurePassword,
          suffixIcon:
              IconButton(
            onPressed: () {
              setState(() {
                obscurePassword =
                    !obscurePassword;
              });
            },
            icon: Icon(
              obscurePassword
                  ? Icons
                      .visibility_off_outlined
                  : Icons
                      .visibility_outlined,
            ),
          ),
        ),

        const SizedBox(
          height: 18,
        ),

        _buildLabel(
          'Confirm Password',
        ),

        const SizedBox(
          height: 9,
        ),

        _buildTextField(
          controller:
              confirmPasswordController,
          hint:
              'Re-enter new password',
          icon:
              Icons.lock_outline_rounded,
          obscureText:
              obscureConfirmPassword,
          suffixIcon:
              IconButton(
            onPressed: () {
              setState(() {
                obscureConfirmPassword =
                    !obscureConfirmPassword;
              });
            },
            icon: Icon(
              obscureConfirmPassword
                  ? Icons
                      .visibility_off_outlined
                  : Icons
                      .visibility_outlined,
            ),
          ),
        ),

        const SizedBox(
          height: 24,
        ),

        _buildButton(
          text: 'Reset Password',
          icon:
              Icons
                  .check_circle_outline_rounded,
          onPressed:
              isLoading
                  ? null
                  : _resetPassword,
        ),
      ],
    );
  }

  // ==========================================================
  // LABEL
  // ==========================================================

  Widget _buildLabel(
    String text,
  ) {
    return Text(
      text,
      style:
          const TextStyle(
        fontSize: 13,
        fontWeight:
            FontWeight.w700,
        color: darkText,
      ),
    );
  }

  // ==========================================================
  // TEXT FIELD
  // ==========================================================

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    int? maxLength,
  }) {
    return TextField(
      controller:
          controller,
      keyboardType:
          keyboardType,
      obscureText:
          obscureText,
      maxLength:
          maxLength,
      style:
          const TextStyle(
        fontWeight:
            FontWeight.w600,
        color: darkText,
      ),
      decoration:
          InputDecoration(
        counterText: '',
        hintText:
            hint,
        hintStyle:
            TextStyle(
          color:
              Colors.grey.shade500,
          fontWeight:
              FontWeight.w400,
        ),
        prefixIcon:
            Icon(
          icon,
          color:
              primaryGreen,
        ),
        suffixIcon:
            suffixIcon,
        filled: true,
        fillColor:
            Colors.grey.shade100,
        contentPadding:
            const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
            15,
          ),
          borderSide:
              BorderSide.none,
        ),
        enabledBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
            15,
          ),
          borderSide:
              BorderSide.none,
        ),
        focusedBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
            15,
          ),
          borderSide:
              const BorderSide(
            color:
                primaryGreen,
            width: 1.4,
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // BUTTON
  // ==========================================================

  Widget _buildButton({
    required String text,
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width:
          double.infinity,
      height: 54,
      child:
          ElevatedButton(
        onPressed:
            onPressed,
        style:
            ElevatedButton.styleFrom(
          backgroundColor:
              primaryGreen,
          disabledBackgroundColor:
              primaryGreen
                  .withOpacity(
            0.55,
          ),
          elevation: 0,
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
              15,
            ),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child:
                    CircularProgressIndicator(
                  strokeWidth:
                      2.5,
                  valueColor:
                      AlwaysStoppedAnimation<
                          Color>(
                    Colors.white,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment:
                    MainAxisAlignment
                        .center,
                children: [
                  Icon(
                    icon,
                    size: 21,
                    color:
                        Colors.white,
                  ),
                  const SizedBox(
                    width: 9,
                  ),
                  Text(
                    text,
                    style:
                        const TextStyle(
                      color:
                          Colors.white,
                      fontSize:
                          15,
                      fontWeight:
                          FontWeight.w700,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}