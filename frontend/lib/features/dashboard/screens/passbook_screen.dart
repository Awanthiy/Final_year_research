import 'package:flutter/material.dart';

import '../../../core/services/farmer_service.dart';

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
  // ==========================================================
  // COLORS
  // ==========================================================

  static const Color primaryGreen = Color(0xff0B6B2D);
  static const Color pageBackground = Color(0xffF7F9F7);
  static const Color cardBorder = Color(0xffE4E9E5);
  static const Color lightGreen = Color(0xffEAF3EC);
  static const Color textDark = Color(0xff27322C);
  static const Color textMuted = Color(0xff667085);

  // ==========================================================
  // STATE
  // ==========================================================

  bool isLoading = true;

  String? errorMessage;

  Map<String, dynamic> summary = {};

  List<dynamic> collections = [];

  // 0 = Week
  // 1 = Month
  // 2 = Year
  int selectedTab = 1;

  // ==========================================================
  // INIT
  // ==========================================================

  @override
  void initState() {
    super.initState();
    _loadPassbook();
  }

  // ==========================================================
  // LOAD PASSBOOK
  // ==========================================================

  Future<void> _loadPassbook() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final result = await FarmerService.getPassbook();

      if (!mounted) return;

      if (result['success'] == true) {
        setState(() {
          summary = Map<String, dynamic>.from(
            result['summary'] ?? {},
          );

          collections = List<dynamic>.from(
            result['collections'] ?? [],
          );

          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          errorMessage =
              result['message']?.toString() ??
              'Failed to load passbook.';
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage =
            'Unable to load passbook. Please try again.';
      });
    }
  }

  // ==========================================================
  // FILTER COLLECTIONS
  // ==========================================================

  List<dynamic> get filteredCollections {
    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    return collections.where((item) {
      final rawDate = item['collection_date'];

      if (rawDate == null) {
        return false;
      }

      final parsedDate = DateTime.tryParse(
        rawDate.toString(),
      );

      if (parsedDate == null) {
        return false;
      }

      final collectionDate = DateTime(
        parsedDate.year,
        parsedDate.month,
        parsedDate.day,
      );

      // ======================================================
      // WEEK
      // ======================================================

      if (selectedTab == 0) {
        final daysFromMonday = today.weekday - 1;

        final startOfWeek = today.subtract(
          Duration(days: daysFromMonday),
        );

        final endOfWeek = startOfWeek.add(
          const Duration(days: 6),
        );

        return !collectionDate.isBefore(startOfWeek) &&
            !collectionDate.isAfter(endOfWeek);
      }

      // ======================================================
      // MONTH
      // ======================================================

      if (selectedTab == 1) {
        return collectionDate.year == now.year &&
            collectionDate.month == now.month;
      }

      // ======================================================
      // YEAR
      // ======================================================

      return collectionDate.year == now.year;
    }).toList();
  }

  // ==========================================================
  // FILTERED SUMMARY
  // ==========================================================

  Map<String, double> get calculatedSummary {
    double totalWeight = 0;
    double totalEarnings = 0;
    double totalDeductions = 0;

    for (final item in filteredCollections) {
      totalWeight +=
          double.tryParse(
            item['net_weight']?.toString() ?? '0',
          ) ??
          0;

      totalEarnings +=
          double.tryParse(
            item['estimated_value']?.toString() ?? '0',
          ) ??
          0;

      totalDeductions +=
          double.tryParse(
            item['total_deduction']?.toString() ?? '0',
          ) ??
          0;
    }

    return {
      'weight': totalWeight,
      'earnings': totalEarnings,
      'deductions': totalDeductions,
      'net': totalEarnings - totalDeductions,
    };
  }

  // ==========================================================
  // NUMBER FORMAT
  // ==========================================================

  String _formatNumber(
    dynamic value, {
    int decimals = 2,
  }) {
    final number =
        double.tryParse(
          value?.toString() ?? '0',
        ) ??
        0;

    return number.toStringAsFixed(decimals);
  }

  // ==========================================================
  // MONEY FORMAT
  // ==========================================================

  String _formatMoney(dynamic value) {
    final number =
        double.tryParse(
          value?.toString() ?? '0',
        ) ??
        0;

    return 'LKR ${number.toStringAsFixed(2)}';
  }

  // ==========================================================
  // PERIOD NAME
  // ==========================================================

  String get selectedPeriodName {
    switch (selectedTab) {
      case 0:
        return 'This Week';

      case 1:
        return 'This Month';

      case 2:
        return 'This Year';

      default:
        return 'This Month';
    }
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      body: SafeArea(
        child: Column(
          children: [
            // ==================================================
            // HEADER
            // ==================================================

            _buildHeader(),

            // ==================================================
            // CONTENT
            // ==================================================

            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: primaryGreen,
                      ),
                    )
                  : errorMessage != null
                      ? _buildError()
                      : RefreshIndicator(
                          color: primaryGreen,
                          onRefresh: _loadPassbook,
                          child: ListView(
                            physics:
                                const AlwaysScrollableScrollPhysics(),
                            padding:
                                const EdgeInsets.fromLTRB(
                              14,
                              12,
                              14,
                              24,
                            ),
                            children: [
                              // ==============================================
                              // WEEK / MONTH / YEAR
                              // ==============================================

                              _buildPeriodTabs(),

                              const SizedBox(height: 14),

                              // ==============================================
                              // SUMMARY
                              // ==============================================

                              _buildSummaryCard(),

                              const SizedBox(height: 16),

                              // ==============================================
                              // COLLECTIONS TITLE
                              // ==============================================

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Collection History',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight:
                                          FontWeight.w700,
                                      color: textDark,
                                    ),
                                  ),
                                  Text(
                                    '${filteredCollections.length} records',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: textMuted,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 9),

                              // ==============================================
                              // COLLECTION CARDS
                              // ==============================================

                              if (filteredCollections.isEmpty)
                                _buildEmptyState()
                              else
                                ...filteredCollections.map(
                                  (item) {
                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(
                                        bottom: 10,
                                      ),
                                      child:
                                          _CollectionRecordCard(
                                        collection:
                                            Map<String,
                                                dynamic>.from(
                                          item,
                                        ),
                                        onTap: () {
                                          widget
                                              .onCollectionTap
                                              ?.call();
                                        },
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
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
      width: double.infinity,
      color: primaryGreen,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 15,
      ),
      child: const Text(
        'Digital Passbook',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  // ==========================================================
  // PERIOD TABS
  // ==========================================================

  Widget _buildPeriodTabs() {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: cardBorder,
        ),
      ),
      child: Row(
        children: [
          _buildTab(
            index: 0,
            title: 'Week',
          ),
          _buildTab(
            index: 1,
            title: 'Month',
          ),
          _buildTab(
            index: 2,
            title: 'Year',
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // TAB
  // ==========================================================

  Widget _buildTab({
    required int index,
    required String title,
  }) {
    final bool isSelected = selectedTab == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (selectedTab == index) return;

          setState(() {
            selectedTab = index;
          });
        },
        child: AnimatedContainer(
          duration:
              const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? primaryGreen
                : Colors.transparent,
            borderRadius:
                BorderRadius.circular(7),
          ),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isSelected
                  ? Colors.white
                  : textMuted,
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // SUMMARY CARD
  // ==========================================================

  Widget _buildSummaryCard() {
    final data = calculatedSummary;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(10),
        border: Border.all(
          color: cardBorder,
        ),
      ),
      child: Column(
        children: [
          // ==================================================
          // SUMMARY HEADER
          // ==================================================

          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            decoration:
                const BoxDecoration(
              color: lightGreen,
              borderRadius:
                  BorderRadius.vertical(
                top: Radius.circular(10),
              ),
            ),
            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Summary',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        FontWeight.w700,
                    color: textDark,
                  ),
                ),
                Text(
                  selectedPeriodName,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight:
                        FontWeight.w600,
                    color: primaryGreen,
                  ),
                ),
              ],
            ),
          ),

          // ==================================================
          // TOTAL WEIGHT
          // ==================================================

          _SummaryRow(
            label: 'Total Weight',
            value:
                '${_formatNumber(data['weight'])} kg',
          ),

          // ==================================================
          // TOTAL EARNINGS
          // ==================================================

          _SummaryRow(
            label: 'Total Earnings',
            value:
                _formatMoney(data['earnings']),
          ),

          // ==================================================
          // TOTAL DEDUCTIONS
          // ==================================================

          _SummaryRow(
            label: 'Total Deductions',
            value:
                _formatMoney(data['deductions']),
          ),

          // ==================================================
          // NET AMOUNT
          // ==================================================

          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            decoration:
                const BoxDecoration(
              color: lightGreen,
              borderRadius:
                  BorderRadius.vertical(
                bottom: Radius.circular(10),
              ),
            ),
            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Net Amount',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        FontWeight.w700,
                    color: textDark,
                  ),
                ),
                Text(
                  _formatMoney(data['net']),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight:
                        FontWeight.w800,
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
  // ERROR
  // ==========================================================

  Widget _buildError() {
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
              size: 44,
              color: Colors.redAccent,
            ),

            const SizedBox(height: 12),

            Text(
              errorMessage ??
                  'Something went wrong.',
              textAlign:
                  TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color:
                    Color(0xff424A45),
              ),
            ),

            const SizedBox(height: 14),

            ElevatedButton.icon(
              onPressed:
                  _loadPassbook,
              icon: const Icon(
                Icons.refresh_rounded,
                size: 18,
              ),
              label:
                  const Text('Retry'),
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    primaryGreen,
                foregroundColor:
                    Colors.white,
                elevation: 0,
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

  // ==========================================================
  // EMPTY STATE
  // ==========================================================

  Widget _buildEmptyState() {
    String message;

    if (selectedTab == 0) {
      message =
          'No collections found this week';
    } else if (selectedTab == 1) {
      message =
          'No collections found this month';
    } else {
      message =
          'No collections found this year';
    }

    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(10),
        border: Border.all(
          color: cardBorder,
        ),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            size: 40,
            color: Color(0xff7A857E),
          ),

          const SizedBox(height: 10),

          Text(
            message,
            textAlign:
                TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight:
                  FontWeight.w600,
              color:
                  Color(0xff424A45),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SUMMARY ROW
// ============================================================

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 8,
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              color:
                  Color(0xff424A45),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight:
                  FontWeight.w700,
              color:
                  Color(0xff303834),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// COLLECTION RECORD CARD
// ============================================================

class _CollectionRecordCard
    extends StatelessWidget {
  final Map<String, dynamic> collection;
  final VoidCallback onTap;

  const _CollectionRecordCard({
    required this.collection,
    required this.onTap,
  });

  // ==========================================================
  // NUMBER
  // ==========================================================

  String _number(
    dynamic value, {
    int decimals = 2,
  }) {
    final number =
        double.tryParse(
          value?.toString() ?? '0',
        ) ??
        0;

    return number.toStringAsFixed(
      decimals,
    );
  }

  // ==========================================================
  // MONEY
  // ==========================================================

  String _money(dynamic value) {
    final number =
        double.tryParse(
          value?.toString() ?? '0',
        ) ??
        0;

    return 'LKR ${number.toStringAsFixed(2)}';
  }

  // ==========================================================
  // DATE
  // ==========================================================

  String _date(dynamic value) {
    if (value == null) {
      return '-';
    }

    final date =
        DateTime.tryParse(
      value.toString(),
    );

    if (date == null) {
      return value.toString();
    }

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

    return '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} '
        '${date.year}';
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final status =
        collection['status']
                ?.toString()
                .toLowerCase() ??
            'pending';

    final grossWeight =
        double.tryParse(
              collection['gross_weight']
                      ?.toString() ??
                  '0',
            ) ??
            0;

    final totalDeduction =
        double.tryParse(
              collection['total_deduction']
                      ?.toString() ??
                  '0',
            ) ??
            0;

    final netWeight =
        double.tryParse(
              collection['net_weight']
                      ?.toString() ??
                  '0',
            ) ??
            0;

    final rate =
        double.tryParse(
              collection['rate']
                      ?.toString() ??
                  '0',
            ) ??
            0;

    final estimatedValue =
        double.tryParse(
              collection['estimated_value']
                      ?.toString() ??
                  '0',
            ) ??
            0;

    // ========================================================
    // STATUS
    // ========================================================

    String statusText;
    Color statusBackground;
    Color statusColor;

    if (status == 'verified') {
      statusText = 'Verified';
      statusBackground =
          const Color(0xffDDEEDF);
      statusColor =
          const Color(0xff0B6B2D);
    } else if (status == 'rejected') {
      statusText = 'Rejected';
      statusBackground =
          const Color(0xffF8E1E1);
      statusColor = Colors.red;
    } else {
      statusText = 'Pending';
      statusBackground =
          const Color(0xffFFF0D6);
      statusColor =
          const Color(0xff9A6A00);
    }

    // ========================================================
    // CARD
    // ========================================================

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius:
            BorderRadius.circular(10),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(10),
            border: Border.all(
              color:
                  const Color(0xffE4E9E5),
            ),
            boxShadow: [
              BoxShadow(
                color:
                    Colors.black.withOpacity(
                  0.025,
                ),
                blurRadius: 5,
                offset:
                    const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // ==================================================
              // CARD HEADER
              // ==================================================

              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration:
                    const BoxDecoration(
                  color:
                      Color(0xffEAF3EC),
                  borderRadius:
                      BorderRadius.vertical(
                    top:
                        Radius.circular(10),
                  ),
                ),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,
                  children: [
                    Text(
                      _date(
                        collection[
                            'collection_date'],
                      ),
                      style:
                          const TextStyle(
                        fontSize: 11,
                        fontWeight:
                            FontWeight.w700,
                        color:
                            Color(0xff0B6B2D),
                      ),
                    ),

                    Container(
                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration:
                          BoxDecoration(
                        color:
                            statusBackground,
                        borderRadius:
                            BorderRadius
                                .circular(4),
                      ),
                      child: Text(
                        statusText,
                        style:
                            TextStyle(
                          fontSize: 8.5,
                          fontWeight:
                              FontWeight.w700,
                          color:
                              statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ==================================================
              // CARD BODY
              // ==================================================

              Padding(
                padding:
                    const EdgeInsets.fromLTRB(
                  14,
                  10,
                  10,
                  12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          _RecordRow(
                            label:
                                'Gross Weight',
                            value:
                                '${_number(grossWeight)} kg',
                          ),

                          _RecordRow(
                            label:
                                'Deductions',
                            value:
                                '${_number(totalDeduction)} kg',
                          ),

                          _RecordRow(
                            label:
                                'Net Weight',
                            value:
                                '${_number(netWeight)} kg',
                          ),

                          _RecordRow(
                            label: 'Rate',
                            value:
                                '${_money(rate)}/kg',
                          ),

                          _RecordRow(
                            label: 'Amount',
                            value:
                                _money(
                              estimatedValue,
                            ),
                            highlight: true,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      width: 8,
                    ),

                    const Icon(
                      Icons
                          .chevron_right_rounded,
                      size: 22,
                      color:
                          Color(0xff555E58),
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

class _RecordRow
    extends StatelessWidget {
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
      padding:
          const EdgeInsets.symmetric(
        vertical: 3,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style:
                  const TextStyle(
                fontSize: 9.5,
                color:
                    Color(0xff424A45),
              ),
            ),
          ),

          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight:
                    FontWeight.w700,
                color: highlight
                    ? const Color(
                        0xff0B6B2D,
                      )
                    : const Color(
                        0xff303834,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}