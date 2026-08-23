import 'package:flutter/material.dart';

class EarningsDetailsScreen extends StatelessWidget {
  final String amount;
  final String period;
  final String paymentDate;
  final String paidBy;
  final String paymentMethod;
  final String recordedBy;
  final String status;

  const EarningsDetailsScreen({
    super.key,
    required this.amount,
    required this.period,
    required this.paymentDate,
    required this.paidBy,
    required this.paymentMethod,
    required this.recordedBy,
    required this.status,
  });

  static const Color primaryGreen =
      Color(0xFF1B6237);

  static const Color darkGreen =
      Color(0xFF0F4C27);

  static const Color pageBg =
      Color(0xFFF7F9F7);

  static const Color borderColor =
      Color(0xFFE5EAE7);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,

      body: SafeArea(
        child: Column(
          children: [
            /* =================================================
               HEADER
            ================================================= */

            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(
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
                      Icons.arrow_back_ios_new_rounded,
                      size: 17,
                      color: Color(0xFF252B28),
                    ),
                  ),

                  const Expanded(
                    child: Text(
                      'Earnings Details',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF202623),
                      ),
                    ),
                  ),

                  const SizedBox(width: 48),
                ],
              ),
            ),

            /* =================================================
               CONTENT
            ================================================= */

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  14,
                  10,
                  14,
                  20,
                ),
                children: [
                  /* =============================================
                     MAIN DETAILS CARD
                  ============================================= */

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(11),
                      border: Border.all(
                        color: borderColor,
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
                    child: Column(
                      children: [
                        /* =========================================
                           GREEN HEADER
                        ========================================= */

                        Container(
                          width: double.infinity,
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration:
                              const BoxDecoration(
                            color: darkGreen,
                            borderRadius:
                                BorderRadius.vertical(
                              top: Radius.circular(11),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,
                                  children: [
                                    const Text(
                                      'Net Earnings',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight:
                                            FontWeight.w500,
                                        color:
                                            Colors.white70,
                                      ),
                                    ),

                                    const SizedBox(
                                      height: 3,
                                    ),

                                    Text(
                                      amount,
                                      style:
                                          const TextStyle(
                                        fontSize: 21,
                                        fontWeight:
                                            FontWeight.w800,
                                        color: Colors.white,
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
                                  color: Colors.white
                                      .withOpacity(0.18),
                                  borderRadius:
                                      BorderRadius
                                          .circular(5),
                                ),
                                child: Text(
                                  status,
                                  style:
                                      const TextStyle(
                                    fontSize: 9,
                                    fontWeight:
                                        FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        /* =========================================
                           DETAILS
                        ========================================= */

                        Padding(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 14,
                          ),
                          child: Column(
                            children: [
                              _DetailRow(
                                label:
                                    'For Collections',
                                value: period,
                              ),

                              _DetailRow(
                                label:
                                    'Payment Date',
                                value: paymentDate,
                              ),

                              _DetailRow(
                                label: 'Paid By',
                                value: paidBy,
                              ),

                              _DetailRow(
                                label:
                                    'Payment Method',
                                value:
                                    paymentMethod,
                              ),

                              _DetailRow(
                                label: 'Recorded By',
                                value: recordedBy,
                                showDivider: false,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  /* =============================================
                     INFORMATION
                  ============================================= */

                  Container(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color:
                          const Color(0xFFF1F7F2),
                      borderRadius:
                          BorderRadius.circular(10),
                      border: Border.all(
                        color:
                            const Color(0xFFE2ECE5),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: primaryGreen,
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            status == 'Paid'
                                ? 'Payment has been marked as Paid.\nThank you!'
                                : 'This earning is currently marked as Pending.',
                            style: const TextStyle(
                              fontSize: 10,
                              height: 1.45,
                              color:
                                  Color(0xFF475467),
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
}

/* =========================================================
   DETAIL ROW
========================================================= */

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showDivider;

  const _DetailRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.symmetric(
        vertical: 11,
      ),

      decoration: BoxDecoration(
        border: showDivider
            ? const Border(
                bottom: BorderSide(
                  color: Color(0xFFEDF0ED),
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
              fontWeight: FontWeight.w500,
              color: Color(0xFF7A837E),
            ),
          ),

          const SizedBox(height: 3),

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