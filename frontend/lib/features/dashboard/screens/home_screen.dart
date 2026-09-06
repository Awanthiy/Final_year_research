import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/services/farmer_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/profile_image_notifier.dart';
import '../../../core/services/farmer_notification_service.dart';
import 'notification_screen.dart';
import 'advance_request_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const Color primaryGreen =
      Color(0xFF1E7A3F);

  static const Color darkGreen =
      Color(0xFF0C5E33);

  static const Color iconBg =
      Color(0xFFEBF5EE);

  static const Color pageBg =
      Color(0xFFF7F9F7);

  static const Color textDark =
      Color(0xFF18211D);

  @override
  State<HomeScreen> createState() =>
      _HomeScreenState();
}

class _HomeScreenState
    extends State<HomeScreen> {

  String _farmerName = '';
  String _farmerId = '';

  bool _isLoading = true;
  bool _isRefreshing = false;

  bool _hasUnreadNotifications = false;

  String? _errorMessage;

  double _todayWeight = 0;
  double _todayEarnings = 0;

  double _monthlyWeight = 0;
  double _monthlyEarnings = 0;

  int _verifiedCount = 0;
  int _pendingCount = 0;

  @override
  void initState() {
    super.initState();

    _loadHomeData();

    _loadUnreadNotificationStatus();

    if (!ProfileImageNotifier
        .instance
        .hasLoaded) {
      ProfileImageNotifier
          .instance
          .load();
    }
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
      final farmer =
          await StorageService.getFarmer();

      final collectionResult =
          await FarmerService.getCollections();

      final earningsResult =
          await FarmerService.getEarnings();

      if (!mounted) return;

      final farmerName =
          farmer?['full_name']
                  ?.toString() ??
              'Farmer';

      final farmerId =
          farmer?['farmer_id']
                  ?.toString() ??
              '---';

      final collections =
          collectionResult['success'] == true
              ? List<dynamic>.from(
                  collectionResult[
                          'collections'] ??
                      [],
                )
              : <dynamic>[];

      final summary =
          earningsResult['success'] == true
              ? Map<String, dynamic>.from(
                  earningsResult[
                          'summary'] ??
                      {},
                )
              : <String, dynamic>{};

      final calculated =
          _calculateHomeData(
        collections,
        summary,
      );

      if (collectionResult['success'] !=
              true &&
          earningsResult['success'] !=
              true) {
        setState(() {
          _isLoading = false;
          _isRefreshing = false;

          _errorMessage =
              collectionResult[
                      'message'] ??
                  earningsResult[
                      'message'] ??
                  'Could not load dashboard data';
        });

        return;
      }

      setState(() {
        _farmerName = farmerName;
        _farmerId = farmerId;

        _todayWeight =
            calculated[
                    'todayWeight'] ??
                0;

        _todayEarnings =
            calculated[
                    'todayEarnings'] ??
                0;

        _monthlyWeight =
            calculated[
                    'monthlyWeight'] ??
                0;

        _monthlyEarnings =
            calculated[
                    'monthlyEarnings'] ??
                0;

        _verifiedCount =
            calculated[
                    'verifiedCount'] ??
                0;

        _pendingCount =
            calculated[
                    'pendingCount'] ??
                0;

        _isLoading = false;
        _isRefreshing = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _isRefreshing = false;

        _errorMessage =
            'Could not load dashboard data';
      });
    }
  }

  // ==========================================================
  // LOAD UNREAD NOTIFICATION STATUS
  // ==========================================================

  Future<void>
      _loadUnreadNotificationStatus() async {
    try {
      final token =
          await StorageService.getToken();

      if (token == null ||
          token.trim().isEmpty) {
        if (!mounted) return;

        setState(() {
          _hasUnreadNotifications =
              false;
        });

        return;
      }

      final service =
          FarmerNotificationService(
        baseUrl:
            'http://localhost:5000/api',
        token: token.trim(),
      );

      final notifications =
          await service.getNotifications();

      final hasUnread =
          notifications.any(
        (notification) {
          final value =
              notification['is_read'];

          if (value is bool) {
            return !value;
          }

          if (value is int) {
            return value == 0;
          }

          if (value is String) {
            return value == '0' ||
                value.toLowerCase() ==
                    'false';
          }

          return false;
        },
      );

      if (!mounted) return;

      setState(() {
        _hasUnreadNotifications =
            hasUnread;
      });

      print(
        'HOME UNREAD NOTIFICATIONS: '
        '$hasUnread',
      );
    } catch (e) {
      print(
        'UNREAD NOTIFICATION CHECK ERROR: '
        '$e',
      );
    }
  }

  // ==========================================================
  // CALCULATE HOME DATA
  // ==========================================================

  Map<String, dynamic>
      _calculateHomeData(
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

    final summaryWeight =
        _number(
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

    final summaryEarnings =
        _number(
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

    for (final raw
        in collections) {
      if (raw is! Map) continue;

      final collection =
          Map<String, dynamic>.from(
        raw,
      );

      final dateValue =
          collection[
              'collection_date'];

      final date =
          _parseDate(dateValue);

      final netWeight =
          _number(
        collection[
            'net_weight'],
      );

      final estimatedValue =
          _number(
        collection[
            'estimated_value'],
      );

      final status =
          collection['status']
                  ?.toString()
                  .toLowerCase() ??
              'pending';

      if (status == 'verified') {
        verifiedCount++;
      } else if (status == 'pending') {
        pendingCount++;
      }

      if (date != null &&
          date.year == now.year &&
          date.month == now.month) {
        monthlyWeight +=
            netWeight;

        monthlyEarnings +=
            estimatedValue;
      }

      if (date != null &&
          date.year == now.year &&
          date.month == now.month &&
          date.day == now.day) {
        todayWeight +=
            netWeight;

        todayEarnings +=
            estimatedValue;
      }
    }

    if (monthlyWeight == 0 &&
        summaryWeight > 0) {
      monthlyWeight =
          summaryWeight;
    }

    if (monthlyEarnings == 0 &&
        summaryEarnings > 0) {
      monthlyEarnings =
          summaryEarnings;
    }

    return {
      'todayWeight':
          todayWeight,
      'todayEarnings':
          todayEarnings,
      'monthlyWeight':
          monthlyWeight,
      'monthlyEarnings':
          monthlyEarnings,
      'verifiedCount':
          verifiedCount,
      'pendingCount':
          pendingCount,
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

  DateTime? _parseDate(
    dynamic value,
  ) {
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
    return 'LKR '
        '${_number(value).toStringAsFixed(2)}';
  }

  // ==========================================================
  // GREETING
  // ==========================================================

  String _greeting() {
    final hour =
        DateTime.now().hour;

    if (hour < 12) {
      return 'Good morning,';
    }

    if (hour < 17) {
      return 'Good afternoon,';
    }

    return 'Good evening,';
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          HomeScreen.pageBg,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color:
              HomeScreen.primaryGreen,
          onRefresh: () async {
            await _loadHomeData(
              refresh: true,
            );

            await _loadUnreadNotificationStatus();
          },
          child:
              SingleChildScrollView(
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

                if (_errorMessage !=
                    null)
                  _buildErrorBanner(),

                _buildWelcomeBanner(),

                const SizedBox(
                  height: 14,
                ),

                _buildTodayCollection(),

                const SizedBox(
                  height: 14,
                ),

                _buildNeedAdvanceButton(),

                const SizedBox(
                  height: 20,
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
                      HomeScreen
                          .primaryGreen,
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
                'Farmer ID: '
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

        // ======================================================
        // NOTIFICATION BELL
        // ======================================================

        IconButton(
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const NotificationScreen(),
              ),
            );

            // --------------------------------------------------
            // User returned from NotificationScreen.
            // Reload unread status.
            // --------------------------------------------------

            await _loadUnreadNotificationStatus();
          },
          splashRadius: 22,
          icon: Stack(
            clipBehavior:
                Clip.none,
            children: [
              const Icon(
                Icons
                    .notifications_none_rounded,
                size: 23,
                color:
                    HomeScreen.textDark,
              ),

              // ------------------------------------------------
              // RED DOT ONLY WHEN UNREAD EXISTS
              // ------------------------------------------------

              if (_hasUnreadNotifications)
                Positioned(
                  right: 1,
                  top: 0,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration:
                        const BoxDecoration(
                      color:
                          Color(0xFFE05252),
                      shape:
                          BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(
          width: 4,
        ),

        // ======================================================
        // PROFILE
        // ======================================================

        ValueListenableBuilder<String?>(
          valueListenable:
              ProfileImageNotifier
                  .instance,
          builder: (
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
                  color:
                      HomeScreen
                          .primaryGreen
                          .withOpacity(
                    0.12,
                  ),
                ),
                image:
                    imagePath != null &&
                            imagePath
                                .isNotEmpty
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
                  'Could not load data',
              style:
                  const TextStyle(
                fontSize: 9,
                color:
                    Color(0xFF8A2920),
              ),
            ),
          ),

          GestureDetector(
            onTap: () async {
              await _loadHomeData(
                refresh: true,
              );

              await _loadUnreadNotificationStatus();
            },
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

          const Padding(
            padding:
                EdgeInsets.symmetric(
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
                  'Fresh leaves,',
                  style:
                      TextStyle(
                    fontSize: 17,
                    height: 1.1,
                    fontWeight:
                        FontWeight.w800,
                    color:
                        Colors.white,
                  ),
                ),

                SizedBox(
                  height: 2,
                ),

                Text(
                  'Better future.',
                  style:
                      TextStyle(
                    fontSize: 17,
                    height: 1.1,
                    fontWeight:
                        FontWeight.w800,
                    color:
                        Colors.white,
                  ),
                ),

                SizedBox(
                  height: 8,
                ),

                Text(
                  'Thank you for your hard work!',
                  style:
                      TextStyle(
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
  // MONTHLY COLLECTION
  // ==========================================================

  Widget _buildTodayCollection() {
    return Container(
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
          14,
        ),
        border:
            Border.all(
          color:
              const Color(0xFFE7ECE9),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withOpacity(
              0.025,
            ),
            blurRadius: 8,
            offset:
                const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Collection',
            style:
                TextStyle(
              fontSize: 10,
              fontWeight:
                  FontWeight.w600,
              color:
                  Color(0xFF667085),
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
              fontSize: 20,
              height: 1,
              fontWeight:
                  FontWeight.w800,
              color:
                  HomeScreen.textDark,
            ),
          ),

          const SizedBox(
            height: 7,
          ),

          Text(
            _isLoading
                ? '...'
                : _monthlyEarnings > 0
                    ? _money(
                        _monthlyEarnings,
                      )
                    : 'No collection this month',
            style:
                const TextStyle(
              fontSize: 11,
              fontWeight:
                  FontWeight.w700,
              color:
                  HomeScreen
                      .primaryGreen,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // NEED ADVANCE
  // ==========================================================

  Widget _buildNeedAdvanceButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const AdvanceRequestScreen(),
            ),
          );
        },
        style:
            ElevatedButton.styleFrom(
          backgroundColor:
              HomeScreen.primaryGreen,
          foregroundColor:
              Colors.white,
          elevation: 0,
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
              13,
            ),
          ),
          padding:
              const EdgeInsets.symmetric(
            horizontal: 16,
          ),
        ),
        child: const Text(
          'Need an Advance?',
          style:
              TextStyle(
            fontSize: 12,
            fontWeight:
                FontWeight.w800,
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
        const Text(
          'This Month',
          style:
              TextStyle(
            fontSize: 13,
            fontWeight:
                FontWeight.w800,
            color:
                HomeScreen.textDark,
          ),
        ),

        const SizedBox(
          height: 10,
        ),

        Container(
          width: double.infinity,
          decoration:
              BoxDecoration(
            color:
                Colors.white,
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
              _buildSummaryRow(
                icon:
                    Icons.eco_outlined,
                label:
                    'Collection',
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

              _buildSummaryRow(
                icon:
                    Icons
                        .payments_outlined,
                label:
                    'Estimated Earnings',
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

              _buildSummaryRow(
                icon:
                    Icons
                        .verified_outlined,
                label:
                    'Verified Collections',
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

              _buildSummaryRow(
                icon:
                    Icons
                        .schedule_rounded,
                label:
                    'Pending Verification',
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

        const Padding(
          padding:
              EdgeInsets.symmetric(
            horizontal: 3,
          ),
          child: Text(
            'Estimated earnings are calculated from your collection records. Payment processing is not included.',
            style:
                TextStyle(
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