import 'package:flutter/material.dart';

import '../../../core/services/farmer_service.dart';

class PassbookScreen extends StatefulWidget {
  final VoidCallback? onCollectionTap;

  const PassbookScreen({
    super.key,
    this.onCollectionTap,
  });

  @override
  State<PassbookScreen> createState() =>
      _PassbookScreenState();
}

class _PassbookScreenState
    extends State<PassbookScreen> {
  static const Color primaryGreen =
      Color(0xFF1B6237);

  static const Color pageBg =
      Color(0xFFF7F9F7);

  static const Color borderColor =
      Color(0xFFE4E9E5);

  static const Color lightGreen =
      Color(0xFFEAF3EC);

  bool isLoading = true;

  String? errorMessage;

  Map<String, dynamic> summary = {};

  List<dynamic> collections = [];

  DateTime? selectedStartDate;
  DateTime? selectedEndDate;

  @override
  void initState() {
    super.initState();
    _loadPassbook();
  }

  // ==========================================================
  // LOAD PASSBOOK
  // ==========================================================

  Future<void> _loadPassbook() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final result =
        await FarmerService.getPassbook();

    if (!mounted) return;

    if (result['success'] == true) {
      setState(() {
        summary =
            Map<String, dynamic>.from(
          result['summary'] ?? {},
        );

        collections =
            List<dynamic>.from(
          result['collections'] ?? [],
        );

        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;

        errorMessage =
            result['message'] ??
            'Failed to load passbook';
      });
    }
  }

  // ==========================================================
  // FORMAT NUMBER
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
  // FORMAT MONEY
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
  // FORMAT DATE
  // ==========================================================

  String _formatDate(dynamic value) {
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

    return '${date.day.toString().padLeft(2, '0')} '
        '${_monthName(date.month)} '
        '${date.year}';
  }

  String _monthName(int month) {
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

  // ==========================================================
  // DATE RANGE
  // ==========================================================

  String get _dateRangeText {
    if (selectedStartDate == null ||
        selectedEndDate == null) {
      return 'All Collection Records';
    }

    return '${selectedStartDate!.day.toString().padLeft(2, '0')} '
        '${_monthName(selectedStartDate!.month)} '
        '${selectedStartDate!.year} - '
        '${selectedEndDate!.day.toString().padLeft(2, '0')} '
        '${_monthName(selectedEndDate!.month)} '
        '${selectedEndDate!.year}';
  }

  // ==========================================================
  // FILTERED COLLECTIONS
  // ==========================================================

  List<dynamic> get filteredCollections {
    if (selectedStartDate == null ||
        selectedEndDate == null) {
      return collections;
    }

    return collections.where((item) {
      final date =
          DateTime.tryParse(
        item['collection_date']?.toString() ??
            '',
      );

      if (date == null) return false;

      final onlyDate = DateTime(
        date.year,
        date.month,
        date.day,
      );

      return !onlyDate.isBefore(
            selectedStartDate!,
          ) &&
          !onlyDate.isAfter(
            selectedEndDate!,
          );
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
            item['net_weight']?.toString() ??
                '0',
          ) ??
          0;

      totalEarnings +=
          double.tryParse(
            item['estimated_value']?.toString() ??
                '0',
          ) ??
          0;

      totalDeductions +=
          double.tryParse(
            item['total_deduction']?.toString() ??
                '0',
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
                            padding:
                                const EdgeInsets.fromLTRB(
                              14,
                              8,
                              14,
                              16,
                            ),
                            children: [
                              _buildDateSelector(),

                              const SizedBox(
                                height: 12,
                              ),

                              _buildSummaryCard(),

                              const SizedBox(
                                height: 14,
                              ),

                              const Text(
                                'Collection Records',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight:
                                      FontWeight.w700,
                                  color:
                                      Color(0xFF27322C),
                                ),
                              ),

                              const SizedBox(
                                height: 8,
                              ),

                              if (filteredCollections
                                  .isEmpty)
                                _buildEmptyState()
                              else
                                ...filteredCollections
                                    .map(
                                  (item) =>
                                      Padding(
                                    padding:
                                        const EdgeInsets
                                            .only(
                                      bottom: 10,
                                    ),
                                    child:
                                        _CollectionRecordCard(
                                      collection:
                                          item,
                                      onTap: () {
                                        widget
                                            .onCollectionTap
                                            ?.call();
                                      },
                                    ),
                                  ),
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
      color: Colors.white,
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
      child: Row(
        children: [
          const SizedBox(width: 48),

          const Expanded(
            child: Text(
              'Digital Passbook',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF202623),
              ),
            ),
          ),

          SizedBox(
            width: 48,
            child: IconButton(
              onPressed: () {
                // PDF download can be added later
              },
              tooltip: 'Download Statement',
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.download_rounded,
                size: 20,
                color: primaryGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // DATE SELECTOR
  // ==========================================================

  Widget _buildDateSelector() {
    return InkWell(
      onTap: _selectDateRange,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        height: 48,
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
        child: Row(
          children: [
            const Icon(
              Icons.calendar_month_outlined,
              size: 18,
              color: Color(0xFF57625B),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Text(
                _dateRangeText,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF303834),
                ),
              ),
            ),

            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20,
              color: Color(0xFF5C655F),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // DATE PICKER
  // ==========================================================

  Future<void> _selectDateRange() async {
    final now = DateTime.now();

    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(
        now.year + 1,
        12,
        31,
      ),
      initialDateRange:
          selectedStartDate != null &&
                  selectedEndDate != null
              ? DateTimeRange(
                  start: selectedStartDate!,
                  end: selectedEndDate!,
                )
              : null,
    );

    if (range == null) return;

    setState(() {
      selectedStartDate = DateTime(
        range.start.year,
        range.start.month,
        range.start.day,
      );

      selectedEndDate = DateTime(
        range.end.year,
        range.end.month,
        range.end.day,
      );
    });
  }

  // ==========================================================
  // SUMMARY CARD
  // ==========================================================

  Widget _buildSummaryCard() {
    final data = calculatedSummary;

    return Container(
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
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            decoration: const BoxDecoration(
              color: lightGreen,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(10),
              ),
            ),
            child: const Text(
              'Summary',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF27322C),
              ),
            ),
          ),

          _SummaryRow(
            label: 'Total Weight',
            value:
                '${_formatNumber(data['weight'])} kg',
          ),

          _SummaryRow(
            label: 'Total Earnings',
            value:
                _formatMoney(data['earnings']),
          ),

          _SummaryRow(
            label: 'Total Deductions',
            value:
                _formatMoney(data['deductions']),
          ),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            decoration: const BoxDecoration(
              color: lightGreen,
              borderRadius: BorderRadius.vertical(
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
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF27322C),
                  ),
                ),

                Text(
                  _formatMoney(data['net']),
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
  // ERROR
  // ==========================================================

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 42,
              color: Colors.redAccent,
            ),

            const SizedBox(height: 12),

            Text(
              errorMessage ?? 'Something went wrong',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF424A45),
              ),
            ),

            const SizedBox(height: 14),

            ElevatedButton.icon(
              onPressed: _loadPassbook,
              icon: const Icon(
                Icons.refresh_rounded,
                size: 18,
              ),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // EMPTY
  // ==========================================================

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 38,
            color: Color(0xFF7A857E),
          ),

          SizedBox(height: 10),

          Text(
            'No collection records found',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF424A45),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================================
// SUMMARY ROW
// ==========================================================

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
      padding: const EdgeInsets.symmetric(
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
              color: Color(0xFF424A45),
            ),
          ),

          Text(
            value,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF303834),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================================
// COLLECTION RECORD CARD
// ==========================================================

class _CollectionRecordCard
    extends StatelessWidget {
  final Map<String, dynamic> collection;
  final VoidCallback onTap;

  const _CollectionRecordCard({
    required this.collection,
    required this.onTap,
  });

  String _number(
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

  String _money(dynamic value) {
    final number =
        double.tryParse(
          value?.toString() ?? '0',
        ) ??
        0;

    return 'LKR ${number.toStringAsFixed(2)}';
  }

  String _date(dynamic value) {
    if (value == null) return '-';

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

    final bagDeduction =
        double.tryParse(
              collection['bag_deduction']
                      ?.toString() ??
                  '0',
            ) ??
            0;

    final otherDeduction =
        double.tryParse(
              collection['other_deduction']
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

    String statusText;

    if (status == 'verified') {
      statusText = 'Verified';
    } else if (status == 'rejected') {
      statusText = 'Rejected';
    } else {
      statusText = 'Pending';
    }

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
                  const Color(0xFFE4E9E5),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black
                    .withOpacity(0.025),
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
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration:
                    const BoxDecoration(
                  color:
                      Color(0xFFEAF3EC),
                  borderRadius:
                      BorderRadius.vertical(
                    top: Radius.circular(10),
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
                            Color(0xFF1B6237),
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
                            status == 'verified'
                                ? const Color(
                                    0xFFDDEEDF,
                                  )
                                : status ==
                                        'rejected'
                                    ? const Color(
                                        0xFFF8E1E1,
                                      )
                                    : const Color(
                                        0xFFFFF0D6,
                                      ),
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
                              status ==
                                      'verified'
                                  ? const Color(
                                      0xFF1B6237,
                                    )
                                  : status ==
                                          'rejected'
                                      ? Colors
                                          .red
                                      : const Color(
                                          0xFF9A6A00,
                                        ),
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
                            label:
                                'Rate',
                            value:
                                '${_money(rate)}/kg',
                          ),

                          _RecordRow(
                            label:
                                'Amount',
                            value:
                                _money(
                              estimatedValue,
                            ),
                            highlight: true,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    const Icon(
                      Icons
                          .chevron_right_rounded,
                      size: 22,
                      color:
                          Color(0xFF555E58),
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

// ==========================================================
// RECORD ROW
// ==========================================================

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
              style: const TextStyle(
                fontSize: 9.5,
                color:
                    Color(0xFF424A45),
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
                        0xFF1B6237,
                      )
                    : const Color(
                        0xFF303834,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}