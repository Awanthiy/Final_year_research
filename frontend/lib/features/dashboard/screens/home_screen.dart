import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/services/farmer_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/profile_image_notifier.dart';
import '../../../core/services/language_service.dart';

// ==========================================================
// ADVANCE REQUEST SCREEN
// ==========================================================

import 'advance_request_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const Color primaryGreen = Color(0xFF1E7A3F);
  static const Color darkGreen = Color(0xFF0C5E33);
  static const Color iconBg = Color(0xFFEBF5EE);
  static const Color pageBg = Color(0xFFF7F9F7);
  static const Color textDark = Color(0xFF18211D);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _farmerName = '';
  String _farmerId = '';

  bool _isLoading = true;
  bool _isRefreshing = false;

  String? _errorMessage;

  // ==========================================================
  // HOME DATA
  // ==========================================================

  double _todayWeight = 0;
  double _todayEarnings = 0;

  double _monthlyWeight = 0;
  double _monthlyEarnings = 0;

  int _verifiedCount = 0;
  int _pendingCount = 0;

  // ==========================================================
  // LANGUAGE
  // ==========================================================

  LanguageService get languageService =>
      LanguageService.instance;

  bool get isSinhala =>
      languageService.isSinhala;

  // ==========================================================
  // INIT
  // ==========================================================

  @override
  void initState() {
    super.initState();

    languageService.addListener(
      _onLanguageChanged,
    );

    _loadHomeData();

    if (!ProfileImageNotifier
        .instance
        .hasLoaded) {
      ProfileImageNotifier
          .instance
          .load();
    }
  }

  // ==========================================================
  // LANGUAGE CHANGE
  // ==========================================================

  void _onLanguageChanged() {
    if (!mounted) return;

    setState(() {});
  }

  // ==========================================================
  // DISPOSE
  // ==========================================================

  @override
  void dispose() {
    languageService.removeListener(
      _onLanguageChanged,
    );

    super.dispose();
  }

  // ==========================================================
  // LOAD HOME DATA
  // ==========================================================

  Future<void> _loadHomeData({
    bool refresh = false,
  }) async {
    if (!mounted) return;

    setState(() {
      if (refresh) {
        _isRefreshing = true;
      } else {
        _isLoading = true;
      }

      _errorMessage = null;
    });

    try {
      // ------------------------------------------------------
      // PROFILE
      // ------------------------------------------------------

      final farmer =
          await StorageService.getFarmer();

      // ------------------------------------------------------
      // COLLECTIONS
      // ------------------------------------------------------

      final collectionResult =
          await FarmerService.getCollections();

      // ------------------------------------------------------
      // EARNINGS
      // ------------------------------------------------------

      final earningsResult =
          await FarmerService.getEarnings();

      if (!mounted) return;

      // ------------------------------------------------------
      // PROFILE DATA
      // ------------------------------------------------------

      final String farmerName =
          farmer?['full_name']?.toString() ??
              (isSinhala
                  ? 'ගොවි මහතා/මහත්මිය'
                  : 'Farmer');

      final String farmerId =
          farmer?['farmer_id']?.toString() ??
              '---';

      // ------------------------------------------------------
      // COLLECTION DATA
      // ------------------------------------------------------

      final collections =
          collectionResult['success'] == true
              ? List<dynamic>.from(
                  collectionResult[
                          'collections'] ??
                      [],
                )
              : <dynamic>[];

      // ------------------------------------------------------
      // EARNINGS DATA
      // ------------------------------------------------------

      final summary =
          earningsResult['success'] == true
              ? Map<String, dynamic>.from(
                  earningsResult['summary'] ??
                      {},
                )
              : <String, dynamic>{};

      // ------------------------------------------------------
      // CALCULATE HOME DATA
      // ------------------------------------------------------

      final calculated =
          _calculateHomeData(
        collections,
        summary,
      );

      // ------------------------------------------------------
      // ERROR HANDLING
      // ------------------------------------------------------

      if (collectionResult['success'] !=
              true &&
          earningsResult['success'] !=
              true) {
        setState(() {
          _isLoading = false;
          _isRefreshing = false;

          _errorMessage =
              collectionResult['message'] ??
                  earningsResult['message'] ??
                  (isSinhala
                      ? 'මුල් පිටුවේ දත්ත පූරණය කළ නොහැක'
                      : 'Could not load dashboard data');
        });

        return;
      }

      // ------------------------------------------------------
      // UPDATE STATE
      // ------------------------------------------------------

      setState(() {
        _farmerName = farmerName;
        _farmerId = farmerId;

        _todayWeight =
            calculated['todayWeight'] ?? 0;

        _todayEarnings =
            calculated['todayEarnings'] ?? 0;

        _monthlyWeight =
            calculated['monthlyWeight'] ?? 0;

        _monthlyEarnings =
            calculated['monthlyEarnings'] ?? 0;

        _verifiedCount =
            calculated['verifiedCount'] ?? 0;

        _pendingCount =
            calculated['pendingCount'] ?? 0;

        _isLoading = false;
        _isRefreshing = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _isRefreshing = false;

        _errorMessage =
            isSinhala
                ? 'මුල් පිටුවේ දත්ත පූරණය කළ නොහැක'
                : 'Could not load dashboard data';
      });
    }
  }

  // ==========================================================
  // CALCULATE HOME DATA
  // ==========================================================

  Map<String, dynamic> _calculateHomeData(
    List<dynamic> collections,
    Map<String, dynamic> summary,
  ) {
    final now = DateTime.now();

    double todayWeight = 0;
    double todayEarnings = 0;

    double monthlyWeight = 0;
    double monthlyEarnings = 0;

    int verifiedCount = 0;
    int pendingCount = 0;

    // --------------------------------------------------------
    // SUMMARY FALLBACKS
    // --------------------------------------------------------

    final summaryWeight = _number(
      _firstValue(
        summary,
        [
          'total_weight',
          'totalWeight',
          'net_weight',
          'netWeight',
        ],
      ),
    );

    final summaryEarnings = _number(
      _firstValue(
        summary,
        [
          'total_earnings',
          'totalEarnings',
          'estimated_value',
          'estimatedValue',
          'net_amount',
          'netAmount',
        ],
      ),
    );

    // --------------------------------------------------------
    // COLLECTION RECORDS
    // --------------------------------------------------------

    for (final raw in collections) {
      if (raw is! Map) continue;

      final collection =
          Map<String, dynamic>.from(raw);

      final dateValue =
          collection['collection_date'];

      final date =
          _parseDate(dateValue);

      final netWeight = _number(
        collection['net_weight'],
      );

      final estimatedValue = _number(
        collection['estimated_value'],
      );

      final status =
          collection['status']
                  ?.toString()
                  .toLowerCase() ??
              'pending';

      // ------------------------------------------------------
      // STATUS
      // ------------------------------------------------------

      if (status == 'verified') {
        verifiedCount++;
      } else if (status == 'pending') {
        pendingCount++;
      }

      // ------------------------------------------------------
      // MONTH
      // ------------------------------------------------------

      if (date != null &&
          date.year == now.year &&
          date.month == now.month) {
        monthlyWeight += netWeight;
        monthlyEarnings += estimatedValue;
      }

      // ------------------------------------------------------
      // TODAY
      // ------------------------------------------------------

      if (date != null &&
          date.year == now.year &&
          date.month == now.month &&
          date.day == now.day) {
        todayWeight += netWeight;
        todayEarnings += estimatedValue;
      }
    }

    // --------------------------------------------------------
    // BACKEND SUMMARY FALLBACK
    // --------------------------------------------------------

    if (monthlyWeight == 0 &&
        summaryWeight > 0) {
      monthlyWeight = summaryWeight;
    }

    if (monthlyEarnings == 0 &&
        summaryEarnings > 0) {
      monthlyEarnings = summaryEarnings;
    }

    return {
      'todayWeight': todayWeight,
      'todayEarnings': todayEarnings,
      'monthlyWeight': monthlyWeight,
      'monthlyEarnings': monthlyEarnings,
      'verifiedCount': verifiedCount,
      'pendingCount': pendingCount,
    };
  }

  // ==========================================================
  // FIRST VALUE
  // ==========================================================

  dynamic _firstValue(
    Map<String, dynamic> data,
    List<String> keys,
  ) {
    for (final key in keys) {
      if (data.containsKey(key) &&
          data[key] != null) {
        return data[key];
      }
    }

    return null;
  }

  // ==========================================================
  // NUMBER
  // ==========================================================

  double _number(dynamic value) {
    return double.tryParse(
          value?.toString() ?? '0',
        ) ??
        0;
  }

  // ==========================================================
  // DATE PARSER
  // ==========================================================

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;

    final raw =
        value.toString().trim();

    if (raw.isEmpty) return null;

    return DateTime.tryParse(raw);
  }

  // ==========================================================
  // MONEY
  // ==========================================================

  String _money(dynamic value) {
    return 'LKR ${_number(value).toStringAsFixed(2)}';
  }

  // ==========================================================
  // GREETING
  // ==========================================================

  String _greeting() {
    final hour =
        DateTime.now().hour;

    if (isSinhala) {
      if (hour < 12) {
        return 'සුභ උදෑසනක්,';
      }

      if (hour < 17) {
        return 'සුභ දහවලක්,';
      }

      return 'සුභ සන්ධ්‍යාවක්,';
    }

    if (hour < 12) {
      return 'Good morning,';
    }

    if (hour < 17) {
      return 'Good afternoon,';
    }

    return 'Good evening,';
  }

  // ==========================================================
  // OPEN ADVANCE REQUEST
  // ==========================================================

  Future<void> _openAdvanceRequest() async {
    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const AdvanceRequestScreen(),
      ),
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          HomeScreen.pageBg,

      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color:
              HomeScreen.primaryGreen,

          onRefresh: () =>
              _loadHomeData(
            refresh: true,
          ),

          child: SingleChildScrollView(
            physics:
                const AlwaysScrollableScrollPhysics(
              parent:
                  BouncingScrollPhysics(),
            ),

            padding:
                const EdgeInsets.fromLTRB(
              16,
              14,
              16,
              28,
            ),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                _buildHeader(),

                const SizedBox(
                  height: 22,
                ),

                if (_errorMessage != null)
                  _buildErrorBanner(),

                _buildWelcomeBanner(),

                const SizedBox(
                  height: 28,
                ),

                _buildMonthlyCollectionCard(),

                const SizedBox(
                  height: 16,
                ),

                // ==================================================
                // ADVANCE REQUEST BUTTON
                // ==================================================

                _buildAdvanceRequestCard(),

                const SizedBox(
                  height: 22,
                ),

                _buildThisMonthSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // HEADER
  // ==========================================================

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              Text(
                _greeting(),

                style:
                    const TextStyle(
                  fontSize: 11,
                  fontWeight:
                      FontWeight.w500,
                  color:
                      HomeScreen.primaryGreen,
                ),
              ),

              const SizedBox(
                height: 4,
              ),

              Text(
                _isLoading
                    ? '...'
                    : _farmerName,

                maxLines: 1,

                overflow:
                    TextOverflow.ellipsis,

                style:
                    const TextStyle(
                  fontSize: 20,
                  height: 1.1,
                  fontWeight:
                      FontWeight.w800,
                  color:
                      HomeScreen.textDark,
                ),
              ),

              const SizedBox(
                height: 5,
              ),

              Text(
                isSinhala
                    ? 'ගොවි අංකය: '
                        '${_isLoading ? '...' : _farmerId}'
                    : 'Farmer ID: '
                        '${_isLoading ? '...' : _farmerId}',

                style:
                    const TextStyle(
                  fontSize: 10,
                  fontWeight:
                      FontWeight.w500,
                  color:
                      Color(0xFF667085),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(
          width: 4,
        ),

        // ------------------------------------------------------
        // PROFILE
        // ------------------------------------------------------

        ValueListenableBuilder<String?>(
          valueListenable:
              ProfileImageNotifier
                  .instance,

          builder:
              (
            context,
            imagePath,
            child,
          ) {
            return Container(
              width: 42,
              height: 42,

              decoration:
                  BoxDecoration(
                color:
                    HomeScreen.iconBg,

                shape:
                    BoxShape.circle,

                border:
                    Border.all(
                  color: HomeScreen
                      .primaryGreen
                      .withOpacity(
                    0.12,
                  ),
                ),

                image: imagePath !=
                            null &&
                        imagePath.isNotEmpty
                    ? DecorationImage(
                        image:
                            FileImage(
                          File(
                            imagePath,
                          ),
                        ),
                        fit:
                            BoxFit.cover,
                      )
                    : null,
              ),

              child:
                  imagePath == null ||
                          imagePath.isEmpty
                      ? const Icon(
                          Icons
                              .person_rounded,
                          size: 22,
                          color:
                              HomeScreen
                                  .darkGreen,
                        )
                      : null,
            );
          },
        ),
      ],
    );
  }

  // ==========================================================
  // ERROR BANNER
  // ==========================================================

  Widget _buildErrorBanner() {
    return Container(
      width: double.infinity,

      margin:
          const EdgeInsets.only(
        bottom: 12,
      ),

      padding:
          const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),

      decoration:
          BoxDecoration(
        color:
            const Color(0xFFFFF4F2),

        borderRadius:
            BorderRadius.circular(10),

        border:
            Border.all(
          color:
              const Color(0xFFF2C7C2),
        ),
      ),

      child: Row(
        children: [
          const Icon(
            Icons
                .cloud_off_outlined,
            size: 18,
            color:
                Color(0xFFB42318),
          ),

          const SizedBox(
            width: 9,
          ),

          Expanded(
            child: Text(
              _errorMessage ??
                  (isSinhala
                      ? 'දත්ත පූරණය කළ නොහැක'
                      : 'Could not load data'),

              style:
                  const TextStyle(
                fontSize: 9,
                color:
                    Color(0xFF8A2920),
              ),
            ),
          ),

          GestureDetector(
            onTap: () =>
                _loadHomeData(
              refresh: true,
            ),

            child: const Icon(
              Icons
                  .refresh_rounded,
              size: 18,
              color:
                  Color(0xFFB42318),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // WELCOME BANNER
  // ==========================================================

  Widget _buildWelcomeBanner() {
    return Container(
      width: double.infinity,
      height: 122,

      clipBehavior:
          Clip.antiAlias,

      decoration:
          BoxDecoration(
        borderRadius:
            BorderRadius.circular(
          14,
        ),

        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withOpacity(
              0.06,
            ),
            blurRadius: 10,
            offset:
                const Offset(0, 4),
          ),
        ],
      ),

      child: Stack(
        fit: StackFit.expand,

        children: [
          Image.asset(
            'assets/images/home.png',

            fit: BoxFit.cover,

            errorBuilder:
                (_, __, ___) {
              return Container(
                color:
                    HomeScreen
                        .darkGreen,
              );
            },
          ),

          Container(
            decoration:
                BoxDecoration(
              gradient:
                  LinearGradient(
                begin:
                    Alignment
                        .centerLeft,
                end:
                    Alignment
                        .centerRight,

                colors: [
                  Colors.black
                      .withOpacity(
                    0.55,
                  ),

                  Colors.black
                      .withOpacity(
                    0.20,
                  ),

                  Colors.transparent,
                ],
              ),
            ),
          ),

          Padding(
            padding:
                const EdgeInsets
                    .symmetric(
              horizontal: 17,
              vertical: 18,
            ),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              mainAxisAlignment:
                  MainAxisAlignment
                      .center,

              children: [
                Text(
                  isSinhala
                      ? 'නැවුම් දළු,'
                      : 'Fresh leaves,',

                  style:
                      const TextStyle(
                    fontSize: 17,
                    height: 1.1,
                    fontWeight:
                        FontWeight.w800,
                    color:
                        Colors.white,
                  ),
                ),

                const SizedBox(
                  height: 2,
                ),

                Text(
                  isSinhala
                      ? 'වඩා හොඳ අනාගතයක්.'
                      : 'Better future.',

                  style:
                      const TextStyle(
                    fontSize: 17,
                    height: 1.1,
                    fontWeight:
                        FontWeight.w800,
                    color:
                        Colors.white,
                  ),
                ),

                const SizedBox(
                  height: 8,
                ),

                Text(
                  isSinhala
                      ? 'ඔබගේ මහන්සියට ස්තුතියි!'
                      : 'Thank you for your hard work!',

                  style:
                      const TextStyle(
                    fontSize: 9,
                    fontWeight:
                        FontWeight.w400,
                    color:
                        Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // MONTHLY COLLECTION CARD
  // ==========================================================

  Widget _buildMonthlyCollectionCard() {
    final progress =
        _monthlyWeight <= 0
            ? 0.0
            : (_monthlyWeight / 1000)
                .clamp(
                0.0,
                1.0,
              );

    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.all(17),

      decoration:
          BoxDecoration(
        color:
            const Color(0xFFF4FAF5),

        borderRadius:
            BorderRadius.circular(
          18,
        ),

        border:
            Border.all(
          color:
              const Color(0xFFDCEBDD),
        ),
      ),

      child: Column(
        children: [
          // ----------------------------------------------------
          // TOTAL + EARNINGS
          // ----------------------------------------------------

          Row(
            crossAxisAlignment:
                CrossAxisAlignment
                    .start,

            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [
                    Text(
                      isSinhala
                          ? 'මුළු එකතුව'
                          : 'Total collection',

                      style:
                          const TextStyle(
                        fontSize: 9.5,
                        fontWeight:
                            FontWeight.w600,
                        color:
                            Color(0xFF66736C),
                      ),
                    ),

                    const SizedBox(
                      height: 4,
                    ),

                    Text(
                      _isLoading
                          ? '...'
                          : '${_monthlyWeight.toStringAsFixed(2)} kg',

                      style:
                          const TextStyle(
                        fontSize: 22,
                        height: 1,
                        fontWeight:
                            FontWeight.w800,
                        color:
                            HomeScreen
                                .darkGreen,
                      ),
                    ),
                  ],
                ),
              ),

              Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .end,

                children: [
                  Text(
                    isSinhala
                        ? 'ඇස්තමේන්තුගත ආදායම'
                        : 'Estimated earnings',

                    style:
                        const TextStyle(
                      fontSize: 9,
                      fontWeight:
                          FontWeight.w600,
                      color:
                          Color(0xFF66736C),
                    ),
                  ),

                  const SizedBox(
                    height: 4,
                  ),

                  Text(
                    _isLoading
                        ? '...'
                        : _money(
                            _monthlyEarnings,
                          ),

                    style:
                        const TextStyle(
                      fontSize: 13,
                      fontWeight:
                          FontWeight.w800,
                      color:
                          HomeScreen
                              .primaryGreen,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(
            height: 18,
          ),

          // ----------------------------------------------------
          // PROGRESS LABEL
          // ----------------------------------------------------

          Row(
            children: [
              Text(
                isSinhala
                    ? 'මාසික එකතුව'
                    : 'Monthly collection',

                style:
                    const TextStyle(
                  fontSize: 9,
                  fontWeight:
                      FontWeight.w600,
                  color:
                      Color(0xFF66736C),
                ),
              ),

              const Spacer(),

              Text(
                _isLoading
                    ? '...'
                    : '${_monthlyWeight.toStringAsFixed(0)} kg',

                style:
                    const TextStyle(
                  fontSize: 9,
                  fontWeight:
                      FontWeight.w800,
                  color:
                      HomeScreen
                          .darkGreen,
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 7,
          ),

          // ----------------------------------------------------
          // PROGRESS BAR
          // ----------------------------------------------------

          ClipRRect(
            borderRadius:
                BorderRadius.circular(
              10,
            ),

            child:
                LinearProgressIndicator(
              value: _isLoading
                  ? null
                  : progress,

              minHeight: 7,

              backgroundColor:
                  const Color(
                0xFFDCEBDF,
              ),

              valueColor:
                  const AlwaysStoppedAnimation<
                      Color>(
                HomeScreen
                    .primaryGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // ADVANCE REQUEST CARD
  // ==========================================================

  Widget _buildAdvanceRequestCard() {
    return Material(
      color: Colors.transparent,

      child: InkWell(
        onTap:
            _openAdvanceRequest,

        borderRadius:
            BorderRadius.circular(
          16,
        ),

        child: Ink(
          width: double.infinity,

          padding:
              const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 14,
          ),

          decoration:
              BoxDecoration(
            color: Colors.white,

            borderRadius:
                BorderRadius.circular(
              16,
            ),

            border:
                Border.all(
              color:
                  const Color(
                0xFFDCEBDD,
              ),
            ),

            boxShadow: [
              BoxShadow(
                color: Colors.black
                    .withOpacity(
                  0.025,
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
              // ------------------------------------------------
              // ICON
              // ------------------------------------------------

              Container(
                width: 43,
                height: 43,

                decoration:
                    BoxDecoration(
                  color:
                      const Color(
                    0xFFEBF5EE,
                  ),

                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),

                child: const Icon(
                  Icons
                      .account_balance_wallet_outlined,

                  size: 21,

                  color:
                      HomeScreen
                          .primaryGreen,
                ),
              ),

              const SizedBox(
                width: 12,
              ),

              // ------------------------------------------------
              // TEXT
              // ------------------------------------------------

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [
                    Text(
                      isSinhala
                          ? 'අත්තිකාරමක් ඉල්ලන්න'
                          : 'Request an Advance',

                      style:
                          const TextStyle(
                        fontSize: 12,
                        fontWeight:
                            FontWeight.w800,
                        color:
                            HomeScreen
                                .textDark,
                      ),
                    ),

                    const SizedBox(
                      height: 3,
                    ),

                    Text(
                      isSinhala
                          ? 'ඔබගේ ලබාගත හැකි ආදායමෙන් අත්තිකාරමක් ඉල්ලන්න.'
                          : 'Request an advance from your available earnings.',

                      maxLines: 2,

                      overflow:
                          TextOverflow
                              .ellipsis,

                      style:
                          const TextStyle(
                        fontSize: 9,
                        height: 1.35,
                        color:
                            Color(
                          0xFF667085,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(
                width: 8,
              ),

              // ------------------------------------------------
              // ARROW
              // ------------------------------------------------

              Container(
                width: 30,
                height: 30,

                decoration:
                    BoxDecoration(
                  color:
                      HomeScreen
                          .primaryGreen
                          .withOpacity(
                    0.08,
                  ),

                  shape:
                      BoxShape.circle,
                ),

                child: const Icon(
                  Icons
                      .arrow_forward_ios_rounded,

                  size: 13,

                  color:
                      HomeScreen
                          .primaryGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // THIS MONTH
  // ==========================================================

  Widget _buildThisMonthSection() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        Text(
          isSinhala
              ? 'මෙම මාසය'
              : 'This Month',

          style:
              const TextStyle(
            fontSize: 13,
            fontWeight:
                FontWeight.w800,
            color:
                HomeScreen
                    .textDark,
          ),
        ),

        const SizedBox(
          height: 10,
        ),

        Container(
          width: double.infinity,

          decoration:
              BoxDecoration(
            color: Colors.white,

            borderRadius:
                BorderRadius.circular(
              14,
            ),

            border:
                Border.all(
              color:
                  const Color(
                0xFFE7ECE9,
              ),
            ),
          ),

          child: Column(
            children: [
              // ------------------------------------------------
              // COLLECTION
              // ------------------------------------------------

              _buildSummaryRow(
                icon:
                    Icons.eco_outlined,

                label: isSinhala
                    ? 'එකතුව'
                    : 'Collection',

                value: _isLoading
                    ? '...'
                    : '${_monthlyWeight.toStringAsFixed(2)} kg',

                iconColor:
                    const Color(
                  0xFF1E7A3F,
                ),

                iconBackground:
                    const Color(
                  0xFFEBF5EE,
                ),
              ),

              _divider(),

              // ------------------------------------------------
              // ESTIMATED EARNINGS
              // ------------------------------------------------

              _buildSummaryRow(
                icon:
                    Icons
                        .payments_outlined,

                label: isSinhala
                    ? 'ඇස්තමේන්තුගත ආදායම'
                    : 'Estimated Earnings',

                value: _isLoading
                    ? '...'
                    : _money(
                        _monthlyEarnings,
                      ),

                iconColor:
                    const Color(
                  0xFF1E7A3F,
                ),

                iconBackground:
                    const Color(
                  0xFFEBF5EE,
                ),
              ),

              _divider(),

              // ------------------------------------------------
              // VERIFIED
              // ------------------------------------------------

              _buildSummaryRow(
                icon: Icons
                    .verified_outlined,

                label: isSinhala
                    ? 'තහවුරු කළ එකතු කිරීම්'
                    : 'Verified Collections',

                value: _isLoading
                    ? '...'
                    : '$_verifiedCount',

                iconColor:
                    const Color(
                  0xFF3974C8,
                ),

                iconBackground:
                    const Color(
                  0xFFEEF4FF,
                ),

                valueColor:
                    const Color(
                  0xFF2D62A8,
                ),
              ),

              _divider(),

              // ------------------------------------------------
              // PENDING
              // ------------------------------------------------

              _buildSummaryRow(
                icon: Icons
                    .schedule_rounded,

                label: isSinhala
                    ? 'තහවුරු කිරීමට නියමිත'
                    : 'Pending Verification',

                value: _isLoading
                    ? '...'
                    : '$_pendingCount',

                iconColor:
                    const Color(
                  0xFFE58A16,
                ),

                iconBackground:
                    const Color(
                  0xFFFFF4E5,
                ),

                valueColor:
                    const Color(
                  0xFFB56A0A,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(
          height: 8,
        ),

        Padding(
          padding:
              const EdgeInsets
                  .symmetric(
            horizontal: 3,
          ),

          child: Text(
            isSinhala
                ? 'ඇස්තමේන්තුගත ආදායම ඔබගේ තේ එකතු කිරීමේ වාර්තා මත ගණනය කර ඇත. ගෙවීම් ක්‍රියාවලිය මෙයට ඇතුළත් නොවේ.'
                : 'Estimated earnings are calculated from your collection records. Payment processing is not included.',

            style:
                const TextStyle(
              fontSize: 8.5,
              height: 1.35,
              color:
                  Color(0xFF7A827D),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // SUMMARY ROW
  // ==========================================================

  Widget _buildSummaryRow({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
    required Color iconBackground,

    Color valueColor =
        HomeScreen.darkGreen,
  }) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 12,
      ),

      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,

            decoration:
                BoxDecoration(
              color:
                  iconBackground,

              borderRadius:
                  BorderRadius.circular(
                9,
              ),
            ),

            child: Icon(
              icon,
              size: 16,
              color:
                  iconColor,
            ),
          ),

          const SizedBox(
            width: 11,
          ),

          Expanded(
            child: Text(
              label,

              style:
                  const TextStyle(
                fontSize: 11,
                fontWeight:
                    FontWeight.w600,
                color:
                    Color(0xFF475467),
              ),
            ),
          ),

          Text(
            value,

            textAlign:
                TextAlign.end,

            style:
                TextStyle(
              fontSize: 11,
              fontWeight:
                  FontWeight.w800,
              color:
                  valueColor,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // DIVIDER
  // ==========================================================

  Widget _divider() {
    return const Divider(
      height: 1,
      thickness: 1,
      indent: 13,
      endIndent: 13,
      color:
          Color(0xFFF0F2F1),
    );
  }
}