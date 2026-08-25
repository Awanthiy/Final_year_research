import 'package:flutter/material.dart';
import 'edit_collection_screen.dart';

class CollectionDetailsScreen extends StatelessWidget {
  const CollectionDetailsScreen({
    super.key,
    this.farmerId = 'FRM00125',
    this.farmerName = 'Kamal Perera',
    this.area = 'Bogawantalawa',
    this.date = '23 May 2026',
    this.time = '08:45 AM',
    this.grossWeight = 26.0,
    this.bagCount = 1,
    this.bagDeduction = 1.0,
    this.otherDeduction = 0.5,
    this.netWeight = 24.5,
    this.rate = 116.0,
    this.totalValue = 2842.0,
    this.remarks = 'Good quality leaves.',
    this.status = 'Verified',
  });

  final String farmerId;
  final String farmerName;
  final String area;

  final String date;
  final String time;

  final double grossWeight;
  final int bagCount;
  final double bagDeduction;
  final double otherDeduction;

  final double netWeight;
  final double rate;
  final double totalValue;

  final String remarks;
  final String status;

  static const Color primaryGreen = Color(0xff0B6B2D);
  static const Color lightGreen = Color(0xffEEF8F1);
  static const Color backgroundColor = Color(0xffF8FAF9);
  static const Color textDark = Color(0xff172033);
  static const Color textGrey = Color(0xff667085);
  static const Color borderColor = Color(0xffE7EBE8);

  bool get isVerified =>
      status.toLowerCase() == 'verified';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFarmerCard(),

                    const SizedBox(height: 10),

                    _buildDateTimeCard(),

                    const SizedBox(height: 18),

                    const Text(
                      'Collection Information',
                      style: TextStyle(
                        color: textDark,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 8),

                    _buildCollectionDetailsCard(),

                    const SizedBox(height: 10),

                    _buildNetWeightCard(),

                    const SizedBox(height: 10),

                    _buildTotalValueCard(),

                    const SizedBox(height: 18),

                    const Text(
                      'Remarks',
                      style: TextStyle(
                        color: textDark,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 8),

                    _buildRemarksCard(),

                    const SizedBox(height: 16),

                    // Pending collection only
                    if (!isVerified) ...[
                      _buildEditButton(context),
                      const SizedBox(height: 10),
                    ],

                    _buildInfoCard(),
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
     HEADER
  ========================================================= */

  Widget _buildHeader(BuildContext context) {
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
                Icons.arrow_back_ios_new_rounded,
                size: 17,
                color: textDark,
              ),
            ),
          ),

