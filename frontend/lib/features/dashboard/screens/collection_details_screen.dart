import 'package:flutter/material.dart';

class CollectionDetailsScreen extends StatelessWidget {
  const CollectionDetailsScreen({
    super.key,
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

  static const Color primaryGreen =
      Color(0xFF1B6237);

  static const Color pageBg =
      Color(0xFFF7F9F7);

  static const Color textDark =
      Color(0xFF252B28);

  static const Color textMuted =
      Color(0xFF667085);

  static const Color borderColor =
      Color(0xFFE7ECE8);

  static const Color lightGreen =
      Color(0xFFEEF7F0);

  String get fullDate =>
      '$day $month $year';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,

      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),

            Expanded(
              child: SingleChildScrollView(
                physics:
                    const BouncingScrollPhysics(),

                padding:
                    const EdgeInsets.fromLTRB(
                  14,
                  12,
                  14,
                  20,
                ),

                child: Column(
                  children: [
                    /* =========================================
                       DATE CARD
                    ========================================= */

                    _buildDateHeader(),

                    const SizedBox(height: 10),

                    /* =========================================
                       DETAILS CARD
                    ========================================= */

                    _buildDetailsCard(),

                    const SizedBox(height: 12),

                    /* =========================================
                       STATUS CARD
                    ========================================= */

                    _buildStatusSection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /* =========================================================
     TOP BAR
  ========================================================= */

  Widget _buildTopBar(
    BuildContext context,
  ) {
    return Container(
      height: 54,
      color: Colors.white,

      child: Row(
        children: [
          SizedBox(
            width: 48,

            child: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },

              icon: const Icon(
                Icons
                    .arrow_back_ios_new_rounded,
                size: 17,
                color: textDark,
              ),
            ),
          ),

          const Expanded(
            child: Text(
              'Collection Details',

              textAlign:
                  TextAlign.center,

              style: TextStyle(
                fontSize: 15,
                fontWeight:
                    FontWeight.w700,
                color: textDark,
              ),
            ),
          ),

          const SizedBox(width: 48),
        ],
      ),
    );
  }

  /* =========================================================
     DATE CARD
  ========================================================= */

  Widget _buildDateHeader() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),

      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(12),

        border: Border.all(
          color: borderColor,
        ),

        gradient:
            const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,

          colors: [
            Color(0xFFF1F8F3),
            Color(0xFFEAF4EC),
          ],
        ),
      ),

      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,

            decoration:
                BoxDecoration(
              color: Colors.white,

              borderRadius:
                  BorderRadius.circular(
                9,
              ),

              border: Border.all(
                color:
                    primaryGreen
                        .withOpacity(0.08),
              ),
            ),

            child: const Icon(
              Icons
                  .calendar_month_outlined,

              color: primaryGreen,
              size: 24,
            ),
          ),

          const SizedBox(width: 12),

          Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              Text(
                fullDate,

                style:
                    const TextStyle(
                  fontSize: 13,
                  fontWeight:
                      FontWeight.w800,
                  color: primaryGreen,
                ),
              ),

              const SizedBox(
                height: 4,
              ),

              Text(
                dayName,

                style:
                    const TextStyle(
                  fontSize: 10,
                  fontWeight:
                      FontWeight.w600,
                  color: primaryGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /* =========================================================
     DETAILS CARD
  ========================================================= */

  Widget _buildDetailsCard() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.symmetric(
        horizontal: 14,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(12),

        border: Border.all(
          color: borderColor,
        ),

        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withOpacity(
              0.02,
            ),

            blurRadius: 5,

            offset:
                const Offset(0, 2),
          ),
        ],
      ),

      child: Column(
        children: [
          _buildTextDetail(
            label:
                'Collection Center',
            value:
                collectionCenter,
          ),

          _buildTextDetail(
            label: 'Collector',
            value: collector,
          ),

          _buildAmountRow(
            label: 'Weight',
            value: weight,
          ),

          _buildAmountRow(
            label:
                'Rate (LKR/kg)',
            value:
                _cleanRate(rate),
          ),

          _buildAmountRow(
            label:
                'Gross Amount',
            value:
                grossAmount,
          ),

          _buildAmountRow(
            label:
                'Deductions',
            value:
                deductions,
          ),

          _buildAmountRow(
            label:
                'Net Earnings',
            value:
                earnings,
            highlight: true,
            showDivider: false,
          ),
        ],
      ),
    );
  }

  /* =========================================================
     TEXT DETAIL
  ========================================================= */

  Widget _buildTextDetail({
    required String label,
    required String value,
  }) {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.symmetric(
        vertical: 12,
      ),

      decoration:
          const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: borderColor,
          ),
        ),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Text(
            label,

            style:
                const TextStyle(
              fontSize: 8.5,
              fontWeight:
                  FontWeight.w500,
              color: textMuted,
            ),
          ),

          const SizedBox(
            height: 4,
          ),

          Text(
            value,

            style:
                const TextStyle(
              fontSize: 10.5,
              fontWeight:
                  FontWeight.w700,
              color: textDark,
            ),
          ),
        ],
      ),
    );
  }

  /* =========================================================
     VALUE ROW
  ========================================================= */

  Widget _buildAmountRow({
    required String label,
    required String value,
    bool highlight = false,
    bool showDivider = true,
  }) {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.symmetric(
        vertical: 13,
      ),

      decoration:
          BoxDecoration(
        border: showDivider
            ? const Border(
                bottom:
                    BorderSide(
                  color:
                      borderColor,
                ),
              )
            : null,
      ),

      child: Row(
        children: [
          Expanded(
            child: Text(
              label,

              style: TextStyle(
                fontSize: 10.5,

                fontWeight:
                    highlight
                        ? FontWeight
                            .w700
                        : FontWeight
                            .w600,

                color:
                    highlight
                        ? primaryGreen
                        : textDark,
              ),
            ),
          ),

          Text(
            value,

            style: TextStyle(
              fontSize: 10.5,

              fontWeight:
                  FontWeight.w700,

              color:
                  highlight
                      ? primaryGreen
                      : textDark,
            ),
          ),
        ],
      ),
    );
  }

  /* =========================================================
     STATUS CARD
  ========================================================= */

  Widget _buildStatusSection() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),

      decoration: BoxDecoration(
        color: lightGreen,

        borderRadius:
            BorderRadius.circular(12),

        border: Border.all(
          color:
              primaryGreen
                  .withOpacity(0.08),
        ),
      ),

      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,

            decoration:
                BoxDecoration(
              color: Colors.white,

              shape:
                  BoxShape.circle,

              border:
                  Border.all(
                color:
                    primaryGreen,
                width: 1.4,
              ),
            ),

            child:
                const Icon(
              Icons
                  .check_rounded,
              size: 19,
              color:
                  primaryGreen,
            ),
          ),

          const SizedBox(width: 12),

          Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              const Text(
                'Status',

                style:
                    TextStyle(
                  fontSize: 8.5,
                  color: textMuted,
                ),
              ),

              const SizedBox(
                height: 3,
              ),

              Text(
                status,

                style:
                    const TextStyle(
                  fontSize: 11,
                  fontWeight:
                      FontWeight.w800,
                  color:
                      primaryGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /* =========================================================
     RATE
  ========================================================= */

  String _cleanRate(
    String value,
  ) {
    return value
        .replaceAll(
          'LKR ',
          '',
        )
        .replaceAll(
          '/kg',
          '',
        );
  }
}