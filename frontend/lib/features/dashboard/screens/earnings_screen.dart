import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/services/farmer_service.dart';
import 'earnings_details_screen.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  static const Color primaryGreen = Color(0xFF1B6237);
  static const Color darkGreen = Color(0xFF0D5A33);
  static const Color pageBg = Color(0xFFF7F9F7);
  static const Color lightGreen = Color(0xFFEAF3EC);
  static const Color borderColor = Color(0xFFE4E9E5);

  int _selectedTab = 0;

  bool _isLoading = true;
  String? _errorMessage;

  Map<String, dynamic> _summary = {};
  List<dynamic> _collections = [];

  /// Monthly earnings used by the line chart.
  List<_MonthlyEarning> _monthlyEarnings = [];

  @override
  void initState() {
    super.initState();
    _loadEarnings();
  }

  // ==========================================================
  // LOAD
  // ==========================================================

  Future<void> _loadEarnings() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await FarmerService.getEarnings();

    if (!mounted) return;

    if (result['success'] == true) {
      final rawSummary = result['summary'];
      final rawCollections = result['collections'];

      final summary = rawSummary is Map
          ? Map<String, dynamic>.from(rawSummary)
          : <String, dynamic>{};

      final collections = rawCollections is List
          ? List<dynamic>.from(rawCollections)
          : <dynamic>[];

      final monthly = _buildMonthlyEarnings(
        result: result,
        collections: collections,
      );

      setState(() {
        _summary = summary;
        _collections = collections;
        _monthlyEarnings = monthly;
        _isLoading = false;
        _errorMessage = null;
      });
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage =
            result['message']?.toString() ?? 'Failed to load earnings';
      });
    }
  }

  // ==========================================================
  // NUMBER
  // ==========================================================

  double _number(dynamic value) {
    if (value == null) return 0;

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value.toString().replaceAll(',', ''),
        ) ??
        0;
  }

  // ==========================================================
  // MONEY
  // ==========================================================

  String _money(
    dynamic value, {
    bool withPrefix = true,
  }) {
    final number = _number(value);

    final formatted = number.toStringAsFixed(2);

    return withPrefix ? 'LKR $formatted' : formatted;
  }

  // ==========================================================
  // SUMMARY VALUE
  // ==========================================================

  dynamic _summaryValue(List<String> keys) {
    for (final key in keys) {
      if (_summary.containsKey(key) && _summary[key] != null) {
        return _summary[key];
      }
    }

    return null;
  }

  // ==========================================================
  // MONTHLY EARNINGS
  // ==========================================================

  List<_MonthlyEarning> _buildMonthlyEarnings({
    required Map<String, dynamic> result,
    required List<dynamic> collections,
  }) {
    /*
     * First try to use monthly data directly from the backend.
     *
     * Supported examples:
     *
     * monthly_earnings
     * monthlyEarnings
     * monthly
     *
     * Example backend response:
     *
     * "monthly_earnings": [
     *   {"month": "2026-04", "earnings": 50000},
     *   {"month": "2026-05", "earnings": 65000}
     * ]
     */

    dynamic rawMonthly;

    final possibleKeys = [
      'monthly_earnings',
      'monthlyEarnings',
      'monthly',
    ];

    for (final key in possibleKeys) {
      if (result.containsKey(key)) {
        rawMonthly = result[key];
        break;
      }

      if (_summary.containsKey(key)) {
        rawMonthly = _summary[key];
        break;
      }
    }

    if (rawMonthly is List && rawMonthly.isNotEmpty) {
      final parsed = <_MonthlyEarning>[];

      for (final item in rawMonthly) {
        if (item is! Map) continue;

        final map = Map<String, dynamic>.from(item);

        final rawMonth =
            map['month'] ??
            map['period'] ??
            map['date'] ??
            map['collection_month'];

        final rawValue =
            map['earnings'] ??
            map['earning'] ??
            map['total_earnings'] ??
            map['totalEarnings'] ??
            map['amount'] ??
            map['estimated_value'] ??
            map['estimatedValue'] ??
            map['net_amount'] ??
            map['netAmount'];

        final parsedDate = _parseMonth(rawMonth);

        if (parsedDate == null) continue;

        parsed.add(
          _MonthlyEarning(
            year: parsedDate.year,
            month: parsedDate.month,
            amount: _number(rawValue),
          ),
        );
      }

      if (parsed.isNotEmpty) {
        parsed.sort((a, b) {
          if (a.year != b.year) {
            return a.year.compareTo(b.year);
          }

          return a.month.compareTo(b.month);
        });

        return _lastSixMonths(parsed);
      }
    }

    /*
     * If backend doesn't send monthly earnings,
     * calculate them from collection history.
     */

    final Map<String, double> grouped = {};

    for (final raw in collections) {
      if (raw is! Map) continue;

      final collection = Map<String, dynamic>.from(raw);

      final rawDate =
          collection['collection_date'] ??
          collection['collectionDate'] ??
          collection['date'] ??
          collection['created_at'] ??
          collection['createdAt'];

      final date = _parseDate(rawDate);

      if (date == null) continue;

      final value =
          collection['estimated_value'] ??
          collection['estimatedValue'] ??
          collection['net_amount'] ??
          collection['netAmount'] ??
          collection['amount'] ??
          collection['earnings'] ??
          collection['earning'];

      final amount = _number(value);

      final key =
          '${date.year}-${date.month.toString().padLeft(2, '0')}';

      grouped[key] = (grouped[key] ?? 0) + amount;
    }

    if (grouped.isEmpty) {
      return [];
    }

    final parsed = grouped.entries.map((entry) {
      final parts = entry.key.split('-');

      return _MonthlyEarning(
        year: int.parse(parts[0]),
        month: int.parse(parts[1]),
        amount: entry.value,
      );
    }).toList();

    parsed.sort((a, b) {
      if (a.year != b.year) {
        return a.year.compareTo(b.year);
      }

      return a.month.compareTo(b.month);
    });

    return _lastSixMonths(parsed);
  }

  // ==========================================================
  // PARSE DATE
  // ==========================================================

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;

    final raw = value.toString().trim();

    if (raw.isEmpty) return null;

    try {
      return DateTime.parse(raw);
    } catch (_) {
      return null;
    }
  }

  // ==========================================================
  // PARSE MONTH
  // ==========================================================

  DateTime? _parseMonth(dynamic value) {
    if (value == null) return null;

    final raw = value.toString().trim();

    if (raw.isEmpty) return null;

    try {
      return DateTime.parse(raw);
    } catch (_) {}

    /*
     * Support:
     *
     * 2026-09
     * Sep 2026
     * September 2026
     */

    final match = RegExp(
      r'^(\d{4})[-/](\d{1,2})$',
    ).firstMatch(raw);

    if (match != null) {
      final year = int.parse(match.group(1)!);
      final month = int.parse(match.group(2)!);

      if (month >= 1 && month <= 12) {
        return DateTime(year, month);
      }
    }

    const months = {
      'jan': 1,
      'january': 1,
      'feb': 2,
      'february': 2,
      'mar': 3,
      'march': 3,
      'apr': 4,
      'april': 4,
      'may': 5,
      'jun': 6,
      'june': 6,
      'jul': 7,
      'july': 7,
      'aug': 8,
      'august': 8,
      'sep': 9,
      'september': 9,
      'oct': 10,
      'october': 10,
      'nov': 11,
      'november': 11,
      'dec': 12,
      'december': 12,
    };

    final parts = raw.toLowerCase().split(RegExp(r'[\s,/-]+'));

    if (parts.length >= 2) {
      int? month;
      int? year;

      for (final part in parts) {
        if (months.containsKey(part)) {
          month = months[part];
        }

        final parsedYear = int.tryParse(part);

        if (parsedYear != null && parsedYear >= 2000) {
          year = parsedYear;
        }
      }

      if (month != null && year != null) {
        return DateTime(year, month);
      }
    }

    return null;
  }

  // ==========================================================
  // LAST SIX MONTHS
  // ==========================================================

  List<_MonthlyEarning> _lastSixMonths(
    List<_MonthlyEarning> values,
  ) {
    if (values.length <= 6) {
      return values;
    }

    return values.sublist(values.length - 6);
  }

  // ==========================================================
  // BUILD
  // ==========================================================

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
              child: IndexedStack(
                index: _selectedTab,
                children: [
                  _buildSummaryTab(),
                  _buildHistoryTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // HEADER
  // ==========================================================

  Widget _buildHeader() {
    return Container(
      height: 54,
      width: double.infinity,
      color: Colors.white,
      alignment: Alignment.center,
      child: const Text(
        'Earnings',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Color(0xFF202623),
        ),
      ),
    );
  }

  // ==========================================================
  // TABS
  // ==========================================================

  Widget _buildTabs() {
    return Container(
      color: Colors.white,
      child: Row(
        children: [
          _buildTabItem(
            title: 'Summary',
            index: 0,
          ),
          _buildTabItem(
            title: 'History',
            index: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem({
    required String title,
    required int index,
  }) {
    final selected = _selectedTab == index;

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
              padding: const EdgeInsets.symmetric(
                vertical: 11,
              ),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: selected
                      ? primaryGreen
                      : const Color(0xFF7A827D),
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(
                milliseconds: 180,
              ),
              height: 2,
              color: selected
                  ? primaryGreen
                  : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // SUMMARY
  // ==========================================================

  Widget _buildSummaryTab() {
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

    return RefreshIndicator(
      color: primaryGreen,
      onRefresh: _loadEarnings,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          14,
          12,
          14,
          20,
        ),
        children: [
          _buildPeriodSelector(),

          const SizedBox(height: 12),

          _buildEarningsCard(),

          const SizedBox(height: 12),

          if (_monthlyEarnings.isNotEmpty) ...[
            _buildMonthlyChart(),

            const SizedBox(height: 12),
          ],

          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 4,
            ),
            child: Text(
              '* Earnings are calculated from your collection records. No payment processing is performed in this section.',
              style: TextStyle(
                fontSize: 9,
                height: 1.35,
                color: Color(0xFF707A74),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // PERIOD
  // ==========================================================

  Widget _buildPeriodSelector() {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Text(
              'Current Earnings',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF303834),
              ),
            ),
          ),
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 18,
            color: Color(0xFF646D67),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // EARNINGS CARD
  // ==========================================================

  Widget _buildEarningsCard() {
    final totalEarnings = _summaryValue([
      'total_earnings',
      'totalEarnings',
      'estimated_value',
      'estimatedValue',
      'net_amount',
      'netAmount',
    ]);

    final totalWeight = _summaryValue([
      'total_weight',
      'totalWeight',
      'net_weight',
      'netWeight',
    ]);

    final averageRate = _summaryValue([
      'average_rate',
      'averageRate',
      'avg_rate',
      'avgRate',
      'rate',
    ]);

    final collectionDays = _summaryValue([
      'collection_days',
      'collectionDays',
      'days',
      'total_days',
    ]);

    final totalDeductions = _summaryValue([
      'total_deductions',
      'totalDeductions',
      'deductions',
    ]);

    final netAmount = _summaryValue([
      'net_amount',
      'netAmount',
      'total_earnings',
      'totalEarnings',
      'estimated_value',
      'estimatedValue',
    ]);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(
              14,
              12,
              14,
              13,
            ),
            decoration: const BoxDecoration(
              color: darkGreen,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Earnings',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _money(totalEarnings),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 76,
                  height: 38,
                  child: CustomPaint(
                    painter: _MiniLineChartPainter(),
                  ),
                ),
              ],
            ),
          ),

          _EarningStatRow(
            icon: Icons.scale_outlined,
            label: 'Total Weight',
            value:
                '${_number(totalWeight).toStringAsFixed(2)} kg',
          ),

          _EarningStatRow(
            icon: Icons.sell_outlined,
            label: 'Average Rate',
            value: '${_money(averageRate)} / kg',
          ),

          _EarningStatRow(
            icon: Icons.calendar_month_outlined,
            label: 'Collection Days',
            value: '${collectionDays ?? 0}',
          ),

          _EarningStatRow(
            icon: Icons.event_note_outlined,
            label: 'Total Deductions',
            value: _money(totalDeductions),
          ),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            decoration: const BoxDecoration(
              color: lightGreen,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Net Amount',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF27322C),
                  ),
                ),
                Text(
                  _money(netAmount),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: primaryGreen,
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
  // MONTHLY CHART
  // ==========================================================

  Widget _buildMonthlyChart() {
    final highest = _monthlyEarnings.fold<double>(
      0,
      (previous, item) =>
          math.max(previous, item.amount),
    );

    final total = _monthlyEarnings.fold<double>(
      0,
      (previous, item) => previous + item.amount,
    );

    final average = _monthlyEarnings.isEmpty
        ? 0
        : total / _monthlyEarnings.length;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
      padding: const EdgeInsets.fromLTRB(
        14,
        14,
        14,
        12,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Monthly Earnings',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF27302B),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Last ${_monthlyEarnings.length} months',
                      style: const TextStyle(
                        fontSize: 9,
                        color: Color(0xFF858D88),
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius:
                      BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: primaryGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'Earnings',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w600,
                        color: primaryGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          SizedBox(
            height: 190,
            width: double.infinity,
            child: _MonthlyLineChart(
              data: _monthlyEarnings,
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _ChartInfo(
                  label: 'Highest',
                  value: _money(
                    highest,
                  ),
                ),
              ),
              Expanded(
                child: _ChartInfo(
                  label: 'Average',
                  value: _money(
                    average,
                  ),
                ),
              ),
              Expanded(
                child: _ChartInfo(
                  label: 'Months',
                  value:
                      '${_monthlyEarnings.length}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // HISTORY
  // ==========================================================

  Widget _buildHistoryTab() {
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

    if (_collections.isEmpty) {
      return RefreshIndicator(
        color: primaryGreen,
        onRefresh: _loadEarnings,
        child: ListView(
          physics:
              const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 100),
            Center(
              child: Text(
                'No earnings records found.',
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF707A74),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: primaryGreen,
      onRefresh: _loadEarnings,
      child: ListView.separated(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          14,
          12,
          14,
          18,
        ),
        itemCount: _collections.length,
        separatorBuilder: (_, __) =>
            const SizedBox(height: 9),
        itemBuilder: (context, index) {
          final raw = _collections[index];

          if (raw is! Map) {
            return const SizedBox.shrink();
          }

          final collection =
              Map<String, dynamic>.from(raw);

          return _HistoryCard(
            collection: collection,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      EarningsDetailsScreen(
                    collection: collection,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ==========================================================
  // ERROR
  // ==========================================================

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 42,
              color: Color(0xFF89918C),
            ),
            const SizedBox(height: 12),
            const Text(
              'Could not load earnings',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF303834),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              _errorMessage ??
                  'Something went wrong.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF707A74),
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _loadEarnings,
              icon: const Icon(
                Icons.refresh_rounded,
                size: 16,
              ),
              label: const Text('Try Again'),
              style:
                  OutlinedButton.styleFrom(
                foregroundColor:
                    primaryGreen,
                side: const BorderSide(
                  color: primaryGreen,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// MONTHLY EARNING MODEL
// ============================================================

class _MonthlyEarning {
  final int year;
  final int month;
  final double amount;

  const _MonthlyEarning({
    required this.year,
    required this.month,
    required this.amount,
  });

  String get shortMonth {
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
      return '-';
    }

    return months[month - 1];
  }
}

// ============================================================
// CHART INFO
// ============================================================

class _ChartInfo extends StatelessWidget {
  final String label;
  final String value;

  const _ChartInfo({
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
          style: const TextStyle(
            fontSize: 8,
            color: Color(0xFF8A928D),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            color: Color(0xFF303834),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// MONTHLY LINE CHART
// ============================================================

class _MonthlyLineChart extends StatelessWidget {
  final List<_MonthlyEarning> data;

  const _MonthlyLineChart({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MonthlyLineChartPainter(
        data: data,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _MonthlyLineChartPainter
    extends CustomPainter {
  final List<_MonthlyEarning> data;

  _MonthlyLineChartPainter({
    required this.data,
  });

  static const Color lineColor =
      Color(0xFF1B6237);

  static const Color dotColor =
      Color(0xFF1B6237);

  static const Color gridColor =
      Color(0xFFEFF2EF);

  static const Color textColor =
      Color(0xFF8A928D);

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    if (data.isEmpty) return;

    const leftPadding = 44.0;
    const rightPadding = 8.0;
    const topPadding = 12.0;
    const bottomPadding = 30.0;

    final chartWidth =
        size.width -
        leftPadding -
        rightPadding;

    final chartHeight =
        size.height -
        topPadding -
        bottomPadding;

    final maxValue = data.fold<double>(
      0,
      (previous, item) =>
          math.max(previous, item.amount),
    );

    final safeMax =
        maxValue <= 0 ? 100.0 : maxValue;

    /*
     * Round the top value slightly so the line
     * doesn't touch the top edge.
     */
    final chartMax = _niceMax(safeMax);

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    // ----------------------------------------------------------
    // GRID
    // ----------------------------------------------------------

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    const gridLines = 4;

    for (int i = 0; i <= gridLines; i++) {
      final ratio = i / gridLines;

      final y =
          topPadding +
          chartHeight * ratio;

      canvas.drawLine(
        Offset(
          leftPadding,
          y,
        ),
        Offset(
          size.width - rightPadding,
          y,
        ),
        gridPaint,
      );

      final gridValue =
          chartMax -
          chartMax * ratio;

      textPainter.text = TextSpan(
        text: _compactMoney(
          gridValue,
        ),
        style: const TextStyle(
          fontSize: 7,
          color: textColor,
        ),
      );

      textPainter.layout();

      textPainter.paint(
        canvas,
        Offset(
          leftPadding -
              textPainter.width -
              7,
          y -
              textPainter.height / 2,
        ),
      );
    }

    // ----------------------------------------------------------
    // X POSITIONS
    // ----------------------------------------------------------

    final points = <Offset>[];

    for (int i = 0; i < data.length; i++) {
      final x = data.length == 1
          ? leftPadding +
              chartWidth / 2
          : leftPadding +
              chartWidth *
                  (i / (data.length - 1));

      final normalized =
          data[i].amount / chartMax;

      final y =
          topPadding +
          chartHeight -
          (normalized * chartHeight);

      points.add(
        Offset(x, y),
      );
    }

    // ----------------------------------------------------------
    // AREA
    // ----------------------------------------------------------

    if (points.length >= 2) {
      final areaPath = Path();

      areaPath.moveTo(
        points.first.dx,
        topPadding + chartHeight,
      );

      areaPath.lineTo(
        points.first.dx,
        points.first.dy,
      );

      for (int i = 1; i < points.length; i++) {
        areaPath.lineTo(
          points[i].dx,
          points[i].dy,
        );
      }

      areaPath.lineTo(
        points.last.dx,
        topPadding + chartHeight,
      );

      areaPath.close();

      final areaPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x338BD3A6),
            Color(0x008BD3A6),
          ],
        ).createShader(
          Rect.fromLTWH(
            leftPadding,
            topPadding,
            chartWidth,
            chartHeight,
          ),
        );

      canvas.drawPath(
        areaPath,
        areaPaint,
      );
    }

    // ----------------------------------------------------------
    // LINE
    // ----------------------------------------------------------

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (points.length == 1) {
      canvas.drawCircle(
        points.first,
        3.5,
        Paint()..color = dotColor,
      );
    } else {
      final path = Path();

      path.moveTo(
        points.first.dx,
        points.first.dy,
      );

      for (int i = 1; i < points.length; i++) {
        final previous = points[i - 1];
        final current = points[i];

        final controlPoint1 = Offset(
          previous.dx +
              (current.dx - previous.dx) *
                  0.45,
          previous.dy,
        );

        final controlPoint2 = Offset(
          current.dx -
              (current.dx - previous.dx) *
                  0.45,
          current.dy,
        );

        path.cubicTo(
          controlPoint1.dx,
          controlPoint1.dy,
          controlPoint2.dx,
          controlPoint2.dy,
          current.dx,
          current.dy,
        );
      }

      canvas.drawPath(
        path,
        linePaint,
      );
    }

    // ----------------------------------------------------------
    // DOTS + MONTH LABELS
    // ----------------------------------------------------------

    for (int i = 0; i < points.length; i++) {
      final point = points[i];

      canvas.drawCircle(
        point,
        4,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill,
      );

      canvas.drawCircle(
        point,
        3,
        Paint()
          ..color = dotColor
          ..style = PaintingStyle.fill,
      );

      textPainter.text = TextSpan(
        text: data[i].shortMonth,
        style: const TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      );

      textPainter.layout();

      final labelX =
          point.dx -
          textPainter.width / 2;

      textPainter.paint(
        canvas,
        Offset(
          labelX,
          topPadding +
              chartHeight +
              9,
        ),
      );
    }
  }

  double _niceMax(double value) {
    if (value <= 1000) {
      return (value / 100).ceil() * 100;
    }

    if (value <= 10000) {
      return (value / 1000).ceil() * 1000;
    }

    if (value <= 100000) {
      return (value / 10000).ceil() * 10000;
    }

    if (value <= 1000000) {
      return (value / 100000).ceil() * 100000;
    }

    return (value / 1000000).ceil() * 1000000;
  }

  String _compactMoney(double value) {
    if (value >= 1000000) {
      return 'LKR ${(value / 1000000).toStringAsFixed(1)}M';
    }

    if (value >= 1000) {
      return 'LKR ${(value / 1000).toStringAsFixed(0)}K';
    }

    return 'LKR ${value.toStringAsFixed(0)}';
  }

  @override
  bool shouldRepaint(
    covariant _MonthlyLineChartPainter oldDelegate,
  ) {
    return oldDelegate.data != data;
  }
}

// ============================================================
// STAT ROW
// ============================================================

class _EarningStatRow
    extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _EarningStatRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFEDF0ED),
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 17,
            color: const Color(0xFF1B6237),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF414A44),
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFF303834),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// HISTORY CARD
// ============================================================

class _HistoryCard
    extends StatelessWidget {
  final Map<String, dynamic> collection;

  final VoidCallback onTap;

  const _HistoryCard({
    required this.collection,
    required this.onTap,
  });

  double _number(dynamic value) {
    if (value == null) return 0;

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value.toString().replaceAll(',', ''),
        ) ??
        0;
  }

  String _money(dynamic value) {
    return 'LKR ${_number(value).toStringAsFixed(2)}';
  }

  String _date(dynamic value) {
    final raw = value?.toString() ?? '';

    if (raw.isEmpty) {
      return '-';
    }

    try {
      final date = DateTime.parse(raw);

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

      return '${date.day} '
          '${months[date.month - 1]} '
          '${date.year}';
    } catch (_) {
      return raw;
    }
  }

  String _statusText(String status) {
    if (status.isEmpty) {
      return 'Pending';
    }

    return status[0].toUpperCase() +
        status.substring(1).toLowerCase();
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
        return const Color(0xFF1B6237);

      case 'pending':
        return const Color(0xFF9A6A00);

      case 'rejected':
        return const Color(0xFFB42318);

      default:
        return const Color(0xFF707A74);
    }
  }

  Color _statusBackground(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
        return const Color(0xFFEAF3EC);

      case 'pending':
        return const Color(0xFFFFF4D6);

      case 'rejected':
        return const Color(0xFFFDECEC);

      default:
        return const Color(0xFFF1F3F1);
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final collectionId =
        collection['collection_id']
                ?.toString() ??
            collection['id']
                ?.toString() ??
            '-';

    final collectionDate =
        collection['collection_date'] ??
        collection['date'];

    final netWeight =
        collection['net_weight'] ??
        collection['netWeight'] ??
        collection['weight'];

    final estimatedValue =
        collection['estimated_value'] ??
        collection['estimatedValue'] ??
        collection['net_amount'] ??
        collection['netAmount'] ??
        collection['amount'];

    final status =
        collection['status']?.toString() ??
            'pending';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            10,
            10,
            7,
            10,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(10),
            border: Border.all(
              color: const Color(0xFFE7ECE8),
            ),
            boxShadow: [
              BoxShadow(
                color:
                    Colors.black.withOpacity(0.025),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              SizedBox(
                width: 67,
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      _date(collectionDate),
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight:
                            FontWeight.w700,
                        color:
                            Color(0xFF252B28),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      collectionId,
                      maxLines: 1,
                      overflow:
                          TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 7.5,
                        color:
                            Color(0xFF89918C),
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                width: 1,
                height: 52,
                color:
                    const Color(0xFFEDF0ED),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Collection Earnings',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight:
                            FontWeight.w700,
                        color:
                            Color(0xFF303834),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${_number(netWeight).toStringAsFixed(2)} kg collected',
                      style: const TextStyle(
                        fontSize: 9,
                        color:
                            Color(0xFF6F7872),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Estimated value',
                      style: TextStyle(
                        fontSize: 8,
                        color:
                            Color(0xFF8A928D),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 5),

              Column(
                crossAxisAlignment:
                    CrossAxisAlignment.end,
                children: [
                  Text(
                    _money(estimatedValue),
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight:
                          FontWeight.w800,
                      color:
                          Color(0xFF1B6237),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Container(
                    padding:
                        const EdgeInsets
                            .symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration:
                        BoxDecoration(
                      color:
                          _statusBackground(
                        status,
                      ),
                      borderRadius:
                          BorderRadius.circular(
                        4,
                      ),
                    ),
                    child: Text(
                      _statusText(status),
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight:
                            FontWeight.w700,
                        color:
                            _statusColor(
                          status,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 3),

              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: Color(0xFFA1AAA4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MINI CHART
// ============================================================

class _MiniLineChartPainter
    extends CustomPainter {
  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final paint = Paint()
      ..color = const Color(0xFF8BD3A6)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();

    path.moveTo(
      0,
      size.height * 0.72,
    );

    path.lineTo(
      size.width * 0.10,
      size.height * 0.58,
    );

    path.lineTo(
      size.width * 0.20,
      size.height * 0.66,
    );

    path.lineTo(
      size.width * 0.31,
      size.height * 0.38,
    );

    path.lineTo(
      size.width * 0.43,
      size.height * 0.53,
    );

    path.lineTo(
      size.width * 0.56,
      size.height * 0.27,
    );

    path.lineTo(
      size.width * 0.68,
      size.height * 0.42,
    );

    path.lineTo(
      size.width * 0.81,
      size.height * 0.20,
    );

    path.lineTo(
      size.width,
      size.height * 0.08,
    );

    canvas.drawPath(
      path,
      paint,
    );
  }

  @override
  bool shouldRepaint(
    covariant CustomPainter oldDelegate,
  ) {
    return false;
  }
}
