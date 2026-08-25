import 'package:flutter/material.dart';
import 'earnings_details_screen.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() =>
      _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  static const Color primaryGreen =
      Color(0xFF1B6237);

  static const Color pageBg =
      Color(0xFFF7F9F7);

  static const Color lightGreen =
      Color(0xFFEAF3EC);

  static const Color borderColor =
      Color(0xFFE4E9E5);

  int _selectedTab = 0;

  final List<_HistoryItem> _historyItems = const [
    _HistoryItem(
      day: '15',
      month: 'May',
      year: '2024',
      title: 'Earnings for collections',
      period: '01 May - 15 May 2024',
      paymentDate: '15 May 2024',
      amount: 'LKR 5,250.00',
      status: 'Paid',
      paidBy: 'Green Valley Collection Center',
      paymentMethod: 'Cash',
      recordedBy: 'S. Perera (Collector)',
    ),

    _HistoryItem(
      day: '30',
      month: 'Apr',
      year: '2024',
      title: 'Earnings for collections',
      period: '16 Apr - 30 Apr 2024',
      paymentDate: '30 Apr 2024',
      amount: 'LKR 12,450.00',
      status: 'Paid',
      paidBy: 'Green Valley Collection Center',
      paymentMethod: 'Cash',
      recordedBy: 'S. Perera (Collector)',
    ),

    _HistoryItem(
      day: '15',
      month: 'Apr',
      year: '2024',
      title: 'Earnings for collections',
      period: '01 Apr - 15 Apr 2024',
      paymentDate: '15 Apr 2024',
      amount: 'LKR 10,500.00',
      status: 'Paid',
      paidBy: 'Green Valley Collection Center',
      paymentMethod: 'Cash',
      recordedBy: 'S. Perera (Collector)',
    ),

    _HistoryItem(
      day: '31',
      month: 'Mar',
      year: '2024',
      title: 'Earnings for collections',
      period: '16 Mar - 31 Mar 2024',
      paymentDate: '31 Mar 2024',
      amount: 'LKR 11,200.00',
      status: 'Paid',
      paidBy: 'Green Valley Collection Center',
      paymentMethod: 'Cash',
      recordedBy: 'S. Perera (Collector)',
    ),
  ];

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

  // =========================================================
  // HEADER
  // BACK ARROW REMOVED
  // =========================================================

  Widget _buildHeader() {
    return Container(
      height: 54,
      width: double.infinity,
      color: Colors.white,
      alignment: Alignment.center,

      child: const Text(
        'Earnings',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Color(0xFF202623),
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
    final bool selected =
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
                  fontSize: 11,

                  fontWeight:
                      selected
                          ? FontWeight.w700
                          : FontWeight.w500,

                  color:
                      selected
                          ? primaryGreen
                          : const Color(
                              0xFF7A827D,
                            ),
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
                  selected
                      ? primaryGreen
                      : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // SUMMARY TAB
  // =========================================================

  Widget _buildSummaryTab() {
    return ListView(
      padding:
          const EdgeInsets.fromLTRB(
        14,
        12,
        14,
        18,
      ),

      children: [
        _buildMonthSelector(),

        const SizedBox(
          height: 12,
        ),

        _buildEarningsCard(),

        const SizedBox(
          height: 12,
        ),

        const Padding(
          padding:
              EdgeInsets.symmetric(
            horizontal: 4,
          ),

          child: Text(
            '* Amounts are for the selected period.',

            style: TextStyle(
              fontSize: 9,
              color:
                  Color(
                0xFF707A74,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthSelector() {
    return Container(
      height: 46,

      padding:
          const EdgeInsets.symmetric(
        horizontal: 14,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          9,
        ),

        border: Border.all(
          color: borderColor,
        ),
      ),

      child: const Row(
        children: [
          Expanded(
            child: Text(
              'This Month',

              style: TextStyle(
                fontSize: 11,

                fontWeight:
                    FontWeight.w600,

                color:
                    Color(
                  0xFF303834,
                ),
              ),
            ),
          ),

          Icon(
            Icons.keyboard_arrow_down_rounded,

            size: 20,

            color:
                Color(
              0xFF646D67,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          12,
        ),

        border: Border.all(
          color: borderColor,
        ),

        boxShadow: [
          BoxShadow(
            color:
                Colors.black
                    .withOpacity(
              0.025,
            ),

            blurRadius: 5,

            offset:
                const Offset(
              0,
              2,
            ),
          ),
        ],
      ),

      child: Column(
        children: [
          Container(
            width:
                double.infinity,

            padding:
                const EdgeInsets.fromLTRB(
              14,
              12,
              14,
              13,
            ),

            decoration:
                const BoxDecoration(
              color:
                  Color(
                0xFF0D5A33,
              ),

              borderRadius:
                  BorderRadius.vertical(
                top:
                    Radius.circular(
                  12,
                ),
              ),
            ),

            child: Row(
              crossAxisAlignment:
                  CrossAxisAlignment.end,

              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [
                      Text(
                        'Total Earnings',

                        style:
                            TextStyle(
                          fontSize:
                              10,

                          color:
                              Colors.white70,
                        ),
                      ),

                      SizedBox(
                        height:
                            3,
                      ),

                      Text(
                        'LKR 56,407.50',

                        style:
                            TextStyle(
                          fontSize:
                              20,

                          fontWeight:
                              FontWeight
                                  .w800,

                          color:
                              Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(
                  width: 76,
                  height: 38,

                  child:
                      CustomPaint(
                    painter:
                        _MiniLineChartPainter(),
                  ),
                ),
              ],
            ),
          ),

          const _EarningStatRow(
            icon:
                Icons.scale_outlined,
            label:
                'Total Weight',
            value:
                '420.0 kg',
          ),

          const _EarningStatRow(
            icon:
                Icons.sell_outlined,
            label:
                'Average Rate',
            value:
                'LKR 45.00 / kg',
          ),

          const _EarningStatRow(
            icon:
                Icons.calendar_month_outlined,
            label:
                'Collection Days',
            value:
                '18',
          ),

          const _EarningStatRow(
            icon:
                Icons.event_note_outlined,
            label:
                'Total Deductions',
            value:
                'LKR 850.00',
          ),

          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),

            decoration:
                const BoxDecoration(
              color:
                  lightGreen,

              borderRadius:
                  BorderRadius.vertical(
                bottom:
                    Radius.circular(
                  12,
                ),
              ),
            ),

            child:
                const Row(
              mainAxisAlignment:
                  MainAxisAlignment
                      .spaceBetween,

              children: [
                Text(
                  'Net Amount',

                  style:
                      TextStyle(
                    fontSize:
                        11,

                    fontWeight:
                        FontWeight
                            .w700,

                    color:
                        Color(
                      0xFF27322C,
                    ),
                  ),
                ),

                Text(
                  'LKR 55,557.50',

                  style:
                      TextStyle(
                    fontSize:
                        13,

                    fontWeight:
                        FontWeight
                            .w800,

                    color:
                        primaryGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // HISTORY
  // =========================================================

  Widget _buildHistoryTab() {
    return ListView.separated(
      padding:
          const EdgeInsets.fromLTRB(
        14,
        12,
        14,
        18,
      ),

      itemCount:
          _historyItems.length,

      separatorBuilder:
          (_, __) =>
              const SizedBox(
        height: 9,
      ),

      itemBuilder:
          (context, index) {
        final item =
            _historyItems[index];

        return _HistoryCard(
          item: item,

          onTap: () {
            Navigator.push(
              context,

              MaterialPageRoute(
                builder: (_) =>
                    EarningsDetailsScreen(
                  amount:
                      item.amount,

                  period:
                      item.period,

                  paymentDate:
                      item.paymentDate,

                  paidBy:
                      item.paidBy,

                  paymentMethod:
                      item.paymentMethod,

                  recordedBy:
                      item.recordedBy,

                  status:
                      item.status,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// =========================================================
// EARNING STAT
// =========================================================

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
      padding:
          const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),

      decoration:
          const BoxDecoration(
        border: Border(
          bottom:
              BorderSide(
            color:
                Color(
              0xFFEDF0ED,
            ),
          ),
        ),
      ),

      child: Row(
        children: [
          Icon(
            icon,

            size: 17,

            color:
                const Color(
              0xFF1B6237,
            ),
          ),

          const SizedBox(
            width: 10,
          ),

          Expanded(
            child: Text(
              label,

              style:
                  const TextStyle(
                fontSize: 10,

                color:
                    Color(
                  0xFF414A44,
                ),
              ),
            ),
          ),

          Text(
            value,

            style:
                const TextStyle(
              fontSize: 10,

              fontWeight:
                  FontWeight
                      .w700,

              color:
                  Color(
                0xFF303834,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =========================================================
// HISTORY CARD
// =========================================================

class _HistoryCard
    extends StatelessWidget {
  final _HistoryItem item;
  final VoidCallback onTap;

  const _HistoryCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Material(
      color:
          Colors.transparent,

      child: InkWell(
        onTap:
            onTap,

        borderRadius:
            BorderRadius.circular(
          10,
        ),

        child: Container(
          padding:
              const EdgeInsets.fromLTRB(
            10,
            10,
            7,
            10,
          ),

          decoration:
              BoxDecoration(
            color:
                Colors.white,

            borderRadius:
                BorderRadius.circular(
              10,
            ),

            border:
                Border.all(
              color:
                  const Color(
                0xFFE7ECE8,
              ),
            ),

            boxShadow: [
              BoxShadow(
                color:
                    Colors.black
                        .withOpacity(
                  0.025,
                ),

                blurRadius:
                    5,

                offset:
                    const Offset(
                  0,
                  2,
                ),
              ),
            ],
          ),

          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment
                    .center,

            children: [
              SizedBox(
                width: 47,

                child: Column(
                  children: [
                    Text(
                      item.day,

                      style:
                          const TextStyle(
                        fontSize:
                            17,

                        fontWeight:
                            FontWeight
                                .w800,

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
                        fontSize:
                            9,

                        fontWeight:
                            FontWeight
                                .w600,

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
                        fontSize:
                            8,

                        color:
                            Color(
                          0xFF89918C,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                width: 1,
                height: 58,

                color:
                    const Color(
                  0xFFEDF0ED,
                ),
              ),

              const SizedBox(
                width: 10,
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [
                    Text(
                      item.title,

                      style:
                          const TextStyle(
                        fontSize:
                            10,

                        fontWeight:
                            FontWeight
                                .w700,

                        color:
                            Color(
                          0xFF303834,
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 3,
                    ),

                    Text(
                      item.period,

                      style:
                          const TextStyle(
                        fontSize:
                            9,

                        color:
                            Color(
                          0xFF6F7872,
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 4,
                    ),

                    Text(
                      'Paid on ${item.paymentDate}',

                      style:
                          const TextStyle(
                        fontSize:
                            8.5,

                        color:
                            Color(
                          0xFF8A928D,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(
                width: 5,
              ),

              Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .end,

                children: [
                  Text(
                    item.amount,

                    style:
                        const TextStyle(
                      fontSize:
                          9.5,

                      fontWeight:
                          FontWeight
                              .w800,

                      color:
                          Color(
                        0xFF1B6237,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 7,
                  ),

                  Container(
                    padding:
                        const EdgeInsets
                            .symmetric(
                      horizontal:
                          7,

                      vertical:
                          3,
                    ),

                    decoration:
                        BoxDecoration(
                      color:
                          const Color(
                        0xFFEAF3EC,
                      ),

                      borderRadius:
                          BorderRadius
                              .circular(
                        4,
                      ),
                    ),

                    child:
                        Text(
                      item.status,

                      style:
                          const TextStyle(
                        fontSize:
                            8,

                        fontWeight:
                            FontWeight
                                .w700,

                        color:
                            Color(
                          0xFF1B6237,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(
                width: 3,
              ),

              const Icon(
                Icons
                    .chevron_right_rounded,

                size: 18,

                color:
                    Color(
                  0xFFA1AAA4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =========================================================
// HISTORY MODEL
// =========================================================

class _HistoryItem {
  final String day;
  final String month;
  final String year;
  final String title;
  final String period;
  final String paymentDate;
  final String amount;
  final String status;
  final String paidBy;
  final String paymentMethod;
  final String recordedBy;

  const _HistoryItem({
    required this.day,
    required this.month,
    required this.year,
    required this.title,
    required this.period,
    required this.paymentDate,
    required this.amount,
    required this.status,
    required this.paidBy,
    required this.paymentMethod,
    required this.recordedBy,
  });
}

// =========================================================
// MINI LINE CHART
// =========================================================

class _MiniLineChartPainter
    extends CustomPainter {
  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final paint =
        Paint()
          ..color =
              const Color(
            0xFF8BD3A6,
          )
          ..strokeWidth =
              1.4
          ..style =
              PaintingStyle
                  .stroke
          ..strokeCap =
              StrokeCap
                  .round;

    final path =
        Path();

    path.moveTo(
      0,
      size.height *
          0.72,
    );

    path.lineTo(
      size.width *
          0.10,

      size.height *
          0.58,
    );

    path.lineTo(
      size.width *
          0.20,

      size.height *
          0.66,
    );

    path.lineTo(
      size.width *
          0.31,

      size.height *
          0.38,
    );

    path.lineTo(
      size.width *
          0.43,

      size.height *
          0.53,
    );

    path.lineTo(
      size.width *
          0.56,

      size.height *
          0.27,
    );

    path.lineTo(
      size.width *
          0.68,

      size.height *
          0.42,
    );

    path.lineTo(
      size.width *
          0.81,

      size.height *
          0.20,
    );

    path.lineTo(
      size.width,

      size.height *
          0.08,
    );

    canvas.drawPath(
      path,
      paint,
    );
  }

  @override
  bool shouldRepaint(
    covariant CustomPainter
        oldDelegate,
  ) {
    return false;
  }
}