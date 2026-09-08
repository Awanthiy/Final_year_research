import 'package:flutter/material.dart';

import '../../../core/services/language_service.dart';
import 'edit_collection_screen.dart';

class CollectionDetailsScreen extends StatefulWidget {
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

  LanguageService get languageService => LanguageService.instance;

  bool get isSinhala => languageService.isSinhala;

  bool get isVerified =>
      status.toLowerCase() == 'verified';

  @override
  State<CollectionDetailsScreen> createState() =>
      _CollectionDetailsScreenState();
}

class _CollectionDetailsScreenState
    extends State<CollectionDetailsScreen> {
  LanguageService get languageService =>
      LanguageService.instance;

  bool get isSinhala => languageService.isSinhala;

  @override
  void initState() {
    super.initState();
    languageService.addListener(_onLanguageChanged);
  }

  @override
  void dispose() {
    languageService.removeListener(_onLanguageChanged);
    super.dispose();
  }

  void _onLanguageChanged() {
    if (!mounted) return;
    setState(() {});
  }

  bool get isVerified =>
      widget.status.toLowerCase() == 'verified';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          CollectionDetailsScreen.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),

            Expanded(
              child: SingleChildScrollView(
                physics:
                    const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  24,
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    _buildFarmerCard(),

                    const SizedBox(height: 10),

                    _buildDateTimeCard(),

                    const SizedBox(height: 18),

                    Text(
                      isSinhala
                          ? 'එකතු කිරීමේ තොරතුරු'
                          : 'Collection Information',
                      style: const TextStyle(
                        color:
                            CollectionDetailsScreen.textDark,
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

                    Text(
                      isSinhala ? 'සටහන්' : 'Remarks',
                      style: const TextStyle(
                        color:
                            CollectionDetailsScreen.textDark,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 8),

                    _buildRemarksCard(),

                    const SizedBox(height: 16),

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
      height: 56,
      color: CollectionDetailsScreen.primaryGreen,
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
                color: Colors.white,
              ),
            ),
          ),

          Expanded(
            child: Text(
              isSinhala
                  ? 'එකතු කිරීමේ විස්තර'
                  : 'Collection Details',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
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
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  widget.farmerName,
                  style: const TextStyle(
                    color:
                        CollectionDetailsScreen.textDark,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  widget.farmerId,
                  style: const TextStyle(
                    color:
                        CollectionDetailsScreen.textGrey,
                    fontSize: 8.5,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  widget.area,
                  style: const TextStyle(
                    color:
                        CollectionDetailsScreen.textGrey,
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
        isVerified
            ? (isSinhala ? 'තහවුරු කළ' : 'Verified')
            : (isSinhala ? 'පොරොත්තුවෙන්' : 'Pending'),
        style: TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.w700,
          color: isVerified
              ? CollectionDetailsScreen.primaryGreen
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
            color: CollectionDetailsScreen.primaryGreen,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  isSinhala ? 'දිනය' : 'Date',
                  style: const TextStyle(
                    fontSize: 8,
                    color:
                        CollectionDetailsScreen.textGrey,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  widget.date,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color:
                        CollectionDetailsScreen.textDark,
                  ),
                ),
              ],
            ),
          ),

          Container(
            width: 1,
            height: 28,
            color:
                CollectionDetailsScreen.borderColor,
          ),

          const SizedBox(width: 12),

          const Icon(
            Icons.access_time_rounded,
            size: 16,
            color: CollectionDetailsScreen.primaryGreen,
          ),

          const SizedBox(width: 7),

          Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                isSinhala ? 'වේලාව' : 'Time',
                style: const TextStyle(
                  fontSize: 8,
                  color:
                      CollectionDetailsScreen.textGrey,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                widget.time,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color:
                      CollectionDetailsScreen.textDark,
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
            title: isSinhala
                ? 'දළ බර'
                : 'Gross Weight',
            value:
                '${widget.grossWeight.toStringAsFixed(2)} kg',
          ),

          _divider(),

          _detailRow(
            title: isSinhala
                ? 'මලු ගණන'
                : 'Bag Count',
            value: '${widget.bagCount}',
          ),

          _divider(),

          _detailRow(
            title: isSinhala
                ? 'මලු අඩු කිරීම'
                : 'Bag Deduction',
            subtitle: isSinhala
                ? 'එක් මලකට කිලෝග්‍රෑම් 1'
                : '1 kg per bag',
            value:
                '- ${widget.bagDeduction.toStringAsFixed(2)} kg',
            valueColor:
                const Color(0xffD92D20),
          ),

          _divider(),

          _detailRow(
            title: isSinhala
                ? 'වෙනත් අඩු කිරීම'
                : 'Other Deduction',
            subtitle: isSinhala
                ? 'ප්‍රවාහන / වෙනත්'
                : 'Transport / Other',
            value:
                '- ${widget.otherDeduction.toStringAsFixed(2)} kg',
            valueColor:
                const Color(0xffD92D20),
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
        color: CollectionDetailsScreen.lightGreen,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: CollectionDetailsScreen.primaryGreen
              .withOpacity(0.08),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isSinhala ? 'ශුද්ධ බර' : 'Net Weight',
                  style: const TextStyle(
                    color:
                        CollectionDetailsScreen.textGrey,
                    fontSize: 10,
                  ),
                ),
              ),

              Text(
                '${widget.netWeight.toStringAsFixed(2)} kg',
                style: const TextStyle(
                  color:
                      CollectionDetailsScreen.primaryGreen,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Divider(
            height: 1,
            color: CollectionDetailsScreen.primaryGreen
                .withOpacity(0.12),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: Text(
                  isSinhala
                      ? 'අනුපාතය (LKR/kg)'
                      : 'Rate (LKR/kg)',
                  style: const TextStyle(
                    color:
                        CollectionDetailsScreen.textGrey,
                    fontSize: 10,
                  ),
                ),
              ),

              Text(
                'LKR ${widget.rate.toStringAsFixed(2)}',
                style: const TextStyle(
                  color:
                      CollectionDetailsScreen.textDark,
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
          color: CollectionDetailsScreen.primaryGreen
              .withOpacity(0.08),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              isSinhala
                  ? 'ඇස්තමේන්තුගත වටිනාකම'
                  : 'Estimated Value',
              style: const TextStyle(
                color:
                    CollectionDetailsScreen.primaryGreen,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          Text(
            'LKR ${widget.totalValue.toStringAsFixed(2)}',
            style: const TextStyle(
              color:
                  CollectionDetailsScreen.primaryGreen,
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
            color: CollectionDetailsScreen.primaryGreen,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              widget.remarks.isEmpty
                  ? (isSinhala
                      ? 'සටහන් කිසිවක් එකතු කර නැත.'
                      : 'No remarks added.')
                  : widget.remarks,
              style: const TextStyle(
                color:
                    CollectionDetailsScreen.textGrey,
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
                farmerId: widget.farmerId,
                farmerName: widget.farmerName,
                date: widget.date,
                grossWeight: widget.grossWeight,
                bagCount: widget.bagCount,
                otherDeduction:
                    widget.otherDeduction,
                rate: widget.rate,
                remarks: widget.remarks,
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

        label: Text(
          isSinhala
              ? 'එකතු කිරීම සංස්කරණය කරන්න'
              : 'Edit Collection',
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),

        style: ElevatedButton.styleFrom(
          backgroundColor:
              CollectionDetailsScreen.primaryGreen,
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
                ? CollectionDetailsScreen.primaryGreen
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
                      ? (isSinhala
                          ? 'එකතු කිරීම තහවුරු කර ඇත'
                          : 'Collection Verified')
                      : (isSinhala
                          ? 'එකතු කිරීම තහවුරු කිරීම සඳහා පොරොත්තුවෙන්'
                          : 'Collection Pending'),
                  style: TextStyle(
                    color: isVerified
                        ? CollectionDetailsScreen
                            .primaryGreen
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
                      ? (isSinhala
                          ? 'මෙම එකතු කිරීම පරිපාලකයා විසින් තහවුරු කර ඇති බැවින් තවදුරටත් සංස්කරණය කළ නොහැක.'
                          : 'This collection has been verified by the administrator and can no longer be edited.')
                      : (isSinhala
                          ? 'මෙම එකතු කිරීම තහවුරු කිරීම සඳහා පොරොත්තුවෙන් පවතී. පරිපාලකයා තහවුරු කිරීමට පෙර වැරදි තොරතුරු සංස්කරණය කළ හැක.'
                          : 'This collection is waiting for verification. You can edit incorrect details before the administrator verifies it.'),
                  style: const TextStyle(
                    color:
                        CollectionDetailsScreen.textGrey,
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
    Color valueColor =
        CollectionDetailsScreen.textDark,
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
                    color:
                        CollectionDetailsScreen.textDark,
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
                      color:
                          CollectionDetailsScreen.textGrey,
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
      color:
          CollectionDetailsScreen.borderColor,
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
        color:
            CollectionDetailsScreen.borderColor,
      ),
    );
  }
}
