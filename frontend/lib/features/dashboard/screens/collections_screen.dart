import 'package:flutter/material.dart';
import 'collection_details_screen.dart';

class CollectionsScreen extends StatefulWidget {
  const CollectionsScreen({super.key});

  @override
  State<CollectionsScreen> createState() =>
      _CollectionsScreenState();
}

class _CollectionsScreenState
    extends State<CollectionsScreen> {
  static const Color primaryGreen =
      Color(0xFF1B6237);

  static const Color pageBg =
      Color(0xFFF7F9F7);

  static const Color textDark =
      Color(0xFF252B28);

  int _selectedTab = 0;

  final List<_CollectionItem> _allCollections =
      const [
    _CollectionItem(
      day: '20',
      month: 'May',
      year: '2024',
      dayName: 'Monday',
      collectionCenter:
          'Green Valley Collection Center',
      collector: 'S. Perera',
      weight: '58.50 kg',
      rate: 'LKR 45.00/kg',
      grossAmount: 'LKR 2,632.50',
      deductions: 'LKR 0.00',
      earnings: 'LKR 2,632.50',
      status: 'Verified',
    ),
    _CollectionItem(
      day: '19',
      month: 'May',
      year: '2024',
      dayName: 'Sunday',
      collectionCenter:
          'Green Valley Collection Center',
      collector: 'S. Perera',
      weight: '62.00 kg',
      rate: 'LKR 45.00/kg',
      grossAmount: 'LKR 2,790.00',
      deductions: 'LKR 0.00',
      earnings: 'LKR 2,790.00',
      status: 'Verified',
    ),
    _CollectionItem(
      day: '18',
      month: 'May',
      year: '2024',
      dayName: 'Saturday',
      collectionCenter:
          'Green Valley Collection Center',
      collector: 'S. Perera',
      weight: '55.00 kg',
      rate: 'LKR 45.00/kg',
      grossAmount: 'LKR 2,475.00',
      deductions: 'LKR 0.00',
      earnings: 'LKR 2,475.00',
      status: 'Verified',
    ),
    _CollectionItem(
      day: '17',
      month: 'May',
      year: '2024',
      dayName: 'Friday',
      collectionCenter:
          'Green Valley Collection Center',
      collector: 'S. Perera',
      weight: '60.00 kg',
      rate: 'LKR 45.00/kg',
      grossAmount: 'LKR 2,700.00',
      deductions: 'LKR 0.00',
      earnings: 'LKR 2,700.00',
      status: 'Verified',
    ),
    _CollectionItem(
      day: '16',
      month: 'May',
      year: '2024',
      dayName: 'Thursday',
      collectionCenter:
          'Green Valley Collection Center',
      collector: 'S. Perera',
      weight: '57.50 kg',
      rate: 'LKR 45.00/kg',
      grossAmount: 'LKR 2,587.50',
      deductions: 'LKR 0.00',
      earnings: 'LKR 2,587.50',
      status: 'Verified',
    ),
  ];

  List<_CollectionItem> get _visibleCollections {
    // Backend connect karama actual date filtering
    // mekata add karanna.
    return _allCollections;
  }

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
              child: ListView.separated(
                physics:
                    const BouncingScrollPhysics(),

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
                    const SizedBox(
                  height: 8,
                ),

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
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // HEADER
  // NO BACK ARROW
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
                          : const Color(
                              0xFF7C857F,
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

          decoration: BoxDecoration(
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
                    const Offset(
                  0,
                  2,
                ),
              ),
            ],
          ),

          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.center,

            children: [
              // =========================
              // DATE
              // =========================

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

              // =========================
              // DIVIDER
              // =========================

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

              // =========================
              // WEIGHT + RATE + STATUS
              // =========================

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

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
                        const Icon(
                          Icons
                              .check_circle_outline_rounded,

                          size: 12,

                          color:
                              primaryGreen,
                        ),

                        const SizedBox(
                          width: 4,
                        ),

                        Text(
                          item.status,

                          style:
                              const TextStyle(
                            fontSize: 8.5,

                            fontWeight:
                                FontWeight
                                    .w600,

                            color:
                                primaryGreen,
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

              // =========================
              // EARNINGS
              // =========================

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

              // =========================
              // CLICK INDICATOR
              // =========================

              const Icon(
                Icons.chevron_right_rounded,

                size: 18,

                color:
                    Color(
                  0xFF9AA29D,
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
                Color(
              0xFF98A2B3,
            ),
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
                  Color(
                0xFF303834,
              ),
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
}