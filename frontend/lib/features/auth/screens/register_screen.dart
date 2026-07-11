import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

// PLACEHOLDER FOR NEXT SCREEN: Replace this placeholder with your actual next file import later
class NextScreenPlaceholder extends StatelessWidget {
  const NextScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Next Screen")),
      body: const Center(child: Text("Welcome to the next screen!")),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final fullNameController = TextEditingController();
  final nicController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool hidePassword = true;
  bool hideConfirmPassword = true;

  @override
  void dispose() {
    fullNameController.dispose();
    nicController.dispose();
    phoneController.dispose();
    addressController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // Reusable Input Decoration Builder
  InputDecoration _fieldDecoration({
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    final baseBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    );

    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey.shade600),
      prefixIcon: Icon(icon, color: AppColors.primaryGreen),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: baseBorder,
      enabledBorder: baseBorder,
      focusedBorder: baseBorder.copyWith(
        borderSide: BorderSide(color: AppColors.primaryGreen, width: 2),
      ),
      errorBorder: baseBorder.copyWith(
        borderSide: const BorderSide(color: Colors.redAccent, width: 1),
      ),
      focusedErrorBorder: baseBorder.copyWith(
        borderSide: const BorderSide(color: Colors.redAccent, width: 2),
      ),
    );
  }

  // Clean, Separated Validation Logic
  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return "$fieldName is required";
    }
    return null;
  }

  String? _validatePhone(String? value) {
    final requiredCheck = _validateRequired(value, "Phone Number");
    if (requiredCheck != null) return requiredCheck;

    String cleanPhone = value!.replaceAll(RegExp(r'\s+'), '');
    if (!RegExp(r'^(?:\+94|94|0)?7[0-9]{8}$').hasMatch(cleanPhone)) {
      return "Enter a valid Sri Lankan phone number";
    }
    return null;
  }

  String? _validateNic(String? value) {
    final requiredCheck = _validateRequired(value, "NIC Number");
    if (requiredCheck != null) return requiredCheck;

    String cleanNic = value!.trim().toUpperCase();
    bool oldNic = RegExp(r'^[0-9]{9}[VX]$').hasMatch(cleanNic);
    bool newNic = RegExp(r'^[0-9]{12}$').hasMatch(cleanNic);
    if (!oldNic && !newNic) {
      return "Enter a valid Sri Lankan NIC (e.g., 199012345678 or 901234567V)";
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final requiredCheck = _validateRequired(value, "Password");
    if (requiredCheck != null) return requiredCheck;

    if (value!.length < 6) {
      return "Minimum 6 characters required";
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    final requiredCheck = _validateRequired(value, "Confirm Password");
    if (requiredCheck != null) return requiredCheck;

    if (value != passwordController.text) {
      return "Passwords do not match";
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: AppColors.primaryGreen,
          selectionColor: AppColors.primaryGreen.withOpacity(0.3),
          selectionHandleColor: AppColors.primaryGreen,
        ),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F9F5), 
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          centerTitle: true,
          title: const Text(
            "Create Your Account",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF1B4D3E),
            ),
          ),
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                const SizedBox(height: 10),

                // Full Name
                TextFormField(
                  controller: fullNameController,
                  textInputAction: TextInputAction.next,
                  decoration: _fieldDecoration(label: "Full Name", icon: Icons.person_outline),
                  validator: (value) => _validateRequired(value, "Full Name"),
                ),
                const SizedBox(height: 16),

                // NIC Number
                TextFormField(
                  controller: nicController,
                  textInputAction: TextInputAction.next,
                  decoration: _fieldDecoration(label: "NIC Number", icon: Icons.badge_outlined),
                  validator: _validateNic,
                ),
                const SizedBox(height: 16),

                // Phone Number
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: _fieldDecoration(label: "Phone Number", icon: Icons.phone_outlined),
                  validator: _validatePhone,
                ),
                const SizedBox(height: 16),

                // Address
                TextFormField(
                  controller: addressController,
                  textInputAction: TextInputAction.next,
                  decoration: _fieldDecoration(label: "Address", icon: Icons.location_on_outlined),
                  validator: (value) => _validateRequired(value, "Address"),
                ),
                const SizedBox(height: 24),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Profile",
                    style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                  ),
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 38,
                          backgroundColor: Colors.grey.shade300,
                          child: const Icon(Icons.person, size: 38, color: Colors.white),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: CircleAvatar(
                            radius: 13,
                            backgroundColor: AppColors.primaryGreen,
                            child: const Icon(Icons.camera_alt, color: Colors.white, size: 15),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 55),
                          side: BorderSide(color: Colors.grey.shade400),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () {
                          // TODO: Implement image picker logic
                        },
                        icon: Icon(Icons.photo_library_outlined, color: Colors.grey.shade700),
                        label: Text("Choose Photo", style: TextStyle(color: Colors.grey.shade800)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Password
                TextFormField(
                  controller: passwordController,
                  obscureText: hidePassword,
                  textInputAction: TextInputAction.next,
                  decoration: _fieldDecoration(
                    label: "Password",
                    icon: Icons.lock_outline,
                    suffix: IconButton(
                      icon: Icon(
                        hidePassword ? Icons.visibility : Icons.visibility_off,
                        color: Colors.grey.shade600,
                      ),
                      onPressed: () => setState(() => hidePassword = !hidePassword),
                    ),
                  ),
                  validator: _validatePassword,
                ),
                const SizedBox(height: 16),

                // Confirm Password
                TextFormField(
                  controller: confirmPasswordController,
                  obscureText: hideConfirmPassword,
                  textInputAction: TextInputAction.done,
                  decoration: _fieldDecoration(
                    label: "Confirm Password",
                    icon: Icons.lock_outline,
                    suffix: IconButton(
                      icon: Icon(
                        hideConfirmPassword ? Icons.visibility : Icons.visibility_off,
                        color: Colors.grey.shade600,
                      ),
                      onPressed: () => setState(() => hideConfirmPassword = !hideConfirmPassword),
                    ),
                  ),
                  validator: _validateConfirmPassword,
                ),
                const SizedBox(height: 35),

                // GUARANTEED PERFECTLY CENTERED "NEXT" BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NextScreenPlaceholder(),
                          ),
                        );
                      }
                    },
                    child: const Center(
                      child: Text(
                        "Next",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}