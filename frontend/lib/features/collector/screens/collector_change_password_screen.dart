import 'package:flutter/material.dart';

import '../../../core/services/collector_auth_service.dart';
import '../../../core/services/language_service.dart';

class CollectorChangePasswordScreen extends StatefulWidget {
  const CollectorChangePasswordScreen({
    super.key,
  });

  @override
  State<CollectorChangePasswordScreen> createState() =>
      _CollectorChangePasswordScreenState();
}

class _CollectorChangePasswordScreenState
    extends State<CollectorChangePasswordScreen> {
  static const Color primaryGreen = Color(0xFF0B6B2D);

  static const Color pageBg = Color(0xFFF7F9F7);

  static const Color textDark = Color(0xFF252B28);

  static const Color textGrey = Color(0xFF667085);

  static const Color borderColor = Color(0xFFE7ECE8);

  static const Color lightGreen = Color(0xFFEEF7F0);

  final TextEditingController _currentPasswordController =
      TextEditingController();

  final TextEditingController _newPasswordController =
      TextEditingController();

  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _showCurrentPassword = false;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;

  bool _isLoading = false;

  LanguageService get languageService => LanguageService.instance;

  bool get isSinhala => languageService.isSinhala;

  @override
  void initState() {
    super.initState();

    languageService.addListener(
      _onLanguageChanged,
    );
  }

  @override
  void dispose() {
    languageService.removeListener(
      _onLanguageChanged,
    );

    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  void _onLanguageChanged() {
    if (!mounted) return;

    setState(() {});
  }

  // =========================================================
  // UPDATE PASSWORD
  // =========================================================

  Future<void> _updatePassword() async {
    final currentPassword =
        _currentPasswordController.text.trim();

    final newPassword =
        _newPasswordController.text.trim();

    final confirmPassword =
        _confirmPasswordController.text.trim();

    if (currentPassword.isEmpty ||
        newPassword.isEmpty ||
        confirmPassword.isEmpty) {
      _showMessage(
        isSinhala
            ? 'කරුණාකර සියලුම ක්ෂේත්‍ර පුරවන්න.'
            : 'Please fill in all fields.',
      );

      return;
    }

    if (newPassword.length < 6) {
      _showMessage(
        isSinhala
            ? 'නව මුරපදය අවම වශයෙන් අක්ෂර 6කින් සමන්විත විය යුතුය.'
            : 'New password must contain at least 6 characters.',
      );

      return;
    }

    if (newPassword != confirmPassword) {
      _showMessage(
        isSinhala
            ? 'නව මුරපද දෙක ගැළපෙන්නේ නැත.'
            : 'New passwords do not match.',
      );

      return;
    }

    if (currentPassword == newPassword) {
      _showMessage(
        isSinhala
            ? 'නව මුරපදය වත්මන් මුරපදයට වඩා වෙනස් විය යුතුය.'
            : 'New password must be different from current password.',
      );

      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result =
          await CollectorAuthService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message']?.toString() ??
                  (isSinhala
                      ? 'මුරපදය සාර්ථකව යාවත්කාලීන කරන ලදී.'
                      : 'Password updated successfully.'),
            ),
            backgroundColor: primaryGreen,
          ),
        );

        Navigator.pop(
          context,
          true,
        );
      } else {
        _showMessage(
          result['message']?.toString() ??
              (isSinhala
                  ? 'මුරපදය යාවත්කාලීන කළ නොහැක.'
                  : 'Unable to update password.'),
        );
      }
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        isSinhala
            ? 'මුරපදය යාවත්කාලීන කළ නොහැක. කරුණාකර නැවත උත්සාහ කරන්න.'
            : 'Unable to update password. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // =========================================================
  // MESSAGE
  // =========================================================

  void _showMessage(
    String message,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: textDark,
      ),
    );
  }

  // =========================================================
  // UI
  // =========================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: SingleChildScrollView(
                physics:
                    const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.fromLTRB(
                  14,
                  18,
                  14,
                  24,
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    _buildInfoCard(),

                    const SizedBox(
                      height: 20,
                    ),

                    Text(
                      isSinhala
                          ? 'වත්මන් මුරපදය'
                          : 'Current Password',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight:
                            FontWeight.w700,
                        color: textDark,
                      ),
                    ),

                    const SizedBox(
                      height: 7,
                    ),

                    _buildPasswordField(
                      controller:
                          _currentPasswordController,
                      hintText: isSinhala
                          ? 'වත්මන් මුරපදය ඇතුළත් කරන්න'
                          : 'Enter current password',
                      isVisible:
                          _showCurrentPassword,
                      onVisibilityTap: () {
                        setState(() {
                          _showCurrentPassword =
                              !_showCurrentPassword;
                        });
                      },
                    ),

                    const SizedBox(
                      height: 16,
                    ),

                    Text(
                      isSinhala
                          ? 'නව මුරපදය'
                          : 'New Password',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight:
                            FontWeight.w700,
                        color: textDark,
                      ),
                    ),

                    const SizedBox(
                      height: 7,
                    ),

                    _buildPasswordField(
                      controller:
                          _newPasswordController,
                      hintText: isSinhala
                          ? 'නව මුරපදය ඇතුළත් කරන්න'
                          : 'Enter new password',
                      isVisible:
                          _showNewPassword,
                      onVisibilityTap: () {
                        setState(() {
                          _showNewPassword =
                              !_showNewPassword;
                        });
                      },
                    ),

                    const SizedBox(
                      height: 16,
                    ),

                    Text(
                      isSinhala
                          ? 'නව මුරපදය තහවුරු කරන්න'
                          : 'Confirm New Password',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight:
                            FontWeight.w700,
                        color: textDark,
                      ),
                    ),

                    const SizedBox(
                      height: 7,
                    ),

                    _buildPasswordField(
                      controller:
                          _confirmPasswordController,
                      hintText: isSinhala
                          ? 'නව මුරපදය නැවත ඇතුළත් කරන්න'
                          : 'Re-enter new password',
                      isVisible:
                          _showConfirmPassword,
                      onVisibilityTap: () {
                        setState(() {
                          _showConfirmPassword =
                              !_showConfirmPassword;
                        });
                      },
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    Text(
                      isSinhala
                          ? 'මුරපදය අවම වශයෙන් අක්ෂර 6කින් සමන්විත විය යුතුය.'
                          : 'Password must contain at least 6 characters.',
                      style: const TextStyle(
                        fontSize: 8.5,
                        color: textGrey,
                      ),
                    ),

                    const SizedBox(
                      height: 24,
                    ),

                    _buildUpdateButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // GREEN HEADER
  // =========================================================

  Widget _buildHeader() {
    return Container(
      height: 56,
      width: double.infinity,
      color: primaryGreen,
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 56,
            child: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 17,
                color: Colors.white,
              ),
            ),
          ),

          Expanded(
            child: Text(
              isSinhala
                  ? 'මුරපදය වෙනස් කරන්න'
                  : 'Change Password',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),

          const SizedBox(
            width: 48,
            height: 56,
          ),
        ],
      ),
    );
  }

  // =========================================================
  // INFO CARD
  // =========================================================

  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius:
            BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFDCEADF),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.shield_outlined,
            size: 19,
            color: primaryGreen,
          ),

          const SizedBox(
            width: 10,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  isSinhala
                      ? 'ඔබගේ ගිණුම ආරක්ෂිතව තබා ගන්න'
                      : 'Keep your account secure',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight:
                        FontWeight.w700,
                    color: textDark,
                  ),
                ),

                const SizedBox(
                  height: 3,
                ),

                Text(
                  isSinhala
                      ? 'ඔබගේ වත්මන් මුරපදයට වඩා වෙනස් නව මුරපදයක් තෝරන්න.'
                      : 'Choose a new password that is different from your current password.',
                  style: const TextStyle(
                    fontSize: 8.5,
                    height: 1.4,
                    color: textGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // PASSWORD FIELD
  // =========================================================

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hintText,
    required bool isVisible,
    required VoidCallback onVisibilityTap,
  }) {
    return TextField(
      controller: controller,
      obscureText: !isVisible,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: textDark,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          fontSize: 10,
          color: Color(0xFF98A2B3),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 14,
        ),
        suffixIcon: IconButton(
          onPressed: onVisibilityTap,
          icon: Icon(
            isVisible
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            size: 18,
            color: textGrey,
          ),
        ),
        enabledBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(9),
          borderSide:
              const BorderSide(
            color: borderColor,
          ),
        ),
        focusedBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(9),
          borderSide:
              const BorderSide(
            color: primaryGreen,
            width: 1.2,
          ),
        ),
      ),
    );
  }

  // =========================================================
  // UPDATE BUTTON
  // =========================================================

  Widget _buildUpdateButton() {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton(
        onPressed:
            _isLoading
                ? null
                : _updatePassword,
        style:
            ElevatedButton.styleFrom(
          backgroundColor:
              primaryGreen,
          foregroundColor:
              Colors.white,
          disabledBackgroundColor:
              primaryGreen.withOpacity(
            0.55,
          ),
          elevation: 0,
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
              9,
            ),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 17,
                height: 17,
                child:
                    CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                isSinhala
                    ? 'මුරපදය යාවත්කාලීන කරන්න'
                    : 'Update Password',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight:
                      FontWeight.w700,
                ),
              ),
      ),
    );
  }
}
