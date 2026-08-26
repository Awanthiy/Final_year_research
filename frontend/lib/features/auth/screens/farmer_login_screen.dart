import 'dart:ui';
import 'package:flutter/material.dart';

import 'otp_login_screen.dart';
import 'register_screen.dart';
import '../../../core/widgets/main_nav_screen.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/storage_service.dart';

class FarmerLoginScreen extends StatefulWidget {
  const FarmerLoginScreen({super.key});

  @override
  State<FarmerLoginScreen> createState() =>
      _FarmerLoginScreenState();
}

class _FarmerLoginScreenState extends State<FarmerLoginScreen> {
  bool passwordLogin = true;
  bool rememberMe = true;
  bool obscurePassword = true;
  bool isLoading = false;

  final TextEditingController phoneController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  /* =========================================================
     LOGIN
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
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    final result = await AuthService.loginWithPassword(
      phoneNumber: phone,
      password: password,
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    if (result['success'] == true) {
      await StorageService.saveSession(
        token: result['token'],
        farmer: result['farmer'],
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              const MainNavScreen(),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ??
                'Login failed',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  /* =========================================================
     BUILD
  ========================================================= */

  @override
  Widget build(BuildContext context) {
    final size =
        MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          /* BACKGROUND */

          SizedBox(
            height: size.height,
            width: size.width,
            child: Image.asset(
              'assets/images/login.png',
              fit: BoxFit.cover,
            ),
          ),

          /* OVERLAY */

          Container(
            color:
                Colors.black.withOpacity(
              .35,
            ),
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

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    /* =========================================
                       TOP BAR
                    ========================================= */

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment
                              .spaceBetween,

                      children: [
                        InkWell(
                          borderRadius:
                              BorderRadius.circular(
                            50,
                          ),

                          onTap: () {
                            Navigator.pop(
                              context,
                            );
                          },

                          child: Container(
                            padding:
                                const EdgeInsets.all(
                              8,
                            ),

                            decoration:
                                const BoxDecoration(
                              color:
                                  Colors.white24,
                              shape:
                                  BoxShape.circle,
                            ),

                            child:
                                const Icon(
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
                              style:
                                  TextStyle(
                                color:
                                    Colors.white,
                                fontSize: 15,
                                fontWeight:
                                    FontWeight
                                        .w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    /* =========================================
                       WELCOME
                    ========================================= */

                    const SizedBox(
                      height: 45,
                    ),

                    const Text(
                      'Welcome Back!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Login to continue to your account',
                      style: TextStyle(
                        color:
                            Colors.white70,
                        fontSize: 16,
                      ),
                    ),

                    /*
                     * UPDATED:
                     * More breathing space before
                     * Password / OTP selector.
                     */

                    const SizedBox(
                      height: 42,
                    ),

                    /* =========================================
                       PASSWORD / OTP TOGGLE
                    ========================================= */

                    Container(
                      height: 56,

                      decoration:
                          BoxDecoration(
                        color: Colors.white,

                        borderRadius:
                            BorderRadius.circular(
                          16,
                        ),

                        boxShadow: [
                          BoxShadow(
                            color: Colors.black
                                .withOpacity(
                              0.05,
                            ),
                            blurRadius: 8,
                            offset:
                                const Offset(
                              0,
                              3,
                            ),
                          ),
                        ],
                      ),

                      child: Row(
                        children: [
                          Expanded(
                            child:
                                GestureDetector(
                              onTap: () {
                                setState(() {
                                  passwordLogin =
                                      true;
                                });
                              },

                              child:
                                  AnimatedContainer(
                                duration:
                                    const Duration(
                                  milliseconds:
                                      250,
                                ),

                                decoration:
                                    BoxDecoration(
                                  color:
                                      passwordLogin
                                          ? const Color(
                                              0xff0B6B2D,
                                            )
                                          : Colors
                                              .white,

                                  borderRadius:
                                      BorderRadius
                                          .circular(
                                    16,
                                  ),
                                ),

                                child:
                                    Center(
                                  child: Text(
                                    'Password',

                                    style:
                                        TextStyle(
                                      color:
                                          passwordLogin
                                              ? Colors
                                                  .white
                                              : Colors
                                                  .black87,

                                      fontWeight:
                                          FontWeight
                                              .w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          Expanded(
                            child:
                                GestureDetector(
                              onTap: () {
                                setState(() {
                                  passwordLogin =
                                      false;
                                });
                              },

                              child:
                                  AnimatedContainer(
                                duration:
                                    const Duration(
                                  milliseconds:
                                      250,
                                ),

                                decoration:
                                    BoxDecoration(
                                  color:
                                      !passwordLogin
                                          ? const Color(
                                              0xff0B6B2D,
                                            )
                                          : Colors
                                              .white,

                                  borderRadius:
                                      BorderRadius
                                          .circular(
                                    16,
                                  ),
                                ),

                                child:
                                    Center(
                                  child: Text(
                                    'OTP Login',

                                    style:
                                        TextStyle(
                                      color:
                                          !passwordLogin
                                              ? Colors
                                                  .white
                                              : Colors
                                                  .black87,

                                      fontWeight:
                                          FontWeight
                                              .w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    /*
                     * UPDATED:
                     * Small controlled space between
                     * toggle and form.
                     */

                    const SizedBox(
                      height: 18,
                    ),

                    /* =========================================
                       LOGIN CARD
                    ========================================= */

                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(
                        26,
                      ),

                      child: BackdropFilter(
                        filter:
                            ImageFilter.blur(
                          sigmaX: 18,
                          sigmaY: 18,
                        ),

                        child: Container(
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
                            color:
                                Colors.white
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

                          child: Column(
                            children: [
                              /* PHONE */

                              TextFormField(
                                controller:
                                    phoneController,

                                keyboardType:
                                    TextInputType
                                        .phone,

                                decoration:
                                    InputDecoration(
                                  filled: true,

                                  fillColor:
                                      Colors.white,

                                  hintText:
                                      'Phone Number',

                                  hintStyle:
                                      const TextStyle(
                                    color:
                                        Colors.grey,
                                    fontSize: 14,
                                  ),

                                  prefixIcon:
                                      const Icon(
                                    Icons
                                        .person_outline,
                                    color:
                                        Colors
                                            .black54,
                                  ),

                                  suffixIcon:
                                      const Icon(
                                    Icons.call,
                                    color:
                                        Colors
                                            .black54,
                                  ),

                                  border:
                                      OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius
                                            .circular(
                                      15,
                                    ),

                                    borderSide:
                                        BorderSide
                                            .none,
                                  ),
                                ),
                              ),

                              if (passwordLogin) ...[
                                const SizedBox(
                                  height: 18,
                                ),

                                /* PASSWORD */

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

                                    hintText:
                                        'Password',

                                    hintStyle:
                                        const TextStyle(
                                      color:
                                          Colors
                                              .grey,
                                      fontSize: 14,
                                    ),

                                    prefixIcon:
                                        const Icon(
                                      Icons
                                          .lock_outline,
                                      color:
                                          Colors
                                              .black54,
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
                                            Colors
                                                .black54,
                                      ),

                                      onPressed:
                                          () {
                                        setState(
                                          () {
                                            obscurePassword =
                                                !obscurePassword;
                                          },
                                        );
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
                                          BorderSide
                                              .none,
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  height: 14,
                                ),

                                /* REMEMBER / FORGOT */

                                Row(
                                  children: [
                                    Transform.scale(
                                      scale: .9,

                                      child:
                                          Checkbox(
                                        value:
                                            rememberMe,

                                        activeColor:
                                            const Color(
                                          0xff0B6B2D,
                                        ),

                                        onChanged:
                                            (value) {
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
                                      onPressed:
                                          () {},

                                      child:
                                          const Text(
                                        'Forgot Password?',

                                        style:
                                            TextStyle(
                                          color:
                                              Color(
                                            0xff0B6B2D,
                                          ),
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
                              ],

                              const SizedBox(
                                height: 12,
                              ),

                              /* LOGIN */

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
                                              if (passwordLogin) {
                                                _handleLogin();
                                              } else {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder:
                                                        (context) =>
                                                            const OtpLoginScreen(),
                                                  ),
                                                );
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

                                  child:
                                      isLoading
                                          ? const SizedBox(
                                              height:
                                                  22,
                                              width:
                                                  22,
                                              child:
                                                  CircularProgressIndicator(
                                                color:
                                                    Colors.white,
                                                strokeWidth:
                                                    2.5,
                                              ),
                                            )
                                          : Text(
                                              passwordLogin
                                                  ? 'Login'
                                                  : 'Continue with OTP',
                                              style:
                                                  const TextStyle(
                                                fontSize:
                                                    18,
                                                fontWeight:
                                                    FontWeight.bold,
                                                color:
                                                    Colors.white,
                                              ),
                                            ),
                                ),
                              ),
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
                                  "Don't have an account? ",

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

                                child:
                                    const Padding(
                                  padding:
                                      EdgeInsets
                                          .only(
                                    left: 2,
                                  ),

                                  child: Text(
                                    'Register Here',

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