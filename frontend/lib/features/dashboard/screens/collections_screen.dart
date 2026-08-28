import 'package:flutter/material.dart';

import 'collection_details_screen.dart';
import '../../../core/services/farmer_service.dart';

class CollectionsScreen extends StatefulWidget {
  const CollectionsScreen({super.key});

  @override
  State<CollectionsScreen> createState() =>
      _CollectionsScreenState();
}

class _CollectionsScreenState extends State<CollectionsScreen> {
  // =========================================================
  // COLORS
  // =========================================================

  static const Color primaryGreen =
      Color(0xFF1B6237);

  static const Color pageBg =
      Color(0xFFF7F9F7);

  static const Color textDark =
      Color(0xFF252B28);

  static const Color textGrey =
      Color(0xFF7C857F);

  static const Color borderColor =
      Color(0xFFE7ECE8);

  // =========================================================
  // STATE
  // =========================================================

  int _selectedTab = 0;

  List<_CollectionItem> _collections = [];

  bool _isLoading = true;

  String? _errorMessage;

  // =========================================================
  // INIT
  // =========================================================

  @override
  void initState() {
    super.initState();

    _loadCollections();
  }

  // =========================================================
  // LOAD COLLECTIONS FROM BACKEND
  // =========================================================

  Future<void> _loadCollections() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result =
          await FarmerService.getPassbook();

      if (!mounted) return;

      if (result['success'] != true) {
        setState(() {
          _isLoading = false;
          _errorMessage =
              result['message']?.toString() ??
                  'Failed to load collections.';
        });

        return;
      }

      final dynamic rawCollections =
          result['collections'];

      final List<dynamic> collectionData =
          rawCollections is List
              ? rawCollections
              : [];

      final List<_CollectionItem> records =
          collectionData.map((item) {
        return _CollectionItem.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        _collections = records;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage =
            'Could not connect to server.';
      });