          const Expanded(
            child: Text(
              'Collection Details',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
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
     FARMER CARD
  ========================================================= */

  Widget _buildFarmerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  farmerName,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  farmerId,
                  style: const TextStyle(
                    color: textGrey,
                    fontSize: 8.5,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  area,
                  style: const TextStyle(
                    color: textGrey,
                    fontSize: 8.5,
                  ),
                ),
              ],
            ),
          ),

          _buildStatusBadge(),
        ],
      ),
    );
  }

  /* =========================================================
     STATUS
  ========================================================= */

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: isVerified
            ? const Color(0xffEAF6ED)
            : const Color(0xffFFF4E5),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.w700,
          color: isVerified
              ? primaryGreen
              : const Color(0xffD97706),
        ),
      ),
    );
  }

  /* =========================================================
     DATE / TIME
  ========================================================= */

  Widget _buildDateTimeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 12,
      ),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          const Icon(
            Icons.calendar_month_outlined,
            size: 17,
            color: primaryGreen,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Date',
                  style: TextStyle(
                    fontSize: 8,
                    color: textGrey,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: textDark,
                  ),
                ),
              ],
            ),
          ),

          Container(
            width: 1,
            height: 28,
            color: borderColor,
          ),

          const SizedBox(width: 12),

          const Icon(
            Icons.access_time_rounded,
            size: 16,
            color: primaryGreen,
          ),

          const SizedBox(width: 7),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Time',
                style: TextStyle(
                  fontSize: 8,
                  color: textGrey,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                time,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: textDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /* =========================================================
     COLLECTION DETAILS
  ========================================================= */

  Widget _buildCollectionDetailsCard() {
    return Container(
      width: double.infinity,
      decoration: _cardDecoration(),
      child: Column(
        children: [
          _detailRow(
            title: 'Gross Weight',
            value:
                '${grossWeight.toStringAsFixed(2)} kg',
          ),

          _divider(),

          _detailRow(
            title: 'Bag Count',
            value: '$bagCount',
          ),

          _divider(),

          _detailRow(
            title: 'Bag Deduction',
            subtitle: '1 kg per bag',
            value:
                '- ${bagDeduction.toStringAsFixed(2)} kg',
            valueColor: const Color(0xffD92D20),
          ),

          _divider(),

          _detailRow(
            title: 'Other Deduction',
            subtitle: 'Transport / Other',
            value:
                '- ${otherDeduction.toStringAsFixed(2)} kg',
            valueColor: const Color(0xffD92D20),
          ),
        ],
      ),
    );
  }

  /* =========================================================
     NET WEIGHT + RATE
  ========================================================= */

  Widget _buildNetWeightCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: primaryGreen.withOpacity(0.08),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Net Weight',
                  style: TextStyle(
                    color: textGrey,
                    fontSize: 10,
                  ),
                ),
              ),

              Text(
                '${netWeight.toStringAsFixed(2)} kg',
                style: const TextStyle(
                  color: primaryGreen,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Divider(
            height: 1,
            color: primaryGreen.withOpacity(0.12),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              const Expanded(
                child: Text(
                  'Rate (LKR/kg)',
                  style: TextStyle(
                    color: textGrey,
                    fontSize: 10,
                  ),
                ),
              ),

              Text(
                'LKR ${rate.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: textDark,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /* =========================================================
     ESTIMATED VALUE
  ========================================================= */

  Widget _buildTotalValueCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: const Color(0xffF0F7F2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: primaryGreen.withOpacity(0.08),
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Estimated Value',
              style: TextStyle(
                color: primaryGreen,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          Text(
            'LKR ${totalValue.toStringAsFixed(2)}',
            style: const TextStyle(
              color: primaryGreen,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  /* =========================================================
     REMARKS
  ========================================================= */

  Widget _buildRemarksCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: _cardDecoration(),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.notes_rounded,
            size: 17,
            color: primaryGreen,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              remarks.isEmpty
                  ? 'No remarks added.'
                  : remarks,
              style: const TextStyle(
                color: textGrey,
                fontSize: 10,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /* =========================================================
     EDIT BUTTON
     PENDING ONLY
  ========================================================= */

  Widget _buildEditButton(
    BuildContext context,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton.icon(
        onPressed: () async {
          final bool? updated =
              await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  EditCollectionScreen(
                farmerId: farmerId,
                farmerName: farmerName,
                date: date,
                grossWeight: grossWeight,
                bagCount: bagCount,
                otherDeduction:
                    otherDeduction,
                rate: rate,
                remarks: remarks,
              ),
            ),
          );

          /*
           * EditCollectionScreen
           * successful save කරාම:
           *
           * Navigator.pop(context, true);
           *
           * කියලා return කරනවා.
           */

          if (updated == true &&
              context.mounted) {
            // Close details page and tell
            // My Collections page to refresh.
            Navigator.pop(
              context,
              true,
            );
          }
        },

        icon: const Icon(
          Icons.edit_outlined,
          size: 17,
        ),

        label: const Text(
          'Edit Collection',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),

        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(9),
          ),
        ),
      ),
    );
  }

  /* =========================================================
     STATUS INFORMATION
  ========================================================= */

  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isVerified
            ? const Color(0xffF1F7F2)
            : const Color(0xffFFF8E8),
        borderRadius:
            BorderRadius.circular(9),
        border: Border.all(
          color: isVerified
              ? const Color(0xffDCEBDF)
              : const Color(0xffF4E2B8),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            isVerified
                ? Icons.lock_outline_rounded
                : Icons.edit_note_rounded,
            color: isVerified
                ? primaryGreen
                : const Color(0xffB7791F),
            size: 17,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  isVerified
                      ? 'Collection Verified'
                      : 'Collection Pending',
                  style: TextStyle(
                    color: isVerified
                        ? primaryGreen
                        : const Color(
                            0xff9A6700,
                          ),
                    fontSize: 9.5,
                    fontWeight:
                        FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  isVerified
                      ? 'This collection has been verified by the administrator and can no longer be edited.'
                      : 'This collection is waiting for verification. You can edit incorrect details before the administrator verifies it.',
                  style: const TextStyle(
                    color: textGrey,
                    fontSize: 9,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /* =========================================================
     DETAIL ROW
  ========================================================= */

  Widget _detailRow({
    required String title,
    required String value,
    String? subtitle,
    Color valueColor = textDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 11,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 10,
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),

                if (subtitle != null) ...[
                  const SizedBox(height: 2),

                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: textGrey,
                      fontSize: 8,
                    ),
                  ),
                ],
              ],
            ),
          ),

          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return const Divider(
      height: 1,
      color: borderColor,
      indent: 13,
      endIndent: 13,
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius:
          BorderRadius.circular(10),
      border: Border.all(
        color: borderColor,
      ),
    );
  }
}