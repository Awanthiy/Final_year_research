import 'package:flutter/material.dart';

import '../../../core/services/farmer_service.dart';
import '../../../core/services/language_service.dart';

class PassbookScreen extends StatefulWidget {
  final VoidCallback? onCollectionTap;

  const PassbookScreen({
    super.key,
    this.onCollectionTap,
  });

  @override
  State<PassbookScreen> createState() => _PassbookScreenState();
}

class _PassbookScreenState extends State<PassbookScreen> {
  // =========================================================
  // COLORS
  // =========================================================

  static const Color primaryGreen = Color(0xFF0B6B2D);
  static const Color pageBg = Color(0xFFF7F9F7);
  static const Color textDark = Color(0xFF252B28);
  static const Color textGrey = Color(0xFF7C857F);
  static const Color borderColor = Color(0xFFE4E9E5);
  static const Color lightGreen = Color(0xFFEAF3EC);

  // =========================================================
  // STATE
  // =========================================================

  int _selectedTab = 0;

  List<_CollectionItem> _collections = [];

  bool _isLoading = true;

  String? _errorMessage;

  // =========================================================
  // LANGUAGE
  // =========================================================

  LanguageService get languageService => LanguageService.instance;

  bool get isSinhala => languageService.isSinhala;

  // =========================================================
  // INIT
  // =========================================================

  @override
  void initState() {
    super.initState();
    _loadCollections();
  }

  // =========================================================
  // LOAD COLLECTIONS
  // =========================================================

  Future<void> _loadCollections() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await FarmerService.getPassbook();

      if (!mounted) return;

      if (result['success'] != true) {
        setState(() {
          _isLoading = false;
          _errorMessage =
              result['message']?.toString() ??
              (isSinhala
                  ? 'එකතු කිරීම් පූරණය කිරීමට නොහැකි විය.'
                  : 'Failed to load collections.');
        });

        return;
      }

      final dynamic rawCollections = result['collections'];

