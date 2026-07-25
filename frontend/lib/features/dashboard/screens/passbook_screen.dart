import 'package:flutter/material.dart';

class PassbookScreen extends StatelessWidget {
  const PassbookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF005E2B);

    final List<PassbookEntryModel> entries = [
      PassbookEntryModel(
        code: 'TC001245',
        date: 'May 12, 2026',
        weightAndGrade: '120 kg  •  Grade A',
        amount: 'LKR 48,600',
        status: 'Paid',
        isPaid: true,
      ),
      PassbookEntryModel(
        code: 'TC001244',
        date: 'May 10, 2026',
        weightAndGrade: '95 kg  •  Grade B',
        amount: 'LKR 36,575',
        status: 'Pending',
        isPaid: false,
      ),
      PassbookEntryModel(
        code: 'TC001243',
        date: 'May 08, 2026',
        weightAndGrade: '110 kg  •  Grade A',
        amount: 'LKR 44,550',
        status: 'Paid',
        isPaid: true,
      ),
    ];

    return Scaffold(
      backgroundColor: primaryGreen,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App Bar Title
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Text(
                'Digital Passbook',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // Main White Container
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24.0),
                    topRight: Radius.circular(24.0),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Total Earnings Summary Card
                      const _EarningsSummaryCard(),
                      const SizedBox(height: 24.0),

                      // Section Header: Latest Entries
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Latest Entries',
                            style: TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF101828),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {},
                            child: const Text(
                              'View All',
                              style: TextStyle(
                                fontSize: 13.0,
                                fontWeight: FontWeight.w600,
                                color: primaryGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12.0),

                      // Entries List
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: entries.length,
                        separatorBuilder: (context, index) => const Divider(
                          color: Color(0xFFF2F4F7),
                          height: 24,
                          thickness: 1,
                        ),
                        itemBuilder: (context, index) {
                          final item = entries[index];
                          return _PassbookEntryTile(item: item);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Summary Card Widget
class _EarningsSummaryCard extends StatelessWidget {
  const _EarningsSummaryCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF7),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: const Color(0xFFE8ECE6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Earnings',
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1B6237),
                    ),
                  ),
                  SizedBox(height: 6.0),
                  Text(
                    'LKR 925,850',
                    style: TextStyle(
                      fontSize: 26.0,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF101828),
                    ),
                  ),
                ],
              ),
              // Decorative Leaf Icon
              Icon(
                Icons.eco_rounded,
                size: 56.0,
                color: const Color(0xFF1B6237).withOpacity(0.35),
              ),
            ],
          ),
          const SizedBox(height: 20.0),

          // Bottom Stats Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              _StatItem(title: 'Total Collections', value: '85'),
              _StatItem(title: 'Total Weight', value: '6,450 kg'),
              _StatItem(
                title: 'Pending Amount',
                value: 'LKR 48,600',
                valueColor: Color(0xFFE27C00),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Single Stat Item Helper
class _StatItem extends StatelessWidget {
  final String title;
  final String value;
  final Color valueColor;

  const _StatItem({
    required this.title,
    required this.value,
    this.valueColor = const Color(0xFF101828),
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 11.0,
            color: Color(0xFF667085),
          ),
        ),
        const SizedBox(height: 4.0),
        Text(
          value,
          style: TextStyle(
            fontSize: 15.0,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

// Individual Entry Tile Widget
class _PassbookEntryTile extends StatelessWidget {
  final PassbookEntryModel item;

  const _PassbookEntryTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Circular Leaf Icon Background
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Color(0xFFF2F7F4),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.eco,
              color: Color(0xFF34A853),
              size: 24,
            ),
          ),
          const SizedBox(width: 12.0),

          // Code, Date & Details Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.code,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.0,
                    color: Color(0xFF101828),
                  ),
                ),
                const SizedBox(height: 3.0),
                Text(
                  item.date,
                  style: const TextStyle(
                    fontSize: 12.0,
                    color: Color(0xFF667085),
                  ),
                ),
                const SizedBox(height: 6.0),
                Text(
                  item.weightAndGrade,
                  style: const TextStyle(
                    fontSize: 13.0,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF344054),
                  ),
                ),
              ],
            ),
          ),

          // Amount and Status Badge
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                item.amount,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14.0,
                  color: Color(0xFF101828),
                ),
              ),
              const SizedBox(height: 8.0),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                  vertical: 4.0,
                ),
                decoration: BoxDecoration(
                  color: item.isPaid
                      ? const Color(0xFFE6F4EA)
                      : const Color(0xFFFFEAD5),
                  borderRadius: BorderRadius.circular(6.0),
                ),
                child: Text(
                  item.status,
                  style: TextStyle(
                    fontSize: 11.0,
                    fontWeight: FontWeight.bold,
                    color: item.isPaid
                        ? const Color(0xFF137333)
                        : const Color(0xFFB06000),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PassbookEntryModel {
  final String code;
  final String date;
  final String weightAndGrade;
  final String amount;
  final String status;
  final bool isPaid;

  PassbookEntryModel({
    required this.code,
    required this.date,
    required this.weightAndGrade,
    required this.amount,
    required this.status,
    required this.isPaid,
  });
}