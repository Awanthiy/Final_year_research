import 'package:flutter/material.dart';

import 'collection_details_screen.dart';
import '/../core/services/collector_collection_service.dart';
import '../../../core/services/profile_image_notifier.dart';
import '../../../core/services/language_service.dart';

class CollectionHistoryScreen extends StatefulWidget {
  const CollectionHistoryScreen({
    super.key,
  });

  @override
  State<CollectionHistoryScreen> createState() =>
      _CollectionHistoryScreenState();
}

class _CollectionHistoryScreenState
    extends State<CollectionHistoryScreen> {
  // =========================================================
  // COLORS
  // =========================================================

  static const Color primaryGreen =
      Color(0xff0B6B2D);

  static const Color backgroundColor =
      Color(0xffF8FAF9);

  static const Color textDark =
      Color(0xff172033);

  static const Color textGrey =
      Color(0xff667085);

  static const Color borderColor =
      Color(0xffE7EBE8);

  // =========================================================
  // LANGUAGE
  // =========================================================

  final LanguageService languageService =
      LanguageService.instance;

  bool get isSinhala =>
      languageService.isSinhala;

  // =========================================================
  // STATE
  // =========================================================

  int _selectedTab = 0;

  List<_CollectionRecord> _collections = [];

  bool _isLoading = true;

  String? _errorMessage;

  // =========================================================
  // INIT
  // =========================================================

  @override
  void initState() {
    super.initState();

    languageService.addListener(
      _onLanguageChanged,
    );

    _loadCollections();
  }

  @override
  void dispose() {
    languageService.removeListener(
      _onLanguageChanged,
    );

    super.dispose();
  }

  void _onLanguageChanged() {
    if (!mounted) return;

    setState(() {});
  }

  // =========================================================
  // LOAD COLLECTIONS
  // =========================================================

  Future<void> _loadCollections() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result =
          await CollectorCollectionService
              .getMyCollections();

      if (!mounted) return;

      if (result['success'] != true) {
        setState(() {
          _isLoading = false;

          _errorMessage =
              result['message']?.toString() ??
                  (isSinhala
                      ? 'එකතු කිරීම් පූරණය කළ නොහැක.'
                      : 'Unable to load collections.');
        });

        return;
      }

      final dynamic rawData =
          result['collections'];

      final List<dynamic> data =
          rawData is List ? rawData : [];

      final List<_CollectionRecord> records =
          data.map((item) {
        return _CollectionRecord.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        _collections = records;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage =
            isSinhala
                ? 'එකතු කිරීම් පූරණය කළ නොහැක.'
                : 'Unable to load collections.';
      });

      debugPrint(
        'Load collections error: $error',
      );
    }
  }

  // =========================================================
  // FILTERED COLLECTIONS
  // =========================================================

  List<_CollectionRecord>
      get _filteredCollections {
    if (_selectedTab == 1) {
      return _collections
          .where(
            (item) =>
                item.status.toLowerCase() ==
                'verified',
          )
          .toList();
    }

    if (_selectedTab == 2) {
      return _collections
          .where(
            (item) =>
                item.status.toLowerCase() ==
                'pending',
          )
          .toList();
    }

    return _collections;
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            _buildTabs(),

            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // BODY
  // =========================================================

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: primaryGreen,
        ),
      );
    }

    if (_errorMessage != null) {
      return _buildErrorState();
    }

    if (_filteredCollections.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      color: primaryGreen,
      onRefresh: _loadCollections,
      child: ListView.separated(
        physics:
            const AlwaysScrollableScrollPhysics(
          parent:
              BouncingScrollPhysics(),
        ),
        padding:
            const EdgeInsets.fromLTRB(
          14,
          10,
          14,
          20,
        ),
        itemCount:
            _filteredCollections.length,
        separatorBuilder: (_, __) =>
            const SizedBox(height: 6),
        itemBuilder:
            (context, index) {
          final item =
              _filteredCollections[index];

          return _buildCollectionRow(
            context,
            item,
          );
        },
      ),
    );
  }

  // =========================================================
  // ERROR STATE
  // =========================================================

  Widget _buildErrorState() {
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
              size: 40,
              color: Color(0xffD92D20),
            ),

            const SizedBox(
              height: 10,
            ),

            Text(
              _errorMessage ??
                  (isSinhala
                      ? 'එකතු කිරීම් පූරණය කළ නොහැක.'
                      : 'Unable to load collections.'),
              textAlign:
                  TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: textGrey,
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            ElevatedButton(
              onPressed:
                  _loadCollections,
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    primaryGreen,
                foregroundColor:
                    Colors.white,
                elevation: 0,
              ),
              child: Text(
                isSinhala
                    ? 'නැවත උත්සාහ කරන්න'
                    : 'Retry',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader() {
    return Container(
      height: 56,
      width: double.infinity,
      alignment: Alignment.center,
      decoration:
          const BoxDecoration(
        color: primaryGreen,
      ),
      child: Text(
        isSinhala
            ? 'මගේ එකතු කිරීම්'
            : 'My Collections',
        textAlign:
            TextAlign.center,
        style: const TextStyle(
          fontSize: 15,
          fontWeight:
              FontWeight.w700,
          color: Colors.white,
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
            title:
                isSinhala
                    ? 'සියල්ල'
                    : 'All',
            index: 0,
          ),
          _buildTab(
            title:
                isSinhala
                    ? 'තහවුරු කළ'
                    : 'Verified',
            index: 1,
          ),
          _buildTab(
            title:
                isSinhala
                    ? 'අපේක්ෂිත'
                    : 'Pending',
            index: 2,
          ),
        ],
      ),
    );
  }

  // =========================================================
  // TAB
  // =========================================================

  Widget _buildTab({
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
              duration:
                  const Duration(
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

  // =========================================================
  // COLLECTION ROW
  // =========================================================

  Widget _buildCollectionRow(
    BuildContext context,
    _CollectionRecord item,
  ) {
    final bool verified =
        item.status.toLowerCase() ==
            'verified';

    return Material(
      color: Colors.white,
      borderRadius:
          BorderRadius.circular(9),
      child: InkWell(
        borderRadius:
            BorderRadius.circular(9),
        onTap: () async {
          final bool? updated =
              await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  CollectionDetailsScreen(
                farmerId:
                    item.farmerId,
                farmerName:
                    item.farmerName,
                area:
                    item.area,
                date:
                    item.date,
                time:
                    item.time,
                grossWeight:
                    item.grossWeight,
                bagCount:
                    item.bagCount,
                bagDeduction:
                    item.bagDeduction,
                otherDeduction:
                    item.otherDeduction,
                netWeight:
                    item.netWeight,
                rate:
                    item.rate,
                totalValue:
                    item.amount,
                remarks:
                    item.remarks,
                status:
                    item.status,
              ),
            ),
          );

          if (updated == true) {
            await _loadCollections();
          }
        },
        child: Container(
          padding:
              const EdgeInsets.fromLTRB(
            11,
            10,
            8,
            10,
          ),
          decoration:
              BoxDecoration(
            borderRadius:
                BorderRadius.circular(9),
            border: Border.all(
              color: borderColor,
            ),
          ),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    // =================================================
                    // FARMER + STATUS
                    // =================================================

                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.farmerName,
                            maxLines: 1,
                            overflow:
                                TextOverflow
                                    .ellipsis,
                            style:
                                const TextStyle(
                              fontSize: 10.5,
                              fontWeight:
                                  FontWeight
                                      .w700,
                              color:
                                  textDark,
                            ),
                          ),
                        ),

                        const SizedBox(
                          width: 6,
                        ),

                        _buildStatusBadge(
                          item.status,
                          verified,
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 2,
                    ),

                    // =================================================
                    // FARMER ID
                    // =================================================

                    Text(
                      item.farmerId,
                      style:
                          const TextStyle(
                        fontSize: 8,
                        color:
                            textGrey,
                      ),
                    ),

                    const SizedBox(
                      height: 7,
                    ),

                    // =================================================
                    // DATE + TIME
                    // =================================================

                    Row(
                      children: [
                        const Icon(
                          Icons
                              .calendar_month_outlined,
                          size: 11,
                          color:
                              textGrey,
                        ),

                        const SizedBox(
                          width: 3,
                        ),

                        Text(
                          item.date,
                          style:
                              const TextStyle(
                            fontSize: 8,
                            color:
                                textGrey,
                          ),
                        ),

                        const SizedBox(
                          width: 8,
                        ),

                        const Icon(
                          Icons
                              .access_time_rounded,
                          size: 10,
                          color:
                              textGrey,
                        ),

                        const SizedBox(
                          width: 3,
                        ),

                        Text(
                          item.time,
                          style:
                              const TextStyle(
                            fontSize: 8,
                            color:
                                textGrey,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 7,
                    ),

                    // =================================================
                    // WEIGHT + BAGS + VALUE
                    // =================================================

                    Row(
                      children: [
                        Text(
                          '${item.netWeight.toStringAsFixed(2)} kg',
                          style:
                              const TextStyle(
                            fontSize: 9,
                            fontWeight:
                                FontWeight
                                    .w700,
                            color:
                                textDark,
                          ),
                        ),

                        const SizedBox(
                          width: 14,
                        ),

                        const Icon(
                          Icons
                              .shopping_bag_outlined,
                          size: 11,
                          color:
                              textGrey,
                        ),

                        const SizedBox(
                          width: 3,
                        ),

                        Text(
                          '${item.bagCount}',
                          style:
                              const TextStyle(
                            fontSize: 8.5,
                            color:
                                textGrey,
                          ),
                        ),

                        const Spacer(),

                        Text(
                          'LKR ${item.amount.toStringAsFixed(2)}',
                          style:
                              const TextStyle(
                            fontSize: 9,
                            fontWeight:
                                FontWeight
                                    .w800,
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
                width: 5,
              ),

              const Icon(
                Icons
                    .chevron_right_rounded,
                size: 17,
                color:
                    Color(0xff98A2B3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // STATUS BADGE
  // =========================================================

  Widget _buildStatusBadge(
    String status,
    bool verified,
  ) {
    final bool rejected =
        status.toLowerCase() ==
            'rejected';

    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 3,
      ),
      decoration:
          BoxDecoration(
        color: verified
            ? const Color(
                0xffEAF6ED,
              )
            : rejected
                ? const Color(
                    0xffFDECEC,
                  )
                : const Color(
                    0xffFFF4E5,
                  ),
        borderRadius:
            BorderRadius.circular(4),
      ),
      child: Text(
        _localizedStatus(status),
        style: TextStyle(
          fontSize: 7.5,
          fontWeight:
              FontWeight.w700,
          color: verified
              ? primaryGreen
              : rejected
                  ? const Color(
                      0xffD92D20,
                    )
                  : const Color(
                      0xffD97706,
                    ),
        ),
      ),
    );
  }

  // =========================================================
  // LOCALIZED STATUS
  // =========================================================

  String _localizedStatus(
    String status,
  ) {
    switch (
        status.toLowerCase()) {
      case 'verified':
        return isSinhala
            ? 'තහවුරු කළ'
            : 'Verified';

      case 'pending':
        return isSinhala
            ? 'අපේක්ෂිත'
            : 'Pending';

      case 'rejected':
        return isSinhala
            ? 'ප්‍රතික්ෂේප කළ'
            : 'Rejected';

      default:
        return status;
    }
  }

  // =========================================================
  // EMPTY STATE
  // =========================================================

  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: primaryGreen,
      onRefresh: _loadCollections,
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(
            height: 180,
          ),

          const Icon(
            Icons.inbox_outlined,
            size: 38,
            color:
                Color(0xff98A2B3),
          ),

          const SizedBox(
            height: 8,
          ),

          Center(
            child: Text(
              isSinhala
                  ? 'එකතු කිරීම් හමු නොවීය'
                  : 'No collections found',
              style:
                  const TextStyle(
                fontSize: 11,
                fontWeight:
                    FontWeight.w600,
                color:
                    textGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================
// COLLECTION RECORD MODEL
// ===========================================================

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

  // =========================================================
  // JSON → MODEL
  // =========================================================

  factory _CollectionRecord.fromJson(
    Map<String, dynamic> json,
  ) {
    return _CollectionRecord(
      farmerName:
          json['farmer_name']?.toString() ??
              'Unknown Farmer',

      farmerId:
          json['farmer_id']?.toString() ??
              '',

      area:
          json['area']?.toString() ??
              'Bogawantalawa',

      date:
          _formatDate(
        json['collection_date'],
      ),

      time:
          _formatTime(
        json['collection_date'],
      ),

      grossWeight:
          _toDouble(
        json['gross_weight'],
      ),

      bagCount:
          _toInt(
        json['bag_count'],
      ),

      bagDeduction:
          _toDouble(
        json['bag_deduction'],
      ),

      otherDeduction:
          _toDouble(
        json['other_deduction'],
      ),

      netWeight:
          _toDouble(
        json['net_weight'],
      ),

      rate:
          _toDouble(
        json['rate'],
      ),

      amount:
          _toDouble(
        json['estimated_value'],
      ),

      status:
          _formatStatus(
        json['status'],
      ),

      remarks:
          json['remarks']?.toString() ??
              '',
    );
  }

  // =========================================================
  // DOUBLE
  // =========================================================

  static double _toDouble(
    dynamic value,
  ) {
    if (value == null) {
      return 0.0;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value.toString(),
        ) ??
        0.0;
  }

  // =========================================================
  // INTEGER
  // =========================================================

  static int _toInt(
    dynamic value,
  ) {
    if (value == null) {
      return 0;
    }

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
          value.toString(),
        ) ??
        0;
  }

  // =========================================================
  // STATUS
  // =========================================================

  static String _formatStatus(
    dynamic value,
  ) {
    final String status =
        value?.toString() ??
            'pending';

    switch (
        status.toLowerCase()) {
      case 'verified':
        return 'Verified';

      case 'pending':
        return 'Pending';

      case 'rejected':
        return 'Rejected';

      default:
        return status;
    }
  }

  // =========================================================
  // DATE
  // =========================================================

  static String _formatDate(
    dynamic value,
  ) {
    if (value == null) {
      return '';
    }

    try {
      final DateTime date =
          DateTime.parse(
        value.toString(),
      );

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

      return '${date.day} '
          '${months[date.month - 1]} '
          '${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  // =========================================================
  // TIME
  // =========================================================

  static String _formatTime(
    dynamic value,
  ) {
    if (value == null) {
      return '';
    }

    try {
      final DateTime date =
          DateTime.parse(
        value.toString(),
      );

      final int hour =
          date.hour == 0
              ? 12
              : date.hour > 12
                  ? date.hour - 12
                  : date.hour;

      final String minute =
          date.minute
              .toString()
              .padLeft(2, '0');

      final String period =
          date.hour >= 12
              ? 'PM'
              : 'AM';

      return '$hour:$minute $period';
    } catch (_) {
      return '';
    }
  }
}
