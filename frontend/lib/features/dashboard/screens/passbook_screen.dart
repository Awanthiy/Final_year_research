import 'package:flutter/material.dart';

class PassbookScreen extends StatelessWidget {
  const PassbookScreen({super.key});

  static const Color primaryGreen = Color(0xFF1B6237);
  static const Color darkGreen = Color(0xFF0F4C27);
  static const Color pageBg = Color(0xFFF7F9F7);
  static const Color borderColor = Color(0xFFE4E9E5);
  static const Color lightGreen = Color(0xFFEAF3EC);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  14,
                  8,
                  14,
                  16,
                ),
                children: [
                  _buildDateSelector(),

                  const SizedBox(height: 12),

                  _buildSummaryCard(),

                  const SizedBox(height: 14),

                  const Text(
                    'Collection Records',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF27322C),
                    ),
                  ),

                  const SizedBox(height: 8),

                  const _CollectionRecordCard(),

                  const SizedBox(height: 14),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.download_rounded,
                        size: 18,
                      ),
                      label: const Text(
                        'Download Statement (PDF)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryGreen,
                        side: const BorderSide(
                          color: primaryGreen,
                          width: 1.2,
                        ),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(10),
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
    );
  }

  /* =========================================================
     HEADER
  ========================================================= */

  Widget _buildHeader(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 10,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              Navigator.of(context).maybePop();
            },
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18,
            ),
            color: const Color(0xFF27322C),
          ),

          const Expanded(
            child: Text(
              'Digital Passbook',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF202623),
              ),
            ),
          ),

          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.download_rounded,
              size: 20,
            ),
            color: const Color(0xFF27322C),
          ),
        ],
      ),
    );
  }

  /* =========================================================
     DATE SELECTOR
  ========================================================= */

  Widget _buildDateSelector() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.calendar_month_outlined,
            size: 18,
            color: Color(0xFF57625B),
          ),

          const SizedBox(width: 10),

          const Expanded(
            child: Text(
              '01 May 2024 - 31 May 2024',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF303834),
              ),
            ),
          ),

          const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 20,
            color: Color(0xFF5C655F),
          ),
        ],
      ),
    );
  }

  /* =========================================================
     SUMMARY
  ========================================================= */

  Widget _buildSummaryCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            decoration: const BoxDecoration(
              color: lightGreen,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(10),
              ),
            ),
            child: const Text(
              'Summary',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF27322C),
              ),
            ),
          ),

          const _SummaryRow(
            label: 'Total Weight',
            value: '420.0 kg',
          ),

          const _SummaryRow(
            label: 'Total Earnings',
            value: 'LKR 48,650.00',
          ),

          const _SummaryRow(
            label: 'Total Deductions',
            value: 'LKR 850.00',
          ),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            decoration: const BoxDecoration(
              color: lightGreen,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(10),
              ),
            ),
            child: const Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Net Amount',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF27322C),
                  ),
                ),

                Text(
                  'LKR 47,800.00',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: primaryGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* =========================================================
   SUMMARY ROW
========================================================= */

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 8,
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              color: Color(0xFF424A45),
            ),
          ),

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

/* =========================================================
   COLLECTION RECORD CARD
========================================================= */

class _CollectionRecordCard extends StatelessWidget {
  const _CollectionRecordCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFE4E9E5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 9,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFFEAF3EC),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(10),
              ),
            ),
            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '20 May 2024',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1B6237),
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDEEDF),
                    borderRadius:
                        BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Verified',
                    style: TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1B6237),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(
              14,
              10,
              10,
              12,
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    children: [
                      _RecordRow(
                        label: 'Gross Weight',
                        value: '58.50 kg',
                      ),

                      _RecordRow(
                        label: 'Deductions',
                        value: '0.00 kg',
                      ),

                      _RecordRow(
                        label: 'Net Weight',
                        value: '58.50 kg',
                      ),

                      _RecordRow(
                        label: 'Rate',
                        value: 'LKR 45.00/kg',
                      ),

                      _RecordRow(
                        label: 'Amount',
                        value: 'LKR 2,632.50',
                        highlight: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                const Icon(
                  Icons.chevron_right_rounded,
                  size: 22,
                  color: Color(0xFF555E58),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* =========================================================
   RECORD ROW
========================================================= */

class _RecordRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _RecordRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 3,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 9.5,
                color: Color(0xFF424A45),
              ),
            ),
          ),

          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: highlight
                    ? const Color(0xFF1B6237)
                    : const Color(0xFF303834),
              ),
            ),
          ),
        ],
      ),
    );
  }
}