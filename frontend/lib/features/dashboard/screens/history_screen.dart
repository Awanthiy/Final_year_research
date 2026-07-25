import 'package:flutter/material.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _CollectionEntry {
  final String month;
  final String day;
  final String year;
  final String code;
  final String time;
  final String weightAndGrade;
  final String rate;
  final String amount;
  final String status;
  final bool isPaid;

  const _CollectionEntry({
    required this.month,
    required this.day,
    required this.year,
    required this.code,
    required this.time,
    required this.weightAndGrade,
    required this.rate,
    required this.amount,
    required this.status,
    required this.isPaid,
  });
}

class _HistoryScreenState extends State<HistoryScreen> {
  final List<_CollectionEntry> _entries = const [
    _CollectionEntry(
      month: 'May',
      day: '12',
      year: '2026',
      code: 'TC001245',
      time: '08:30 AM',
      weightAndGrade: '120 kg  •  Grade A',
      rate: 'Rate: LKR 405 / kg',
      amount: 'LKR 48,600',
      status: 'Paid',
      isPaid: true,
    ),
    _CollectionEntry(
      month: 'May',
      day: '10',
      year: '2026',
      code: 'TC001244',
      time: '08:15 AM',
      weightAndGrade: '95 kg  •  Grade B',
      rate: 'Rate: LKR 385 / kg',
      amount: 'LKR 36,575',
      status: 'Pending',
      isPaid: false,
    ),
    _CollectionEntry(
      month: 'May',
      day: '08',
      year: '2026',
      code: 'TC001243',
      time: '07:45 AM',
      weightAndGrade: '110 kg  •  Grade A',
      rate: 'Rate: LKR 405 / kg',
      amount: 'LKR 44,550',
      status: 'Paid',
      isPaid: true,
    ),
    _CollectionEntry(
      month: 'May',
      day: '05',
      year: '2026',
      code: 'TC001242',
      time: '08:00 AM',
      weightAndGrade: '80 kg  •  Grade B',
      rate: 'Rate: LKR 400 / kg',
      amount: 'LKR 32,000',
      status: 'Pending',
      isPaid: false,
    ),
    _CollectionEntry(
      month: 'May',
      day: '02',
      year: '2026',
      code: 'TC001241',
      time: '07:50 AM',
      weightAndGrade: '105 kg  •  Grade A',
      rate: 'Rate: LKR 410 / kg',
      amount: 'LKR 43,050',
      status: 'Paid',
      isPaid: true,
    ),
  ];

  static const Color _primaryGreen = Color(0xFF005E2B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _primaryGreen,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Custom App Bar Header
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const Text(
                    'Collection History',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.filter_list, color: Colors.white),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            // White Body Container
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
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    _buildSearchBar(),
                    const SizedBox(height: 12),
                    _buildFilterControls(),
                    const SizedBox(height: 16),
                    _buildSummaryCards(),
                    const SizedBox(height: 8),

                    // Entries List
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        itemCount: _entries.length,
                        separatorBuilder: (context, index) => const Divider(
                          color: Color(0xFFF2F4F7),
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                        ),
                        itemBuilder: (context, index) {
                          return _buildEntryItem(_entries[index]);
                        },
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

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFEAECF0)),
        ),
        child: Row(
          children: [
            const SizedBox(width: 14),
            Icon(Icons.search, color: Colors.grey.shade400, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search by date or Collection ID...',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 13,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildDropdownButton('This Month'),
          const SizedBox(width: 8),
          _buildDropdownButton('All Status'),
          const Spacer(),
          Container(
            width: 40,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFEAECF0)),
            ),
            child: Icon(
              Icons.calendar_today_outlined,
              size: 16,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownButton(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEAECF0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF344054),
            ),
          ),
          const SizedBox(width: 4),
          Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.grey.shade600),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(child: _buildStatCard('Collections', '18')),
          const SizedBox(width: 8),
          Expanded(child: _buildStatCard('Total Weight', '1,850 kg')),
          const SizedBox(width: 8),
          Expanded(child: _buildStatCard('Total Earnings', 'LKR 749,250')),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEAECF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF667085),
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF101828),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntryItem(_CollectionEntry entry) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Date Block
          SizedBox(
            width: 40,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  entry.month,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF667085),
                  ),
                ),
                Text(
                  entry.day,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF101828),
                    height: 1.1,
                  ),
                ),
                Text(
                  entry.year,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF98A2B3),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // Center Info Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      entry.code,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF101828),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.access_time,
                      size: 13,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      entry.time,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  entry.weightAndGrade,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF344054),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  entry.rate,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF667085),
                  ),
                ),
              ],
            ),
          ),

          // Right Amount and Status Badge Column
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                entry.amount,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF101828),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: entry.isPaid
                      ? const Color(0xFFE6F4EA)
                      : const Color(0xFFFFEAD5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  entry.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: entry.isPaid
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