      final List<dynamic> collectionData =
          rawCollections is List ? rawCollections : [];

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
        _errorMessage = isSinhala
            ? 'සේවාදායකයට සම්බන්ධ විය නොහැක.'
            : 'Could not connect to server.';
      });

      debugPrint(
        'Load farmer collections error: $error',
      );
    }
  }

  // =========================================================
  // FILTER COLLECTIONS
  // =========================================================

  List<_CollectionItem> get _visibleCollections {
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
      final DateTime startOfWeek = now.subtract(
        Duration(
          days: now.weekday - 1,
        ),
      );

      final DateTime weekStart = DateTime(
        startOfWeek.year,
        startOfWeek.month,
        startOfWeek.day,
      );

      final DateTime weekEnd = weekStart.add(
        const Duration(days: 7),
      );

      return _collections.where((item) {
        final date = DateTime(
          item.collectionDate.year,
          item.collectionDate.month,
          item.collectionDate.day,
        );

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
          strokeWidth: 2.5,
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
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(
          12,
          10,
          12,
          20,
        ),
        itemCount: _visibleCollections.length,
        separatorBuilder: (_, __) {
          return const SizedBox(height: 10);
        },
        itemBuilder: (context, index) {
          final item = _visibleCollections[index];

          return _CollectionCard(
            item: item,
            isSinhala: isSinhala,
            onTap: () {
              widget.onCollectionTap?.call();
            },
          );
        },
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
      color: primaryGreen,
      alignment: Alignment.center,
      child: Text(
        isSinhala ? 'මගේ ගනුදෙනු පොත' : 'My Passbook',
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: Colors.white,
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
            title: isSinhala ? 'සියල්ල' : 'All',
            index: 0,
          ),
          _buildTab(
            title: isSinhala ? 'මෙම සතිය' : 'This Week',
            index: 1,
          ),
          _buildTab(
            title: isSinhala ? 'මෙම මාසය' : 'This Month',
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
    final bool isSelected = _selectedTab == index;

    return Expanded(
      child: InkWell(
        onTap: () {
          if (_selectedTab == index) return;

          setState(() {
            _selectedTab = index;
          });
        },
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 11,
              ),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: isSelected
                      ? primaryGreen
                      : textGrey,
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(
                milliseconds: 180,
              ),
              height: 2,
              color: isSelected
                  ? primaryGreen
                  : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // ERROR STATE
  // =========================================================

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFFDECEC),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 34,
                color: Color(0xFFD92D20),
              ),
            ),

            const SizedBox(height: 12),

            Text(
              isSinhala
                  ? 'එකතු කිරීම් පූරණය කළ නොහැක'
                  : 'Unable to load collections',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: textDark,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              _errorMessage ??
                  (isSinhala
                      ? 'යම් දෝෂයක් සිදුවී ඇත. කරුණාකර නැවත උත්සාහ කරන්න.'
                      : 'Something went wrong. Please try again.'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10.5,
                color: textGrey,
              ),
            ),

            const SizedBox(height: 14),

            ElevatedButton.icon(
              onPressed: _loadCollections,
              icon: const Icon(
                Icons.refresh_rounded,
                size: 16,
              ),
              label: Text(
                isSinhala ? 'නැවත උත්සාහ කරන්න' : 'Retry',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 9,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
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
    String message;

    if (_selectedTab == 0) {
      message = isSinhala
          ? 'එකතු කිරීම් හමු නොවීය'
          : 'No collections found';
    } else if (_selectedTab == 1) {
      message = isSinhala
          ? 'මෙම සතියේ එකතු කිරීම් හමු නොවීය'
          : 'No collections found this week';
    } else {
      message = isSinhala
          ? 'මෙම මාසයේ එකතු කිරීම් හමු නොවීය'
          : 'No collections found this month';
    }

    return RefreshIndicator(
      color: primaryGreen,
      onRefresh: _loadCollections,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(
          12,
          30,
          12,
          18,
        ),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 30,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: borderColor,
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: lightGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    size: 32,
                    color: primaryGreen,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF424A45),
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  isSinhala
                      ? 'ඔබගේ එකතු කිරීමේ වාර්තා මෙහි දිස්වනු ඇත.'
                      : 'Your collection records will appear here.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 9.5,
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
}

// ============================================================
// COLLECTION CARD
// ============================================================

class _CollectionCard extends StatelessWidget {
  static const Color primaryGreen = Color(0xFF0B6B2D);

  static const Color borderColor = Color(0xFFE4E9E5);

  static const Color lightGreen = Color(0xFFEAF3EC);

  final _CollectionItem item;
  final bool isSinhala;
  final VoidCallback? onTap;

  const _CollectionCard({
    required this.item,
    required this.isSinhala,
    this.onTap,
  });

  // =========================================================
  // STATUS BACKGROUND
  // =========================================================

  Color _statusBackground(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
        return const Color(0xFFDDEEDF);

      case 'rejected':
        return const Color(0xFFF8E1E1);

      default:
        return const Color(0xFFFFF0D6);
    }
  }

  // =========================================================
  // STATUS COLOR
  // =========================================================

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
        return primaryGreen;

      case 'rejected':
        return Colors.red;

      default:
        return const Color(0xFF9A6A00);
    }
  }

  // =========================================================
  // STATUS TEXT
  // =========================================================

  String _statusText(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
        return isSinhala
            ? 'තහවුරු කර ඇත'
            : 'Verified';

      case 'rejected':
        return isSinhala
            ? 'ප්‍රතික්ෂේප කර ඇත'
            : 'Rejected';

      default:
        return isSinhala
            ? 'අපේක්ෂිතයි'
            : 'Pending';
    }
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    final String statusText =
        _statusText(item.status);

    final Color statusBackground =
        _statusBackground(item.status);

    final Color statusColor =
        _statusColor(item.status);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: borderColor,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.025),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // =================================================
              // CARD HEADER
              // =================================================

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: const BoxDecoration(
                  color: lightGreen,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(10),
                  ),
                ),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    // DATE
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 13,
                          color: primaryGreen,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${item.day} ${item.month} ${item.year}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: primaryGreen,
                          ),
                        ),
                      ],
                    ),

                    // STATUS
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: statusBackground,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // =================================================
              // CARD BODY
              // =================================================

              Padding(
                padding: const EdgeInsets.fromLTRB(
                  14,
                  10,
                  14,
                  12,
                ),
                child: Column(
                  children: [
                    _RecordRow(
                      label: isSinhala
                          ? 'මුළු බර'
                          : 'Gross Weight',
                      value: item.grossAmount,
                    ),

                    _RecordRow(
                      label: isSinhala
                          ? 'අඩු කිරීම්'
                          : 'Deductions',
                      value: item.deductions,
                    ),

                    _RecordRow(
                      label: isSinhala
                          ? 'ශුද්ධ බර'
                          : 'Net Weight',
                      value: item.weight,
                    ),

                    _RecordRow(
                      label: isSinhala
                          ? 'කිලෝවකට මිල'
                          : 'Rate',
                      value: item.rate,
                    ),

                    const SizedBox(height: 2),

                    Container(
                      height: 1,
                      color: const Color(0xFFF0F2F0),
                    ),

                    const SizedBox(height: 2),

                    _RecordRow(
                      label: isSinhala
                          ? 'මුදල'
                          : 'Amount',
                      value: item.earnings,
                      highlight: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// RECORD ROW
// ============================================================

class _RecordRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _RecordRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 3,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 9.5,
                color: Color(0xFF424A45),
              ),
            ),
          ),

          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: highlight
                    ? const Color(0xFF0B6B2D)
                    : const Color(0xFF303834),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// COLLECTION MODEL
// ============================================================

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

      day: parsedDate.day.toString(),

      month: _monthName(
        parsedDate.month,
      ),

      year: parsedDate.year.toString(),

      dayName: _dayName(
        parsedDate.weekday,
      ),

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
          '${grossWeight.toStringAsFixed(2)} kg',

      deductions:
          '${totalDeduction.toStringAsFixed(2)} kg',

      earnings:
          'LKR ${estimatedValue.toStringAsFixed(2)}',

      status: _formatStatus(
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

    switch (status.toLowerCase()) {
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

    if (month < 1 || month > 12) {
      return '';
    }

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

    if (weekday < 1 || weekday > 7) {
      return '';
    }

    return days[weekday - 1];
  }
}
