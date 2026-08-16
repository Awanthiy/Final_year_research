import 'package:flutter/material.dart';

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
  static const Color backgroundColor = Color(0xffF7F9F7);
  static const Color textDark = Color(0xff172033);
  static const Color textGrey = Color(0xff667085);
  static const Color borderColor = Color(0xffE7EBE8);

  bool get isVerified => status.toLowerCase() == 'verified';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Collection Details',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // =====================================================
            // FARMER CARD
            // =====================================================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: _cardDecoration(),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: lightGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: primaryGreen,
                      size: 28,
                    ),
                  ),

                  const SizedBox(width: 13),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          farmerId,
                          style: const TextStyle(
                            color: primaryGreen,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          farmerName,
                          style: const TextStyle(
                            color: textDark,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          area,
                          style: const TextStyle(
                            color: textGrey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isVerified
                          ? lightGreen
                          : const Color(0xffFFF4E5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isVerified
                              ? Icons.check_circle_rounded
                              : Icons.schedule_rounded,
                          size: 15,
                          color: isVerified
                              ? primaryGreen
                              : Colors.orange,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          status,
                          style: TextStyle(
                            color: isVerified
                                ? primaryGreen
                                : Colors.orange,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // =====================================================
            // DATE / TIME
            // =====================================================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: _cardDecoration(),
              child: Row(
                children: [
                  _smallIcon(
                    Icons.calendar_month_outlined,
                  ),
                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Collection Date',
                          style: TextStyle(
                            color: textGrey,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          date,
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
                    width: 1,
                    height: 40,
                    color: borderColor,
                  ),

                  const SizedBox(width: 14),

                  _smallIcon(
                    Icons.access_time_rounded,
                  ),

                  const SizedBox(width: 10),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Time',
                        style: TextStyle(
                          color: textGrey,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        time,
                        style: const TextStyle(
                          color: textDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            const Text(
              'Collection Information',
              style: TextStyle(
                color: textDark,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 12),

            // =====================================================
            // COLLECTION DETAILS
            // =====================================================
            Container(
              width: double.infinity,
              decoration: _cardDecoration(),
              child: Column(
                children: [
                  _detailRow(
                    icon: Icons.scale_outlined,
                    title: 'Gross Weight',
                    value: '${grossWeight.toStringAsFixed(1)} kg',
                  ),

                  _divider(),

                  _detailRow(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Bag Count',
                    value: '$bagCount',
                  ),

                  _divider(),

                  _detailRow(
                    icon: Icons.remove_circle_outline_rounded,
                    title: 'Bag Deduction',
                    subtitle: '1 kg per bag',
                    value:
                        '- ${bagDeduction.toStringAsFixed(1)} kg',
                    valueColor: Colors.redAccent,
                  ),

                  _divider(),

                  _detailRow(
                    icon: Icons.local_shipping_outlined,
                    title: 'Other Deduction',
                    subtitle: 'Transport / Other',
                    value:
                        '- ${otherDeduction.toStringAsFixed(1)} kg',
                    valueColor: Colors.redAccent,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // =====================================================
            // NET WEIGHT / RATE
            // =====================================================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: primaryGreen.withOpacity(0.10),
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
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Text(
                        '${netWeight.toStringAsFixed(1)} kg',
                        style: const TextStyle(
                          color: primaryGreen,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  Divider(
                    height: 1,
                    color: primaryGreen.withOpacity(0.13),
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Rate (LKR / kg)',
                          style: TextStyle(
                            color: textGrey,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Text(
                        'LKR ${rate.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: textDark,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // =====================================================
            // TOTAL VALUE
            // =====================================================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 20,
              ),
              decoration: BoxDecoration(
                color: primaryGreen,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estimated Value',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Net weight × rate',
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'LKR ${totalValue.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // =====================================================
            // REMARKS
            // =====================================================
            const Text(
              'Remarks',
              style: TextStyle(
                color: textDark,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 10),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: _cardDecoration(),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.notes_rounded,
                    color: primaryGreen,
                    size: 21,
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      remarks.isEmpty
                          ? 'No remarks added.'
                          : remarks,
                      style: const TextStyle(
                        color: textGrey,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // =====================================================
            // INFO
            // =====================================================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xffF1F7F2),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: primaryGreen,
                    size: 20,
                  ),
                  SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Verified collection records cannot be changed by the collector. Contact the administrator if a correction is required.',
                      style: TextStyle(
                        color: textGrey,
                        fontSize: 11,
                        height: 1.45,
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

  // =========================================================
  // DETAIL ROW
  // =========================================================

  Widget _detailRow({
    required IconData icon,
    required String title,
    required String value,
    String? subtitle,
    Color valueColor = textDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      child: Row(
        children: [
          _smallIcon(icon),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: textGrey,
                      fontSize: 10,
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
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallIcon(IconData icon) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        icon,
        color: primaryGreen,
        size: 20,
      ),
    );
  }

  Widget _divider() {
    return const Divider(
      height: 1,
      color: borderColor,
      indent: 16,
      endIndent: 16,
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: borderColor,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.025),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}