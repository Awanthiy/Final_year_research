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
  static const Color lightGreen = Color(0xffEEF8F1);
  static const Color backgroundColor = Color(0xffF7F9F7);
  static const Color textDark = Color(0xff172033);
  static const Color textGrey = Color(0xff667085);
  static const Color borderColor = Color(0xffE7EBE8);

  final TextEditingController _searchController =
      TextEditingController();

  int _selectedFilter = 0;

  final List<String> _filters = [
    'Today',
    'This Week',
    'This Month',
    'Custom',
  ];

  final List<Map<String, dynamic>> _collections = [
    {
      'farmerId': 'FRM00125',
      'farmerName': 'Kamal Perera',
      'date': '23 May 2026',
      'time': '08:45 AM',
      'netWeight': 24.5,
      'rate': 116.0,
      'totalValue': 2842.0,
      'status': 'Verified',
      'grossWeight': 26.0,
      'bagCount': 1,
      'bagDeduction': 1.0,
      'otherDeduction': 0.5,
      'area': 'Bogawantalawa',
      'remarks': 'Good quality leaves.',
    },
    {
      'farmerId': 'FRM00098',
      'farmerName': 'Saman Wijesinghe',
      'date': '23 May 2026',
      'time': '09:30 AM',
      'netWeight': 32.0,
      'rate': 116.0,
      'totalValue': 3712.0,
      'status': 'Verified',
      'grossWeight': 34.0,
      'bagCount': 1,
      'bagDeduction': 1.0,
      'otherDeduction': 1.0,
      'area': 'Bogawantalawa',
      'remarks': '',
    },
    {
      'farmerId': 'FRM00110',
      'farmerName': 'Nimal Jayasuriya',
      'date': '23 May 2026',
      'time': '10:15 AM',
      'netWeight': 18.0,
      'rate': 116.0,
      'totalValue': 2088.0,
      'status': 'Pending',
      'grossWeight': 20.0,
      'bagCount': 1,
      'bagDeduction': 1.0,
      'otherDeduction': 1.0,
      'area': 'Bogawantalawa',
      'remarks': 'Needs verification.',
    },
    {
      'farmerId': 'FRM00076',
      'farmerName': 'Ruwan Bandara',
      'date': '23 May 2026',
      'time': '11:05 AM',
      'netWeight': 26.0,
      'rate': 116.0,
      'totalValue': 3016.0,
      'status': 'Verified',
      'grossWeight': 28.0,
      'bagCount': 1,
      'bagDeduction': 1.0,
      'otherDeduction': 1.0,
      'area': 'Bogawantalawa',
      'remarks': '',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredCollections {
    final query = _searchController.text.trim().toLowerCase();

    if (query.isEmpty) {
      return _collections;
    }

    return _collections.where((item) {
      final farmerId =
          item['farmerId'].toString().toLowerCase();

      final farmerName =
          item['farmerName'].toString().toLowerCase();

      return farmerId.contains(query) ||
          farmerName.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final data = _filteredCollections;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // ================= HEADER =================
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.fromLTRB(18, 18, 18, 16),
              decoration: const BoxDecoration(
                color: primaryGreen,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                ),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Collection History',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      // TODO: Advanced filters
                    },
                    icon: const Icon(
                      Icons.filter_alt_outlined,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.fromLTRB(18, 18, 18, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ================= FILTERS =================
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(
                          _filters.length,
                          (index) {
                            final selected =
                                _selectedFilter == index;

                            return Padding(
                              padding:
                                  const EdgeInsets.only(
                                right: 9,
                              ),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _selectedFilter = index;
                                  });

                                  if (index == 3) {
                                    _selectCustomDate();
                                  }
                                },
                                borderRadius:
                                    BorderRadius.circular(22),
                                child: AnimatedContainer(
                                  duration: const Duration(
                                    milliseconds: 180,
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(
                                    horizontal: 17,
                                    vertical: 10,
                                  ),
                                  decoration:
                                      BoxDecoration(
                                    color: selected
                                        ? primaryGreen
                                        : Colors.white,
                                    borderRadius:
                                        BorderRadius.circular(
                                            22),
                                    border: Border.all(
                                      color: selected
                                          ? primaryGreen
                                          : borderColor,
                                    ),
                                  ),
                                  child: Text(
                                    _filters[index],
                                    style: TextStyle(
                                      color: selected
                                          ? Colors.white
                                          : textDark,
                                      fontSize: 12,
                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ================= SEARCH =================
                    TextField(
                      controller: _searchController,
                      onChanged: (_) {
                        setState(() {});
                      },
                      decoration: InputDecoration(
                        hintText:
                            'Search by Farmer ID or Name',
                        hintStyle: const TextStyle(
                          color: Color(0xff98A2B3),
                          fontSize: 13,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: textGrey,
                        ),
                        suffixIcon:
                            _searchController.text.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      _searchController
                                          .clear();
                                      setState(() {});
                                    },
                                    icon: const Icon(
                                      Icons.close_rounded,
                                    ),
                                  )
                                : null,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding:
                            const EdgeInsets.symmetric(
                          vertical: 15,
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: borderColor,
                          ),
                        ),
                        enabledBorder:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: borderColor,
                          ),
                        ),
                        focusedBorder:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: primaryGreen,
                            width: 1.3,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ================= DATE TITLE =================
                    const Text(
                      '23 May 2026',
                      style: TextStyle(
                        color: textDark,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ================= LIST =================
                    if (data.isEmpty)
                      _buildEmptyState()
                    else
                      ...data.map(
                        (item) => Padding(
                          padding:
                              const EdgeInsets.only(
                            bottom: 12,
                          ),
                          child:
                              _buildCollectionCard(item),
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

  Widget _buildCollectionCard(
    Map<String, dynamic> item,
  ) {
    final bool verified =
        item['status'] == 'Verified';

    final double netWeight =
        item['netWeight'] as double;

    final double rate =
        item['rate'] as double;

    final double totalValue =
        item['totalValue'] as double;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CollectionDetailsScreen(
              farmerId: item['farmerId'],
              farmerName: item['farmerName'],
              area: item['area'],
              date: item['date'],
              time: item['time'],
              grossWeight: item['grossWeight'],
              bagCount: item['bagCount'],
              bagDeduction:
                  item['bagDeduction'],
              otherDeduction:
                  item['otherDeduction'],
              netWeight: item['netWeight'],
              rate: item['rate'],
              totalValue:
                  item['totalValue'],
              status: item['status'],
              remarks: item['remarks'],
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: borderColor,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.025),
              blurRadius: 9,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: const BoxDecoration(
                    color: lightGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: primaryGreen,
                    size: 24,
                  ),
                ),

                const SizedBox(width: 11),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['farmerId'],
                        style: const TextStyle(
                          color: primaryGreen,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item['farmerName'],
                        style: const TextStyle(
                          color: textDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),

                Container(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: verified
                        ? lightGreen
                        : const Color(0xffFFF3E6),
                    borderRadius:
                        BorderRadius.circular(18),
                  ),
                  child: Text(
                    item['status'],
                    style: TextStyle(
                      color: verified
                          ? primaryGreen
                          : Colors.orange,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                const SizedBox(width: 3),

                const Icon(
                  Icons.chevron_right_rounded,
                  color: textGrey,
                  size: 21,
                ),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 13,
                  color: textGrey,
                ),
                const SizedBox(width: 5),
                Text(
                  item['date'],
                  style: const TextStyle(
                    color: textGrey,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  '•',
                  style: TextStyle(
                    color: textGrey,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.access_time_rounded,
                  size: 14,
                  color: textGrey,
                ),
                const SizedBox(width: 5),
                Text(
                  item['time'],
                  style: const TextStyle(
                    color: textGrey,
                    fontSize: 10,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 13),

            const Divider(
              height: 1,
              color: borderColor,
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _smallDetail(
                    'Net Weight',
                    '${netWeight.toStringAsFixed(1)} kg',
                  ),
                ),
                Expanded(
                  child: _smallDetail(
                    'Rate',
                    'LKR ${rate.toStringAsFixed(2)}',
                  ),
                ),
                Expanded(
                  child: _smallDetail(
                    'Value',
                    'LKR ${totalValue.toStringAsFixed(2)}',
                    highlight: true,
                    right: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _smallDetail(
    String label,
    String value, {
    bool highlight = false,
    bool right = false,
  }) {
    return Column(
      crossAxisAlignment: right
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: textGrey,
            fontSize: 9,
          ),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              color:
                  highlight ? primaryGreen : textDark,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 40,
      ),
      child: const Column(
        children: [
          Icon(
            Icons.history_rounded,
            color: Color(0xff98A2B3),
            size: 46,
          ),
          SizedBox(height: 12),
          Text(
            'No collection records found',
            style: TextStyle(
              color: textDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Try another Farmer ID or date filter.',
            style: TextStyle(
              color: textGrey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectCustomDate() async {
    await showDateRangePicker(
      context: context,
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: DateTime.now()
            .subtract(const Duration(days: 7)),
        end: DateTime.now(),
      ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme:
                const ColorScheme.light(
              primary: primaryGreen,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: textDark,
            ),
          ),
          child: child!,
        );
      },
    );
  }
}