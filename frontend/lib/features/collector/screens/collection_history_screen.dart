import 'package:flutter/material.dart';
import 'collection_details_screen.dart';

class CollectionHistoryScreen extends StatefulWidget {
  const CollectionHistoryScreen({super.key});

  @override
  State<CollectionHistoryScreen> createState() =>
      _CollectionHistoryScreenState();
}

class _CollectionHistoryScreenState
    extends State<CollectionHistoryScreen> {
  static const Color primaryGreen = Color(0xff0B6B2D);
  static const Color backgroundColor = Color(0xffF8FAF9);
  static const Color textDark = Color(0xff172033);
  static const Color textGrey = Color(0xff667085);
  static const Color borderColor = Color(0xffE7EBE8);

  int _selectedTab = 0;

  final List<_CollectionRecord> _collections = const [
    _CollectionRecord(
      farmerName: 'K. Perera',
      farmerId: 'FAR1234',
      area: 'Bogawantalawa',
      date: '20 May 2024',
      time: '09:30 AM',
      grossWeight: 58.50,
      bagCount: 3,
      bagDeduction: 3.0,
      otherDeduction: 0.0,
      netWeight: 55.50,
      rate: 45.00,
      amount: 2497.50,
      status: 'Verified',
      remarks: 'Good quality leaves.',
    ),
    _CollectionRecord(
      farmerName: 'M. Silva',
      farmerId: 'FAR5678',
      area: 'Bogawantalawa',
      date: '20 May 2024',
      time: '08:45 AM',
      grossWeight: 52.00,
      bagCount: 2,
      bagDeduction: 2.0,
      otherDeduction: 0.0,
      netWeight: 50.00,
      rate: 45.00,
      amount: 2250.00,
      status: 'Verified',
      remarks: '',
    ),
    _CollectionRecord(
      farmerName: 'N. Fernando',
      farmerId: 'FAR9012',
      area: 'Bogawantalawa',
      date: '19 May 2024',
      time: '04:15 PM',
      grossWeight: 60.00,
      bagCount: 3,
      bagDeduction: 3.0,
      otherDeduction: 0.0,
      netWeight: 57.00,
      rate: 45.00,
      amount: 2565.00,
      status: 'Pending',
      remarks: '',
    ),
    _CollectionRecord(
      farmerName: 'T. Wijesinghe',
      farmerId: 'FAR3456',
      area: 'Bogawantalawa',
      date: '19 May 2024',
      time: '11:20 AM',
      grossWeight: 47.50,
      bagCount: 2,
      bagDeduction: 2.0,
      otherDeduction: 0.0,
      netWeight: 45.50,
      rate: 45.00,
      amount: 2047.50,
      status: 'Verified',
      remarks: '',
    ),
    _CollectionRecord(
      farmerName: 'P. Jayawardena',
      farmerId: 'FAR7890',
      area: 'Bogawantalawa',
      date: '18 May 2024',
      time: '03:05 PM',
      grossWeight: 55.00,
      bagCount: 3,
      bagDeduction: 3.0,
      otherDeduction: 0.0,
      netWeight: 52.00,
      rate: 45.00,
      amount: 2340.00,
      status: 'Pending',
      remarks: '',
    ),
  ];

  List<_CollectionRecord> get _filteredCollections {
    if (_selectedTab == 1) {
      return _collections
          .where(
            (item) => item.status.toLowerCase() == 'verified',
          )
          .toList();
    }

    if (_selectedTab == 2) {
      return _collections
          .where(
            (item) => item.status.toLowerCase() == 'pending',
          )
          .toList();
    }

    return _collections;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildTabs(),

            Expanded(
              child: _filteredCollections.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        14,
                        10,
                        14,
                        20,
                      ),
                      itemCount: _filteredCollections.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 6),
                      itemBuilder: (context, index) {
                        final item = _filteredCollections[index];

                        return _buildCollectionRow(
                          context,
                          item,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  /* =========================================================
     HEADER
  ========================================================= */

  Widget _buildHeader() {
    return Container(
      height: 56,
      width: double.infinity,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: primaryGreen,
      ),
      child: const Text(
        'My Collections',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  /* =========================================================
     TABS
  ========================================================= */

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
            title: 'Verified',
            index: 1,
          ),
          _buildTab(
            title: 'Pending',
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
    final bool selected = _selectedTab == index;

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
                  fontSize: 10,
                  fontWeight: selected
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: selected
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
              color: selected
                  ? primaryGreen
                  : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }

  /* =========================================================
     COLLECTION ROW
  ========================================================= */

  Widget _buildCollectionRow(
    BuildContext context,
    _CollectionRecord item,
  ) {
    final bool verified =
        item.status.toLowerCase() == 'verified';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(9),

      child: InkWell(
        borderRadius: BorderRadius.circular(9),

        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CollectionDetailsScreen(
                farmerId: item.farmerId,
                farmerName: item.farmerName,
                area: item.area,
                date: item.date,
                time: item.time,
                grossWeight: item.grossWeight,
                bagCount: item.bagCount,
                bagDeduction: item.bagDeduction,
                otherDeduction: item.otherDeduction,
                netWeight: item.netWeight,
                rate: item.rate,
                totalValue: item.amount,
                remarks: item.remarks,
                status: item.status,
              ),
            ),
          );
        },

        child: Container(
          padding: const EdgeInsets.fromLTRB(
            11,
            10,
            8,
            10,
          ),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: borderColor,
            ),
          ),

          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.farmerName,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: textDark,
                            ),
                          ),
                        ),

                        _buildStatusBadge(
                          item.status,
                          verified,
                        ),
                      ],
                    ),

                    const SizedBox(height: 2),

                    Text(
                      item.farmerId,
                      style: const TextStyle(
                        fontSize: 8,
                        color: textGrey,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_outlined,
                          size: 11,
                          color: textGrey,
                        ),

                        const SizedBox(width: 3),

                        Text(
                          item.date,
                          style: const TextStyle(
                            fontSize: 8,
                            color: textGrey,
                          ),
                        ),

                        const SizedBox(width: 8),

                        const Icon(
                          Icons.access_time_rounded,
                          size: 10,
                          color: textGrey,
                        ),

                        const SizedBox(width: 3),

                        Text(
                          item.time,
                          style: const TextStyle(
                            fontSize: 8,
                            color: textGrey,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 7),

                    Row(
                      children: [
                        Text(
                          '${item.netWeight.toStringAsFixed(2)} kg',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: textDark,
                          ),
                        ),

                        const SizedBox(width: 14),

                        const Icon(
                          Icons.shopping_bag_outlined,
                          size: 11,
                          color: textGrey,
                        ),

                        const SizedBox(width: 3),

                        Text(
                          '${item.bagCount}',
                          style: const TextStyle(
                            fontSize: 8.5,
                            color: textGrey,
                          ),
                        ),

                        const Spacer(),

                        Text(
                          'LKR ${item.amount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 5),

              const Icon(
                Icons.chevron_right_rounded,
                size: 17,
                color: Color(0xff98A2B3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /* =========================================================
     STATUS BADGE
  ========================================================= */

  Widget _buildStatusBadge(
    String status,
    bool verified,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 3,
      ),

      decoration: BoxDecoration(
        color: verified
            ? const Color(0xffEAF6ED)
            : const Color(0xffFFF4E5),
        borderRadius: BorderRadius.circular(4),
      ),

      child: Text(
        status,
        style: TextStyle(
          fontSize: 7.5,
          fontWeight: FontWeight.w700,
          color: verified
              ? primaryGreen
              : const Color(0xffD97706),
        ),
      ),
    );
  }

  /* =========================================================
     EMPTY STATE
  ========================================================= */

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 38,
            color: Color(0xff98A2B3),
          ),

          SizedBox(height: 8),

          Text(
            'No collections found',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: textGrey,
            ),
          ),
        ],
      ),
    );
  }
}

/* ===========================================================
   COLLECTION RECORD
=========================================================== */

class _CollectionRecord {
  final String farmerName;
  final String farmerId;
  final String area;

  final String date;
  final String time;

  final double grossWeight;
  final int bagCount;
  final double bagDeduction;
  final double otherDeduction;

  final double netWeight;
  final double rate;
  final double amount;

  final String status;
  final String remarks;

  const _CollectionRecord({
    required this.farmerName,
    required this.farmerId,
    required this.area,
    required this.date,
    required this.time,
    required this.grossWeight,
    required this.bagCount,
    required this.bagDeduction,
    required this.otherDeduction,
    required this.netWeight,
    required this.rate,
    required this.amount,
    required this.status,
    required this.remarks,
  });
}