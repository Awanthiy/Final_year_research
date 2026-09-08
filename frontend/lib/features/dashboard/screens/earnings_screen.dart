import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/services/farmer_service.dart';
import '../../../core/services/language_service.dart';
import 'earnings_details_screen.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  // ============================================================
  // COLORS
  // ============================================================

  static const Color primaryGreen = Color(0xff0B6B2D);
  static const Color darkGreen = Color(0xff084F23);
  static const Color pageBg = Color(0xFFF7F9F7);
  static const Color lightGreen = Color(0xFFEAF3EC);
  static const Color softGreen = Color(0xFFD7E8DC);
  static const Color textDark = Color(0xFF26302A);
  static const Color textGrey = Color(0xFF7A837D);
  static const Color border = Color(0xFFE5EAE6);

  // ============================================================
  // LANGUAGE
  // ============================================================

  LanguageService get languageService => LanguageService.instance;

  bool get isSinhala => languageService.isSinhala;

  // ============================================================
  // STATE
  // ============================================================

  bool _loading = true;
  String? _error;

  Map<String, dynamic> _summary = {};
  List<dynamic> _collections = [];
  List<_MonthlyEarning> _monthly = [];

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();
    _load();
  }

  // ============================================================
  // LOAD
  // ============================================================

  Future<void> _load() async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await FarmerService.getEarnings();

      if (!mounted) return;

      if (result['success'] == true) {
        final summary = result['summary'] is Map
            ? Map<String, dynamic>.from(result['summary'])
            : <String, dynamic>{};

        final collections = result['collections'] is List
            ? List<dynamic>.from(result['collections'])
            : <dynamic>[];

        final monthly = _buildMonthly(
          result,
          summary,
          collections,
        );

        setState(() {
          _summary = summary;
          _collections = collections;
          _monthly = monthly;
          _loading = false;
          _error = null;
        });
      } else {
        setState(() {
          _loading = false;
          _error =
              result['message']?.toString() ??
              (isSinhala
                  ? 'ආදායම් පූරණය කිරීමට නොහැකි විය.'
                  : 'Failed to load earnings');
        });
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = isSinhala
            ? 'ආදායම් පූරණය කිරීමේදී දෝෂයක් සිදුවිය.'
            : 'Something went wrong while loading earnings.';
      });
    }
  }

  // ============================================================
  // NUMBER
  // ============================================================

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

  // ============================================================
  // MONEY
  // ============================================================

  String _money(dynamic value) {
    return 'LKR ${_number(value).toStringAsFixed(2)}';
  }

  // ============================================================
  // SUMMARY VALUE
  // ============================================================

  dynamic _summaryValue(List<String> keys) {
    for (final key in keys) {
      if (_summary.containsKey(key) &&
          _summary[key] != null) {
        return _summary[key];
      }
    }

    return null;
  }

  // ============================================================
  // THIS MONTH EARNINGS
  // ============================================================

  double get _thisMonthEarnings {
    final now = DateTime.now();

    for (final item in _monthly) {
      if (item.year == now.year &&
          item.month == now.month) {
        return item.amount;
      }
    }

    return 0;
  }

  // ============================================================
  // MONTHLY DATA
  // ============================================================

  List<_MonthlyEarning> _buildMonthly(
    Map<String, dynamic> result,
    Map<String, dynamic> summary,
    List<dynamic> collections,
  ) {
    dynamic rawMonthly;

    for (final key in [
      'monthly_earnings',
      'monthlyEarnings',
      'monthly',
    ]) {
      if (result[key] is List) {
        rawMonthly = result[key];
        break;
      }

      if (summary[key] is List) {
        rawMonthly = summary[key];
        break;
      }
    }

    if (rawMonthly is List && rawMonthly.isNotEmpty) {
      final parsed = <_MonthlyEarning>[];

      for (final item in rawMonthly) {
        if (item is! Map) continue;

        final map = Map<String, dynamic>.from(item);

        final date = _parseMonth(
          map['month'] ??
              map['period'] ??
              map['date'] ??
              map['collection_month'],
        );

        if (date == null) continue;

        final amount = _number(
          map['earnings'] ??
              map['earning'] ??
              map['total_earnings'] ??
              map['totalEarnings'] ??
              map['amount'] ??
              map['estimated_value'] ??
              map['estimatedValue'] ??
              map['net_amount'] ??
              map['netAmount'],
        );

        parsed.add(
          _MonthlyEarning(
            year: date.year,
            month: date.month,
            amount: amount,
          ),
        );
      }

      if (parsed.isNotEmpty) {
        parsed.sort(_sortMonths);
        return _lastSix(parsed);
      }
    }

    final Map<String, double> grouped = {};

    for (final rawCollection in collections) {
      if (rawCollection is! Map) continue;

      final collection =
          Map<String, dynamic>.from(rawCollection);

      final date = _parseDate(
        collection['collection_date'] ??
            collection['collectionDate'] ??
            collection['date'] ??
            collection['created_at'] ??
            collection['createdAt'],
      );

      if (date == null) continue;

      final amount = _number(
        collection['estimated_value'] ??
            collection['estimatedValue'] ??
            collection['total_earnings'] ??
            collection['totalEarnings'] ??
            collection['net_amount'] ??
            collection['netAmount'] ??
            collection['amount'] ??
            collection['earnings'] ??
            collection['earning'],
      );

      final key =
          '${date.year}-${date.month.toString().padLeft(2, '0')}';

      grouped[key] =
          (grouped[key] ?? 0) + amount;
    }

    final parsed =
        grouped.entries.map((entry) {
      final parts = entry.key.split('-');

      return _MonthlyEarning(
        year: int.parse(parts[0]),
        month: int.parse(parts[1]),
        amount: entry.value,
      );
    }).toList();

    parsed.sort(_sortMonths);

    return _lastSix(parsed);
  }

  // ============================================================
  // DATE
  // ============================================================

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

  // ============================================================
  // MONTH
  // ============================================================

  DateTime? _parseMonth(dynamic value) {
    if (value == null) return null;

    final raw = value.toString().trim();

    if (raw.isEmpty) return null;

    try {
      return DateTime.parse(raw);
    } catch (_) {}

    final match =
        RegExp(r'^(\d{4})[-/](\d{1,2})$')
            .firstMatch(raw);

    if (match != null) {
      final year =
          int.parse(match.group(1)!);

      final month =
          int.parse(match.group(2)!);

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

    final parts =
        raw.toLowerCase().split(
          RegExp(r'[\s,/-]+'),
        );

    if (parts.length >= 2) {
      int? month;
      int? year;

      for (final part in parts) {
        if (months.containsKey(part)) {
          month = months[part];
        }

        final parsedYear =
            int.tryParse(part);

        if (parsedYear != null &&
            parsedYear >= 2000) {
          year = parsedYear;
        }
      }

      if (month != null &&
          year != null) {
        return DateTime(year, month);
      }
    }

    return null;
  }

  // ============================================================
  // SORT
  // ============================================================

  int _sortMonths(
    _MonthlyEarning a,
    _MonthlyEarning b,
  ) {
    if (a.year != b.year) {
      return a.year.compareTo(b.year);
    }

    return a.month.compareTo(b.month);
  }

  // ============================================================
  // LAST SIX
  // ============================================================

  List<_MonthlyEarning> _lastSix(
    List<_MonthlyEarning> values,
  ) {
    if (values.length <= 6) {
      return values;
    }

    return values.sublist(
      values.length - 6,
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final bool sinhala = isSinhala;

    return Scaffold(
      backgroundColor: pageBg,

      // ========================================================
      // HEADER
      // ========================================================

      appBar: AppBar(
        backgroundColor: primaryGreen,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        toolbarHeight: 54,
        title: Text(
          sinhala ? 'ආදායම්' : 'Earnings',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),

      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: primaryGreen,
                strokeWidth: 2.5,
              ),
            )
          : _error != null
              ? _buildError()
              : RefreshIndicator(
                  color: primaryGreen,
                  onRefresh: _load,
                  child: ListView(
                    physics:
                        const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding:
                        const EdgeInsets.fromLTRB(
                      12,
                      10,
                      12,
                      20,
                    ),
                    children: [
                      _buildMainEarningsCard(),

                      const SizedBox(height: 12),

                      _buildMonthlyChart(),

                      const SizedBox(height: 16),

                      _buildOverview(),

                      const SizedBox(height: 16),

                      _buildRecentTitle(),

                      const SizedBox(height: 9),

                      _buildRecentCollections(),

                      const SizedBox(height: 12),

                      _buildHistoryButton(),

                      const SizedBox(height: 10),

                      Text(
                        sinhala
                            ? '* ආදායම් ඔබගේ තේ එකතු කිරීමේ වාර්තා මත ගණනය කර ඇත.'
                            : '* Earnings are calculated from your collection records.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 9,
                          color: textGrey,
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  // ============================================================
  // MAIN EARNINGS CARD
  // ============================================================

  Widget _buildMainEarningsCard() {
    final weight = _summaryValue([
      'total_weight',
      'totalWeight',
      'net_weight',
      'netWeight',
    ]);

    final days = _summaryValue([
      'collection_days',
      'collectionDays',
      'days',
      'total_days',
    ]);

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: softGreen,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: primaryGreen,
                  size: 20,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      isSinhala
                          ? 'මෙම මාසයේ ආදායම'
                          : 'This Month Earnings',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF5F7065),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isSinhala
                          ? 'මෙම මාසය සඳහා ඔබගේ ආදායම'
                          : 'Your earnings for this month',
                      style: const TextStyle(
                        fontSize: 8.5,
                        color: Color(0xFF7A887F),
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color:
                      Colors.white.withOpacity(.72),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.trending_up_rounded,
                  color: primaryGreen,
                  size: 17,
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          Text(
            _money(_thisMonthEarnings),
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              color: Color(0xFF124B2A),
            ),
          ),

          const SizedBox(height: 4),

          Text(
            _currentMonthLabel(),
            style: const TextStyle(
              fontSize: 8.5,
              color: Color(0xFF718077),
            ),
          ),

          const SizedBox(height: 14),

          Container(
            height: 1,
            color: const Color(0xFFD5E4D9),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _MainStat(
                  icon: Icons.scale_outlined,
                  label: isSinhala
                      ? 'තේ කොළ'
                      : 'Tea Leaves',
                  value:
                      '${_number(weight).toStringAsFixed(1)} kg',
                ),
              ),

              Container(
                width: 1,
                height: 30,
                color: const Color(0xFFD1E2D6),
              ),

              Expanded(
                child: _MainStat(
                  icon:
                      Icons.calendar_today_outlined,
                  label: isSinhala
                      ? 'එකතු කළ දින'
                      : 'Collection Days',
                  value: '${days ?? 0}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CURRENT MONTH LABEL
  // ============================================================

  String _currentMonthLabel() {
    const englishMonths = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    const sinhalaMonths = [
      'ජනවාරි',
      'පෙබරවාරි',
      'මාර්තු',
      'අප්‍රේල්',
      'මැයි',
      'ජූනි',
      'ජූලි',
      'අගෝස්තු',
      'සැප්තැම්බර්',
      'ඔක්තෝබර්',
      'නොවැම්බර්',
      'දෙසැම්බර්',
    ];

    final now = DateTime.now();

    final month = isSinhala
        ? sinhalaMonths[now.month - 1]
        : englishMonths[now.month - 1];

    return isSinhala
        ? '$month ${now.year} ආදායම'
        : '$month ${now.year} earnings';
  }

  // ============================================================
  // MONTHLY BAR CHART
  // ============================================================

  Widget _buildMonthlyChart() {
    if (_monthly.isEmpty) {
      return _buildEmptyChart();
    }

    final highest =
        _monthly.fold<double>(
      0,
      (value, item) =>
          math.max(value, item.amount),
    );

    final total =
        _monthly.fold<double>(
      0,
      (value, item) =>
          value + item.amount,
    );

    final average =
        total / _monthly.length;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        13,
        13,
        13,
        12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.025),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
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
                    Text(
                      isSinhala
                          ? 'මාසික ආදායම'
                          : 'Monthly Earnings',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isSinhala
                          ? 'පසුගිය මාසවල ඔබගේ ආදායම'
                          : 'Your earnings over recent months',
                      style: const TextStyle(
                        fontSize: 8.5,
                        color: textGrey,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius:
                      BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.bar_chart_rounded,
                      size: 12,
                      color: primaryGreen,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      isSinhala ? 'ප්‍රවණතාව' : 'Trend',
                      style: const TextStyle(
                        fontSize: 7.5,
                        fontWeight: FontWeight.w700,
                        color: primaryGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 11),

          SizedBox(
            height: 180,
            width: double.infinity,
            child: CustomPaint(
              painter:
                  _EarningsBarChartPainter(
                data: _monthly,
                isSinhala: isSinhala,
              ),
            ),
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(
                Icons.arrow_upward_rounded,
                size: 12,
                color: Color(0xFF72B889),
              ),

              const SizedBox(width: 3),

              Text(
                isSinhala
                    ? 'ඉහළම: ${_money(highest)}'
                    : 'Highest: ${_money(highest)}',
                style: const TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                ),
              ),

              const Spacer(),

              Text(
                isSinhala
                    ? '${_monthly.length} මාස'
                    : '${_monthly.length} months',
                style: const TextStyle(
                  fontSize: 8.5,
                  color: textGrey,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          Text(
            isSinhala
                ? 'සාමාන්‍යය: ${_money(average)} / මාසය'
                : 'Average: ${_money(average)} / month',
            style: const TextStyle(
              fontSize: 8,
              color: textGrey,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // EMPTY CHART
  // ============================================================

  Widget _buildEmptyChart() {
    return Container(
      height: 135,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: border,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.bar_chart_rounded,
            size: 29,
            color: Color(0xFFB4BCB7),
          ),
          const SizedBox(height: 6),
          Text(
            isSinhala
                ? 'මාසික ආදායම මෙහි දිස්වනු ඇත'
                : 'Monthly earnings will appear here',
            style: const TextStyle(
              fontSize: 9.5,
              color: textGrey,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // OVERVIEW
  // ============================================================

  Widget _buildOverview() {
    final weight = _summaryValue([
      'total_weight',
      'totalWeight',
      'net_weight',
      'netWeight',
    ]);

    final rate = _summaryValue([
      'average_rate',
      'averageRate',
      'avg_rate',
      'avgRate',
      'rate',
    ]);

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          isSinhala
              ? 'ආදායම් සාරාංශය'
              : 'Earnings Overview',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: textDark,
          ),
        ),

        const SizedBox(height: 8),

        Row(
          children: [
            Expanded(
              child: _OverviewCard(
                icon: Icons.scale_outlined,
                title: isSinhala
                    ? 'තේ කොළ'
                    : 'Tea Leaves',
                value:
                    '${_number(weight).toStringAsFixed(1)} kg',
              ),
            ),

            const SizedBox(width: 8),

            Expanded(
              child: _OverviewCard(
                icon: Icons.sell_outlined,
                title: isSinhala
                    ? 'සාමාන්‍ය මිල'
                    : 'Average Rate',
                value:
                    '${_money(rate)} / kg',
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ============================================================
  // RECENT TITLE
  // ============================================================

  Widget _buildRecentTitle() {
    return Row(
      children: [
        Expanded(
          child: Text(
            isSinhala
                ? 'මෑත ආදායම්'
                : 'Recent Earnings',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: textDark,
            ),
          ),
        ),

        Text(
          isSinhala
              ? 'නවතම එකතු කිරීම්'
              : 'Latest collections',
          style: const TextStyle(
            fontSize: 8.5,
            color: textGrey,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // RECENT COLLECTIONS
  // ============================================================

  Widget _buildRecentCollections() {
    if (_collections.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(10),
          border: Border.all(
            color: border,
          ),
        ),
        child: Center(
          child: Text(
            isSinhala
                ? 'ආදායම් වාර්තා හමු නොවීය.'
                : 'No earnings records found.',
            style: const TextStyle(
              fontSize: 9.5,
              color: textGrey,
            ),
          ),
        ),
      );
    }

    final count =
        math.min(3, _collections.length);

    return Column(
      children:
          List.generate(
        count,
        (index) {
          final raw =
              _collections[index];

          if (raw is! Map) {
            return const SizedBox.shrink();
          }

          final collection =
              Map<String, dynamic>.from(raw);

          return Padding(
            padding:
                const EdgeInsets.only(
              bottom: 8,
            ),
            child:
                _RecentEarningCard(
              collection: collection,
              isSinhala: isSinhala,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        EarningsDetailsScreen(
                      collection:
                          collection,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // HISTORY BUTTON
  // ============================================================

  Widget _buildHistoryButton() {
    return SizedBox(
      width: double.infinity,
      height: 43,
      child: OutlinedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  EarningsHistoryScreen(
                collections: _collections,
              ),
            ),
          );
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryGreen,
          side: const BorderSide(
            color: primaryGreen,
            width: 1,
          ),
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(8),
          ),
        ),
        child: Text(
          isSinhala
              ? 'සියලුම ආදායම් ඉතිහාසය බලන්න'
              : 'View All Earnings History',
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: primaryGreen,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // ERROR
  // ============================================================

  Widget _buildError() {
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
                Icons.cloud_off_outlined,
                size: 34,
                color: Color(0xFF8B948E),
              ),
            ),

            const SizedBox(height: 12),

            Text(
              isSinhala
                  ? 'ආදායම් පූරණය කළ නොහැක'
                  : 'Could not load earnings',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: textDark,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              _error ??
                  (isSinhala
                      ? 'දෝෂයක් සිදුවී ඇත.'
                      : 'Something went wrong.'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                color: textGrey,
              ),
            ),

            const SizedBox(height: 14),

            OutlinedButton.icon(
              onPressed: _load,
              icon: const Icon(
                Icons.refresh_rounded,
                size: 16,
              ),
              label: Text(
                isSinhala
                    ? 'නැවත උත්සාහ කරන්න'
                    : 'Try Again',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style:
                  OutlinedButton.styleFrom(
                foregroundColor:
                    primaryGreen,
                side:
                    const BorderSide(
                  color: primaryGreen,
                ),
                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(8),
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
// MONTHLY MODEL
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

  String get sinhalaShortMonth {
    const months = [
      'ජන',
      'පෙබ',
      'මාර්',
      'අප්‍රේ',
      'මැයි',
      'ජූනි',
      'ජූලි',
      'අගෝ',
      'සැප්',
      'ඔක්',
      'නොවැ',
      'දෙසැ',
    ];

    if (month < 1 || month > 12) {
      return '-';
    }

    return months[month - 1];
  }
}

// ============================================================
// MAIN STAT
// ============================================================

class _MainStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MainStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 6,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 15,
            color: const Color(0xff0B6B2D),
          ),

          const SizedBox(width: 6),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 7.5,
                    color: Color(0xFF718077),
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  value,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight:
                        FontWeight.w800,
                    color: Color(0xFF26382D),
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
// OVERVIEW CARD
// ============================================================

class _OverviewCard
    extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _OverviewCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFE5EAE6),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color:
                  const Color(0xFFEAF3EC),
              borderRadius:
                  BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 16,
              color:
                  const Color(0xff0B6B2D),
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
                  style:
                      const TextStyle(
                    fontSize: 7.5,
                    color:
                        Color(0xFF858D88),
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  value,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
                  style:
                      const TextStyle(
                    fontSize: 9.5,
                    fontWeight:
                        FontWeight.w800,
                    color:
                        Color(0xFF303834),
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
// RECENT EARNING CARD
// ============================================================

class _RecentEarningCard
    extends StatelessWidget {
  final Map<String, dynamic> collection;
  final VoidCallback onTap;
  final bool isSinhala;

  const _RecentEarningCard({
    required this.collection,
    required this.onTap,
    required this.isSinhala,
  });

  double _number(dynamic value) {
    if (value == null) return 0;

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value
              .toString()
              .replaceAll(',', ''),
        ) ??
        0;
  }

  String _money(dynamic value) {
    return 'LKR ${_number(value).toStringAsFixed(2)}';
  }

  String _date(dynamic value) {
    if (value == null) {
      return '-';
    }

    try {
      final date =
          DateTime.parse(value.toString());

      const englishMonths = [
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

      const sinhalaMonths = [
        'ජන',
        'පෙබ',
        'මාර්',
        'අප්‍රේ',
        'මැයි',
        'ජූනි',
        'ජූලි',
        'අගෝ',
        'සැප්',
        'ඔක්',
        'නොවැ',
        'දෙසැ',
      ];

      final months =
          isSinhala
              ? sinhalaMonths
              : englishMonths;

      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
        return const Color(0xff0B6B2D);

      case 'rejected':
        return const Color(0xFFB42318);

      default:
        return const Color(0xFF9A6A00);
    }
  }

  Color _statusBg(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
        return const Color(0xFFEAF3EC);

      case 'rejected':
        return const Color(0xFFFDECEC);

      default:
        return const Color(0xFFFFF4D6);
    }
  }

  String _formatStatus(String status) {
    if (status.trim().isEmpty) {
      return isSinhala
          ? 'අපේක්ෂිතයි'
          : 'Pending';
    }

    switch (status.toLowerCase()) {
      case 'verified':
        return isSinhala
            ? 'තහවුරු කර ඇත'
            : 'Verified';

      case 'rejected':
        return isSinhala
            ? 'ප්‍රතික්ෂේප කර ඇත'
            : 'Rejected';

      case 'pending':
        return isSinhala
            ? 'අපේක්ෂිතයි'
            : 'Pending';

      default:
        return status[0].toUpperCase() +
            status.substring(1).toLowerCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final date =
        collection['collection_date'] ??
            collection['collectionDate'] ??
            collection['date'];

    final weight =
        collection['net_weight'] ??
            collection['netWeight'] ??
            collection['weight'];

    final amount =
        collection['estimated_value'] ??
            collection['estimatedValue'] ??
            collection['total_earnings'] ??
            collection['totalEarnings'] ??
            collection['net_amount'] ??
            collection['netAmount'] ??
            collection['amount'];

    final status =
        collection['status']?.toString() ??
            'pending';

    return Material(
      color: Colors.white,
      borderRadius:
          BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius:
            BorderRadius.circular(10),
        child: Container(
          padding:
              const EdgeInsets.all(11),
          decoration: BoxDecoration(
            borderRadius:
                BorderRadius.circular(10),
            border: Border.all(
              color:
                  const Color(0xFFE5EAE6),
            ),
            boxShadow: [
              BoxShadow(
                color:
                    Colors.black.withOpacity(
                  0.018,
                ),
                blurRadius: 4,
                offset:
                    const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color:
                      const Color(0xFFEAF3EC),
                  borderRadius:
                      BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.local_shipping_outlined,
                  color:
                      Color(0xff0B6B2D),
                  size: 18,
                ),
              ),

              const SizedBox(width: 9),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      _date(date),
                      style:
                          const TextStyle(
                        fontSize: 9.5,
                        fontWeight:
                            FontWeight.w800,
                        color:
                            Color(0xFF303834),
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      '${_number(weight).toStringAsFixed(1)} kg ${isSinhala ? 'තේ කොළ' : 'Tea Leaves'}',
                      style:
                          const TextStyle(
                        fontSize: 8,
                        color:
                            Color(0xFF7A837D),
                      ),
                    ),
                  ],
                ),
              ),

              Column(
                crossAxisAlignment:
                    CrossAxisAlignment.end,
                children: [
                  Text(
                    _money(amount),
                    style:
                        const TextStyle(
                      fontSize: 9.5,
                      fontWeight:
                          FontWeight.w800,
                      color:
                          Color(0xff0B6B2D),
                    ),
                  ),

                  const SizedBox(height: 4),

                  Container(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration:
                        BoxDecoration(
                      color:
                          _statusBg(status),
                      borderRadius:
                          BorderRadius.circular(
                        4,
                      ),
                    ),
                    child: Text(
                      _formatStatus(status),
                      style:
                          TextStyle(
                        fontSize: 7,
                        fontWeight:
                            FontWeight.w700,
                        color:
                            _statusColor(status),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 4),

              const Icon(
                Icons.chevron_right_rounded,
                size: 17,
                color:
                    Color(0xFFA1AAA4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MONTHLY BAR CHART PAINTER
// ============================================================

class _EarningsBarChartPainter
    extends CustomPainter {
  final List<_MonthlyEarning> data;
  final bool isSinhala;

  _EarningsBarChartPainter({
    required this.data,
    required this.isSinhala,
  });

  static const Color barColor =
      Color(0xFF72B889);

  static const Color grid =
      Color(0xFFEDF1EE);

  static const Color grey =
      Color(0xFF8A928D);

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    if (data.isEmpty) return;

    const left = 43.0;
    const right = 8.0;
    const top = 10.0;
    const bottom = 28.0;

    final width =
        size.width -
        left -
        right;

    final height =
        size.height -
        top -
        bottom;

    final maxValue =
        data.fold<double>(
      0,
      (value, item) =>
          math.max(
        value,
        item.amount,
      ),
    );

    final maxY =
        _niceMax(
      maxValue <= 0
          ? 100
          : maxValue,
    );

    final textPainter =
        TextPainter(
      textDirection:
          TextDirection.ltr,
    );

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;

    // ========================================================
    // GRID
    // ========================================================

    for (int i = 0; i <= 4; i++) {
      final ratio = i / 4;

      final y =
          top +
          height * ratio;

      canvas.drawLine(
        Offset(left, y),
        Offset(
          size.width - right,
          y,
        ),
        gridPaint,
      );

      final value =
          maxY -
          maxY * ratio;

      textPainter.text =
          TextSpan(
        text:
            _compact(value),
        style:
            const TextStyle(
          fontSize: 7,
          color: grey,
        ),
      );

      textPainter.layout();

      textPainter.paint(
        canvas,
        Offset(
          left -
              textPainter.width -
              6,
          y -
              textPainter.height /
                  2,
        ),
      );
    }

    // ========================================================
    // BARS
    // ========================================================

    final count = data.length;

    final slotWidth =
        width / count;

    final barWidth =
        math.min(
      34.0,
      slotWidth * .52,
    );

    for (int i = 0;
        i < count;
        i++) {
      final item = data[i];

      final centerX =
          left +
          slotWidth * i +
          slotWidth / 2;

      final ratio =
          maxY <= 0
              ? 0
              : item.amount /
                  maxY;

      final barHeight =
          ratio * height;

      final barTop =
          top +
          height -
          barHeight;

      final barLeft =
          centerX -
          barWidth / 2;

      final barRight =
          centerX +
          barWidth / 2;

      // ======================================================
      // BAR BACKGROUND
      // ======================================================

      final backgroundRect =
          RRect.fromRectAndRadius(
        Rect.fromLTRB(
          barLeft,
          top,
          barRight,
          top + height,
        ),
        const Radius.circular(6),
      );

      final backgroundPaint =
          Paint()
            ..color =
                const Color(0xFFF0F5F1);

      canvas.drawRRect(
        backgroundRect,
        backgroundPaint,
      );

      // ======================================================
      // ACTUAL BAR
      // ======================================================

      if (item.amount > 0) {
        final barRect =
            RRect.fromRectAndRadius(
          Rect.fromLTRB(
            barLeft,
            barTop,
            barRight,
            top + height,
          ),
          const Radius.circular(6),
        );

        final barPaint =
            Paint()
              ..color = barColor;

        canvas.drawRRect(
          barRect,
          barPaint,
        );
      }

      // ======================================================
      // VALUE ABOVE BAR
      // ======================================================

      if (item.amount > 0) {
        textPainter.text =
            TextSpan(
          text:
              _compactShort(
            item.amount,
          ),
          style:
              const TextStyle(
            fontSize: 7,
            fontWeight:
                FontWeight.w700,
            color: barColor,
          ),
        );

        textPainter.layout();

        final valueY =
            math.max(
          top,
          barTop -
              textPainter.height -
              4,
        );

        textPainter.paint(
          canvas,
          Offset(
            centerX -
                textPainter.width /
                    2,
            valueY,
          ),
        );
      }

      // ======================================================
      // MONTH LABEL
      // ======================================================

      textPainter.text =
          TextSpan(
        text: isSinhala
            ? item.sinhalaShortMonth
            : item.shortMonth,
        style:
            const TextStyle(
          fontSize: 8,
          color: grey,
          fontWeight:
              FontWeight.w500,
        ),
      );

      textPainter.layout();

      textPainter.paint(
        canvas,
        Offset(
          centerX -
              textPainter.width /
                  2,
          top +
              height +
              8,
        ),
      );
    }
  }

  // ==========================================================
  // NICE MAX
  // ==========================================================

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

    return (value / 1000000).ceil() *
        1000000;
  }

  // ==========================================================
  // COMPACT
  // ==========================================================

  String _compact(double value) {
    if (value >= 1000000) {
      return 'LKR ${(value / 1000000).toStringAsFixed(1)}M';
    }

    if (value >= 1000) {
      return 'LKR ${(value / 1000).toStringAsFixed(0)}K';
    }

    return 'LKR ${value.toStringAsFixed(0)}';
  }

  // ==========================================================
  // COMPACT SHORT
  // ==========================================================

  String _compactShort(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    }

    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }

    return value.toStringAsFixed(0);
  }

  @override
  bool shouldRepaint(
    covariant
        _EarningsBarChartPainter
            oldDelegate,
  ) {
    return oldDelegate.data != data ||
        oldDelegate.isSinhala != isSinhala;
  }
}

// ============================================================
// EARNINGS HISTORY
// ============================================================

class EarningsHistoryScreen
    extends StatelessWidget {
  final List<dynamic> collections;

  const EarningsHistoryScreen({
    super.key,
    required this.collections,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSinhala =
        LanguageService.instance.isSinhala;

    return Scaffold(
      backgroundColor:
          const Color(0xFFF7F9F7),

      appBar: AppBar(
        backgroundColor:
            const Color(0xff0B6B2D),
        elevation: 0,
        centerTitle: true,
        toolbarHeight: 54,

        iconTheme:
            const IconThemeData(
          color: Colors.white,
        ),

        title: Text(
          isSinhala
              ? 'ආදායම් ඉතිහාසය'
              : 'Earnings History',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),

      body: collections.isEmpty
          ? Center(
              child: Text(
                isSinhala
                    ? 'ආදායම් වාර්තා හමු නොවීය.'
                    : 'No earnings records found.',
                style: const TextStyle(
                  fontSize: 10,
                  color:
                      Color(0xFF7A837D),
                ),
              ),
            )
          : ListView.separated(
              physics:
                  const BouncingScrollPhysics(),

              padding:
                  const EdgeInsets.fromLTRB(
                12,
                10,
                12,
                20,
              ),

              itemCount:
                  collections.length,

              separatorBuilder:
                  (_, __) =>
                      const SizedBox(
                height: 9,
              ),

              itemBuilder: (_, index) {
                final raw =
                    collections[index];

                if (raw is! Map) {
                  return const SizedBox.shrink();
                }

                final collection =
                    Map<String, dynamic>.from(
                  raw,
                );

                return _RecentEarningCard(
                  collection:
                      collection,
                  isSinhala: isSinhala,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            EarningsDetailsScreen(
                          collection:
                              collection,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}