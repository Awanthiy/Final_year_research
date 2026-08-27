import 'package:flutter/material.dart';

import '../../collector/screens/collector_main_nav_screen.dart';
import '../../../core/services/collector_auth_service.dart';
import '../../../core/services/collector_storage_service.dart';

class CollectorLoginScreen extends StatefulWidget {
  const CollectorLoginScreen({super.key});

  @override
  State<CollectorLoginScreen> createState() =>
      _CollectorLoginScreenState();
}

class _CollectorLoginScreenState extends State<CollectorLoginScreen> {
  static const Color primaryGreen = Color(0xff0B6B2D);

  final TextEditingController _phoneController =
      TextEditingController();
  final TextEditingController _passwordController =
      TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loginCollector() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result =
          await CollectorAuthService.loginWithPassword(
        phoneNumber: _phoneController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        final token = result['token']?.toString();
        final collectorData = result['collector'];

        if (token == null ||
            token.isEmpty ||
            collectorData == null) {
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
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/home.png',
              fit: BoxFit.cover,
            ),
          ),

          // Dark Green Overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.55),
                    primaryGreen.withOpacity(0.45),
                    Colors.black.withOpacity(0.65),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    20,
                    12,
                    20,
                    0,
                  ),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        borderRadius:
                            BorderRadius.circular(50),
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color:
                                Colors.black.withOpacity(0.30),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 21,
                          ),
                        ),
                      ),

                      const Spacer(),

                      const Icon(
                        Icons.language_rounded,
                        color: Colors.white,
                        size: 20,
                      ),

                      const SizedBox(width: 7),

                      const Text(
                        'English',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    physics:
                        const BouncingScrollPhysics(),
                    padding:
                        const EdgeInsets.fromLTRB(
                      22,
                      50,
                      22,
                      30,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          // Title
                          const Text(
                            'Welcome Back!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 39,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                            ),
                          ),

                          const SizedBox(height: 12),

                          const Text(
                            'Login to your collector account',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                            ),
                          ),

                          const SizedBox(height: 38),

                          // Collector Label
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

                          const SizedBox(height: 20),

                          // Login Card
                          Container(
                            width: double.infinity,
                            padding:
                                const EdgeInsets.fromLTRB(
                              24,
                              28,
                              24,
                              26,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white
                                  .withOpacity(0.94),
                              borderRadius:
                                  BorderRadius.circular(28),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black
                                      .withOpacity(0.15),
                                  blurRadius: 25,
                                  offset:
                                      const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Collector Login',
                                  style: TextStyle(
                                    color:
                                        Color(0xff172033),
                                    fontSize: 22,
                                    fontWeight:
                                        FontWeight.w800,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                const Text(
                                  'Enter your registered account details',
                                  style: TextStyle(
                                    color:
                                        Color(0xff667085),
                                    fontSize: 13,
                                  ),
                                ),

                                const SizedBox(height: 25),

                                // Phone
                                TextFormField(
                                  controller:
                                      _phoneController,
                                  keyboardType:
                                      TextInputType.phone,
                                  decoration:
                                      _inputDecoration(
                                    label:
                                        'Phone Number',
                                    hint:
                                        '07X XXX XXXX',
                                    icon:
                                        Icons.phone_outlined,
                                  ),
                                  validator: (value) {
                                    if (value == null ||
                                        value
                                            .trim()
                                            .isEmpty) {
                                      return 'Please enter your phone number';
                                    }

                                    return null;
                                  },
                                ),

                                const SizedBox(height: 17),

                                // Password
                                TextFormField(
                                  controller:
                                      _passwordController,
                                  obscureText:
                                      _obscurePassword,
                                  decoration:
                                      _inputDecoration(
                                    label: 'Password',
                                    hint:
                                        'Enter password',
                                    icon:
                                        Icons.lock_outline,
                                  ).copyWith(
                                    suffixIcon:
                                        IconButton(
                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword =
                                              !_obscurePassword;
                                        });
                                      },
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons
                                                .visibility_off_outlined
                                            : Icons
                                                .visibility_outlined,
                                        color:
                                            Colors.grey,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null ||
                                        value.isEmpty) {
                                      return 'Please enter your password';
                                    }

                                    return null;
                                  },
                                ),

                                const SizedBox(height: 14),

                                // Remember + Forgot
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: Checkbox(
                                        value:
                                            _rememberMe,
                                        activeColor:
                                            primaryGreen,
                                        onChanged:
                                            (value) {
                                          setState(() {
                                            _rememberMe =
                                                value ??
                                                    false;
                                          });
                                        },
                                      ),
                                    ),

                                    const SizedBox(width: 9),

                                    const Text(
                                      'Remember Me',
                                      style: TextStyle(
                                        color: Color(
                                            0xff344054),
                                        fontSize: 13,
                                        fontWeight:
                                            FontWeight.w500,
                                      ),
                                    ),

                                    const Spacer(),

                                    TextButton(
                                      onPressed: () {
                                        // TODO:
                                        // Forgot password
                                      },
                                      child: const Text(
                                        'Forgot Password?',
                                        style: TextStyle(
                                          color:
                                              primaryGreen,
                                          fontSize: 13,
                                          fontWeight:
                                              FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 16),

                                // Login Button
                                SizedBox(
                                  width:
                                      double.infinity,
                                  height: 56,
                                  child:
                                      ElevatedButton(
                                    onPressed:
                                        _isLoading
                                            ? null
                                            : _loginCollector,
                                    style:
                                        ElevatedButton
                                            .styleFrom(
                                      backgroundColor:
                                          primaryGreen,
                                      foregroundColor:
                                          Colors.white,
                                      disabledBackgroundColor:
                                          primaryGreen
                                              .withOpacity(
                                                  0.6),
                                      elevation: 0,
                                      shape:
                                          RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius
                                                .circular(
                                                    15),
                                      ),
                                    ),
                                    child: _isLoading
                                        ? const SizedBox(
                                            width: 23,
                                            height: 23,
                                            child:
                                                CircularProgressIndicator(
                                              strokeWidth:
                                                  2.5,
                                              color:
                                                  Colors.white,
                                            ),
                                          )
                                        : const Text(
                                            'Login',
                                            style:
                                                TextStyle(
                                              fontSize:
                                                  17,
                                              fontWeight:
                                                  FontWeight
                                                      .w800,
                                            ),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // Important:
                          // Collector does NOT have Register Here.
                          Center(
                            child: Text(
                              'Collector accounts are managed by the administrator.',
                              textAlign:
                                  TextAlign.center,
                              style: TextStyle(
                                color: Colors.white
                                    .withOpacity(0.80),
                                fontSize: 12,
                                height: 1.4,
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
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: primaryGreen,
      ),
      labelStyle: const TextStyle(
        color: Color(0xff667085),
      ),
      hintStyle: const TextStyle(
        color: Color(0xff98A2B3),
      ),
      filled: true,
      fillColor: const Color(0xffF8FAF8),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xffE4E7EC),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: primaryGreen,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.redAccent,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 1.5,
        ),
      ),
    );
  }
}