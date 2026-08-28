import 'package:flutter/material.dart';

class EarningsDetailsScreen
    extends StatelessWidget {
  final Map<String, dynamic> collection;

  const EarningsDetailsScreen({
    super.key,
    required this.collection,
  });

  static const Color primaryGreen =
      Color(0xFF1B6237);

  static const Color darkGreen =
      Color(0xFF0F4C27);

  static const Color pageBg =
      Color(0xFFF7F9F7);

  static const Color borderColor =
      Color(0xFFE5EAE7);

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

    if (raw.isEmpty) return '-';

    try {
      final date = DateTime.parse(raw);

      const months = [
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

      return '${date.day} '
          '${months[date.month - 1]} '
          '${date.year}';
    } catch (_) {
      return raw;
    }
  }

  Color _statusColor(
    String status,
  ) {
    switch (status.toLowerCase()) {
      case 'verified':
        return primaryGreen;

      case 'pending':
        return const Color(0xFF9A6A00);

      case 'rejected':
        return const Color(0xFFB42318);

      default:
        return const Color(0xFF707A74);
    }
  }

  Color _statusBackground(
    String status,
  ) {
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

  String _capitalize(String value) {
    if (value.isEmpty) return 'Pending';

    return value[0].toUpperCase() +
        value.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final collectionId =
        collection['collection_id']
                ?.toString() ??
            '-';

    final status =
        collection['status']
                ?.toString() ??
            'pending';

    final collectionDate =
        collection['collection_date'];

    final grossWeight =
        collection['gross_weight'];

    final bagCount =
        collection['bag_count'];

    final bagDeduction =
        collection['bag_deduction'];

    final otherDeduction =
        collection['other_deduction'];

    final totalDeduction =
        collection['total_deduction'];

    final netWeight =
        collection['net_weight'];

    final rate =
        collection['rate'];

    final estimatedValue =
        collection['estimated_value'];

    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Column(
          children: [
            // =================================================
            // HEADER
            // =================================================

            Container(
              color: Colors.white,
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 6,
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons
                          .arrow_back_ios_new_rounded,
                      size: 17,
                      color:
                          Color(0xFF252B28),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Collection Earnings',
                      textAlign:
                          TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight:
                            FontWeight.w700,
                        color:
                            Color(0xFF202623),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // =================================================
            // CONTENT
            // =================================================

            Expanded(
              child: ListView(
                padding:
                    const EdgeInsets.fromLTRB(
                  14,
                  10,
                  14,
                  20,
                ),
                children: [
                  Container(
                    decoration:
                        BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(
                        11,
                      ),
                      border: Border.all(
                        color:
                            borderColor,
                      ),
                    ),
                    child: Column(
                      children: [
                        // GREEN HEADER
                        Container(
                          width:
                              double.infinity,
                          padding:
                              const EdgeInsets
                                  .symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration:
                              const BoxDecoration(
                            color:
                                darkGreen,
                            borderRadius:
                                BorderRadius
                                    .vertical(
                              top:
                                  Radius.circular(
                                11,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child:
                                    Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,
                                  children: [
                                    const Text(
                                      'Collection Earnings',
                                      style:
                                          TextStyle(
                                        fontSize:
                                            10,
                                        fontWeight:
                                            FontWeight
                                                .w500,
                                        color:
                                            Colors
                                                .white70,
                                      ),
                                    ),
                                    const SizedBox(
                                        height: 3),
                                    Text(
                                      _money(
                                        estimatedValue,
                                      ),
                                      style:
                                          const TextStyle(
                                        fontSize:
                                            21,
                                        fontWeight:
                                            FontWeight
                                                .w800,
                                        color:
                                            Colors
                                                .white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding:
                                    const EdgeInsets
                                        .symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration:
                                    BoxDecoration(
                                  color: Colors
                                      .white
                                      .withOpacity(
                                    0.18,
                                  ),
                                  borderRadius:
                                      BorderRadius
                                          .circular(
                                    5,
                                  ),
                                ),
                                child: Text(
                                  _capitalize(
                                    status,
                                  ),
                                  style:
                                      const TextStyle(
                                    fontSize: 9,
                                    fontWeight:
                                        FontWeight
                                            .w700,
                                    color:
                                        Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // DETAILS
                        Padding(
                          padding:
                              const EdgeInsets
                                  .symmetric(
                            horizontal: 14,
                          ),
                          child: Column(
                            children: [
                              _DetailRow(
                                label:
                                    'Collection ID',
                                value:
                                    collectionId,
                              ),
                              _DetailRow(
                                label:
                                    'Collection Date',
                                value:
                                    _date(
                                  collectionDate,
                                ),
                              ),
                              _DetailRow(
                                label:
                                    'Gross Weight',
                                value:
                                    '${_number(grossWeight).toStringAsFixed(2)} kg',
                              ),
                              _DetailRow(
                                label:
                                    'Bag Count',
                                value:
                                    '${bagCount ?? 0}',
                              ),
                              _DetailRow(
                                label:
                                    'Bag Deduction',
                                value:
                                    '${_number(bagDeduction).toStringAsFixed(2)} kg',
                              ),
                              _DetailRow(
                                label:
                                    'Other Deduction',
                                value:
                                    '${_number(otherDeduction).toStringAsFixed(2)} kg',
                              ),
                              _DetailRow(
                                label:
                                    'Total Deduction',
                                value:
                                    '${_number(totalDeduction).toStringAsFixed(2)} kg',
                              ),
                              _DetailRow(
                                label:
                                    'Net Weight',
                                value:
                                    '${_number(netWeight).toStringAsFixed(2)} kg',
                              ),
                              _DetailRow(
                                label: 'Rate',
                                value:
                                    '${_money(rate)} / kg',
                              ),
                              _DetailRow(
                                label:
                                    'Estimated Value',
                                value:
                                    _money(
                                  estimatedValue,
                                ),
                                showDivider:
                                    false,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // STATUS
                  Container(
                    padding:
                        const EdgeInsets
                            .symmetric(
                      horizontal: 13,
                      vertical: 12,
                    ),
                    decoration:
                        BoxDecoration(
                      color:
                          _statusBackground(
                        status,
                      ),
                      borderRadius:
                          BorderRadius.circular(
                        10,
                      ),
                      border: Border.all(
                        color:
                            _statusColor(
                          status,
                        ).withOpacity(
                          0.15,
                        ),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        Icon(
                          status.toLowerCase() ==
                                  'verified'
                              ? Icons
                                  .check_circle_outline_rounded
                              : status.toLowerCase() ==
                                      'rejected'
                                  ? Icons
                                      .cancel_outlined
                                  : Icons
                                      .schedule_rounded,
                          size: 18,
                          color:
                              _statusColor(
                            status,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _statusMessage(
                              status,
                            ),
                            style:
                                const TextStyle(
                              fontSize: 10,
                              height: 1.45,
                              color:
                                  Color(
                                0xFF475467,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _statusMessage(
    String status,
  ) {
    switch (status.toLowerCase()) {
      case 'verified':
        return 'This collection has been verified. The estimated value is included in your earnings summary.';

      case 'rejected':
        return 'This collection has been rejected and is not included in your earnings summary.';

      case 'pending':
        return 'This collection is currently pending verification. It will be included in your earnings after verification.';

      default:
        return 'Collection status: $status';
    }
  }
}

// ============================================================
// DETAIL ROW
// ============================================================

class _DetailRow
    extends StatelessWidget {
  final String label;
  final String value;
  final bool showDivider;

  const _DetailRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.symmetric(
        vertical: 11,
      ),
      decoration: BoxDecoration(
        border:
            showDivider
                ? const Border(
                    bottom: BorderSide(
                      color:
                          Color(0xFFEDF0ED),
                    ),
                  )
                : null,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight:
                  FontWeight.w500,
              color:
                  Color(0xFF7A837E),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight:
                  FontWeight.w700,
              color:
                  Color(0xFF303834),
            ),
          ),
        ],
      ),
    );
  }
}