      debugPrint(
        'Load farmer collections error: $error',
      );
    }
  }

  // =========================================================
  // FILTER COLLECTIONS
  // =========================================================

  List<_CollectionItem>
      get _visibleCollections {
    final now = DateTime.now();

    // -------------------------------------------------------
    // ALL
    // -------------------------------------------------------

    if (_selectedTab == 0) {
      return _collections;
    }

    // -------------------------------------------------------
    // THIS WEEK
    // -------------------------------------------------------

    if (_selectedTab == 1) {
      final DateTime startOfWeek =
          now.subtract(
        Duration(
          days: now.weekday - 1,
        ),
      );

      final DateTime weekStart = DateTime(
        startOfWeek.year,
        startOfWeek.month,
        startOfWeek.day,
      );

      final DateTime weekEnd =
          weekStart.add(
        const Duration(days: 7),
      );

      return _collections.where((item) {
        final date = item.collectionDate;

        return !date.isBefore(weekStart) &&
            date.isBefore(weekEnd);
      }).toList();
    }

    // -------------------------------------------------------
    // THIS MONTH
    // -------------------------------------------------------

    if (_selectedTab == 2) {
      return _collections.where((item) {
        final date = item.collectionDate;

        return date.year == now.year &&
            date.month == now.month;
      }).toList();
    }

    return _collections;
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,

      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            _buildTabs(),

            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // BODY
  // =========================================================

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: primaryGreen,
        ),
      );
    }

    if (_errorMessage != null) {
      return _buildErrorState();
    }

    if (_visibleCollections.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      color: primaryGreen,

      onRefresh: _loadCollections,

      child: ListView.separated(
        physics:
            const AlwaysScrollableScrollPhysics(
          parent:
              BouncingScrollPhysics(),
        ),

        padding:
            const EdgeInsets.fromLTRB(
          12,
          10,
          12,
          18,
        ),

        itemCount:
            _visibleCollections.length,

        separatorBuilder: (_, __) =>
            const SizedBox(height: 8),

        itemBuilder:
            (context, index) {
          final item =
              _visibleCollections[index];

          return _CollectionCard(
            item: item,

            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      CollectionDetailsScreen(
                    day: item.day,
                    month: item.month,
                    year: item.year,
                    dayName:
                        item.dayName,
                    collectionCenter:
                        item.collectionCenter,
                    collector:
                        item.collector,
                    weight:
                        item.weight,
                    rate:
                        item.rate,
                    grossAmount:
                        item.grossAmount,
                    deductions:
                        item.deductions,
                    earnings:
                        item.earnings,
                    status:
                        item.status,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // =========================================================
  // ERROR STATE
  // =========================================================

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(24),
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: Color(0xFFD92D20),
            ),

            const SizedBox(height: 10),

            Text(
              _errorMessage ??
                  'Unable to load collections.',
              textAlign:
                  TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: textGrey,
              ),
            ),

            const SizedBox(height: 12),

            ElevatedButton(
              onPressed:
                  _loadCollections,

              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    primaryGreen,
                foregroundColor:
                    Colors.white,
                elevation: 0,
              ),

              child: const Text(
                'Retry',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // EMPTY STATE
  // =========================================================

  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: primaryGreen,

      onRefresh:
          _loadCollections,

      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),

        children: const [
          SizedBox(height: 180),

          Icon(
            Icons.inbox_outlined,
            size: 38,
            color: Color(0xFF98A2B3),
          ),

          SizedBox(height: 8),

          Center(
            child: Text(
              'No collections found',
              style: TextStyle(
                fontSize: 11,
                fontWeight:
                    FontWeight.w600,
                color: textGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader() {
    return Container(
      height: 54,
      width: double.infinity,
      color: Colors.white,
      alignment: Alignment.center,

      child: const Text(
        'My Collections',

        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: textDark,
        ),
      ),
    );
  }

  // =========================================================
  // TABS
  // =========================================================

  Widget _buildTabs() {
    return Container(
      color: Colors.white,

      child: Row(
        children: [
          _buildTab(
            title: 'All',
            index: 0,
          ),

          _buildTab(
            title: 'This Week',
            index: 1,
          ),

          _buildTab(
            title: 'This Month',
            index: 2,
          ),
        ],
      ),
    );
  }

  // =========================================================
  // TAB
  // =========================================================

  Widget _buildTab({
    required String title,
    required int index,
  }) {
    final bool isSelected =
        _selectedTab == index;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
        },

        child: Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(
                vertical: 11,
              ),

              child: Text(
                title,

                style: TextStyle(
                  fontSize: 10,

                  fontWeight:
                      isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,

                  color:
                      isSelected
                          ? primaryGreen
                          : textGrey,
                ),
              ),
            ),

            AnimatedContainer(
              duration:
                  const Duration(
                milliseconds: 180,
              ),

              height: 2,

              color:
                  isSelected
                      ? primaryGreen
                      : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================
// COLLECTION CARD
// =========================================================

class _CollectionCard
    extends StatelessWidget {
  static const Color primaryGreen =
      Color(0xFF1B6237);

  static const Color borderColor =
      Color(0xFFE7ECE8);

  final _CollectionItem item;

  final VoidCallback onTap;

  const _CollectionCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,

      child: InkWell(
        onTap: onTap,

        borderRadius:
            BorderRadius.circular(10),

        child: Ink(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 11,
          ),

          decoration:
              BoxDecoration(
            color: Colors.white,

            borderRadius:
                BorderRadius.circular(10),

            border: Border.all(
              color: borderColor,
            ),

            boxShadow: [
              BoxShadow(
                color: Colors.black
                    .withOpacity(0.02),

                blurRadius: 5,

                offset:
                    const Offset(0, 2),
              ),
            ],
          ),

          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.center,

            children: [
              // =================================================
              // DATE
              // =================================================

              SizedBox(
                width: 42,

                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,

                  children: [
                    Text(
                      item.day,

                      style:
                          const TextStyle(
                        fontSize: 16,
                        fontWeight:
                            FontWeight.w800,
                        color:
                            Color(
                          0xFF252B28,
                        ),
                      ),
                    ),

                    Text(
                      item.month,

                      style:
                          const TextStyle(
                        fontSize: 8.5,
                        fontWeight:
                            FontWeight.w600,
                        color:
                            Color(
                          0xFF555E58,
                        ),
                      ),
                    ),

                    Text(
                      item.year,

                      style:
                          const TextStyle(
                        fontSize: 7.5,
                        color:
                            Color(
                          0xFF89918C,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(
                width: 9,
              ),

              // =================================================
              // DIVIDER
              // =================================================

              Container(
                width: 1,
                height: 48,

                color:
                    const Color(
                  0xFFEDF0ED,
                ),
              ),

              const SizedBox(
                width: 10,
              ),

              // =================================================
              // WEIGHT + RATE + STATUS
              // =================================================

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Row(
                      children: [
                        Expanded(
                          child:
                              _SmallDataBlock(
                            label:
                                'Weight',
                            value:
                                item.weight,
                          ),
                        ),

                        const SizedBox(
                          width: 8,
                        ),

                        Expanded(
                          child:
                              _SmallDataBlock(
                            label:
                                'Rate',
                            value:
                                item.rate,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 7,
                    ),

                    Row(
                      children: [
                        Icon(
                          _statusIcon(
                            item.status,
                          ),

                          size: 12,

                          color:
                              _statusColor(
                            item.status,
                          ),
                        ),

                        const SizedBox(
                          width: 4,
                        ),

                        Text(
                          item.status,

                          style:
                              TextStyle(
                            fontSize: 8.5,

                            fontWeight:
                                FontWeight.w600,

                            color:
                                _statusColor(
                              item.status,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(
                width: 8,
              ),

              // =================================================
              // EARNINGS
              // =================================================

              Column(
                crossAxisAlignment:
                    CrossAxisAlignment.end,

                mainAxisSize:
                    MainAxisSize.min,

                children: [
                  const Text(
                    'Earnings',

                    style: TextStyle(
                      fontSize: 7.5,
                      color:
                          Color(
                        0xFF98A2B3,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 3,
                  ),

                  Text(
                    item.earnings,

                    style:
                        const TextStyle(
                      fontSize: 9.5,
                      fontWeight:
                          FontWeight.w800,
                      color:
                          primaryGreen,
                    ),
                  ),
                ],
              ),

              const SizedBox(
                width: 4,
              ),

              // =================================================
              // ARROW
              // =================================================

              const Icon(
                Icons
                    .chevron_right_rounded,

                size: 18,

                color:
                    Color(0xFF9AA29D),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // STATUS COLOR
  // =========================================================

  static Color _statusColor(
    String status,
  ) {
    switch (
        status.toLowerCase()) {
      case 'verified':
        return primaryGreen;

      case 'rejected':
        return const Color(
          0xFFD92D20,
        );

      default:
        return const Color(
          0xFFD97706,
        );
    }
  }

  // =========================================================
  // STATUS ICON
  // =========================================================

  static IconData _statusIcon(
    String status,
  ) {
    switch (
        status.toLowerCase()) {
      case 'verified':
        return Icons
            .check_circle_outline_rounded;

      case 'rejected':
        return Icons
            .cancel_outlined;

      default:
        return Icons
            .schedule_rounded;
    }
  }
}

// =========================================================
// SMALL DATA BLOCK
// =========================================================

class _SmallDataBlock
    extends StatelessWidget {
  final String label;
  final String value;

  const _SmallDataBlock({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        Text(
          label,

          style:
              const TextStyle(
            fontSize: 7.5,
            color:
                Color(0xFF98A2B3),
          ),
        ),

        const SizedBox(
          height: 2,
        ),

        FittedBox(
          fit:
              BoxFit.scaleDown,

          alignment:
              Alignment.centerLeft,

          child: Text(
            value,

            style:
                const TextStyle(
              fontSize: 9.5,
              fontWeight:
                  FontWeight.w700,
              color:
                  Color(0xFF303834),
            ),
          ),
        ),
      ],
    );
  }
}

// =========================================================
// COLLECTION MODEL
// =========================================================

class _CollectionItem {
  final DateTime collectionDate;

  final String day;
  final String month;
  final String year;
  final String dayName;

  final String collectionCenter;
  final String collector;

  final String weight;
  final String rate;

  final String grossAmount;
  final String deductions;
  final String earnings;

  final String status;

  const _CollectionItem({
    required this.collectionDate,
    required this.day,
    required this.month,
    required this.year,
    required this.dayName,
    required this.collectionCenter,
    required this.collector,
    required this.weight,
    required this.rate,
    required this.grossAmount,
    required this.deductions,
    required this.earnings,
    required this.status,
  });

  // =========================================================
  // JSON → MODEL
  // =========================================================

  factory _CollectionItem.fromJson(
    Map<String, dynamic> json,
  ) {
    final DateTime parsedDate =
        _parseDate(
      json['collection_date'],
    );

    final double netWeight =
        _toDouble(
      json['net_weight'],
    );

    final double rate =
        _toDouble(
      json['rate'],
    );

    final double estimatedValue =
        _toDouble(
      json['estimated_value'],
    );

    final double grossWeight =
        _toDouble(
      json['gross_weight'],
    );

    final double totalDeduction =
        _toDouble(
      json['total_deduction'],
    );

    return _CollectionItem(
      collectionDate: parsedDate,

      day:
          parsedDate.day.toString(),

      month:
          _monthName(
        parsedDate.month,
      ),

      year:
          parsedDate.year.toString(),

      dayName:
          _dayName(
        parsedDate.weekday,
      ),

      // -------------------------------------------------------
      // Backend currently returns no collection_center
      // or collector_name in passbook query.
      // -------------------------------------------------------

      collectionCenter:
          json['collection_center']
                  ?.toString() ??
              'Collection Center',

      collector:
          json['collector_name']
                  ?.toString() ??
              'Collector',

      weight:
          '${netWeight.toStringAsFixed(2)} kg',

      rate:
          'LKR ${rate.toStringAsFixed(2)}/kg',

      grossAmount:
          'LKR ${grossWeight.toStringAsFixed(2)}',

      deductions:
          'LKR ${totalDeduction.toStringAsFixed(2)}',

      earnings:
          'LKR ${estimatedValue.toStringAsFixed(2)}',

      status:
          _formatStatus(
        json['status'],
      ),
    );
  }

  // =========================================================
  // DATE PARSER
  // =========================================================

  static DateTime _parseDate(
    dynamic value,
  ) {
    if (value == null) {
      return DateTime.now();
    }

    try {
      return DateTime.parse(
        value.toString(),
      );
    } catch (_) {
      return DateTime.now();
    }
  }

  // =========================================================
  // DOUBLE
  // =========================================================

  static double _toDouble(
    dynamic value,
  ) {
    if (value == null) {
      return 0.0;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value.toString(),
        ) ??
        0.0;
  }

  // =========================================================
  // STATUS
  // =========================================================

  static String _formatStatus(
    dynamic value,
  ) {
    final String status =
        value?.toString() ??
            'pending';

    switch (
        status.toLowerCase()) {
      case 'verified':
        return 'Verified';

      case 'rejected':
        return 'Rejected';

      case 'pending':
        return 'Pending';

      default:
        return status;
    }
  }

  // =========================================================
  // MONTH
  // =========================================================

  static String _monthName(
    int month,
  ) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return months[month - 1];
  }

  // =========================================================
  // DAY NAME
  // =========================================================

  static String _dayName(
    int weekday,
  ) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    return days[weekday - 1];
  }
}