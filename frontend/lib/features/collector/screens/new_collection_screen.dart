import 'package:flutter/material.dart';

class NewCollectionScreen extends StatefulWidget {
  const NewCollectionScreen({super.key});

  @override
  State<NewCollectionScreen> createState() =>
      _NewCollectionScreenState();
}

class _NewCollectionScreenState extends State<NewCollectionScreen> {
  static const Color primaryGreen = Color(0xff0B6B2D);
  static const Color lightGreen = Color(0xffEEF8F1);
  static const Color backgroundColor = Color(0xffF7F9F7);
  static const Color textDark = Color(0xff172033);
  static const Color textGrey = Color(0xff667085);
  static const Color borderColor = Color(0xffE7EBE8);

  final TextEditingController _farmerIdController =
      TextEditingController();
  final TextEditingController _grossWeightController =
      TextEditingController();
  final TextEditingController _otherDeductionController =
      TextEditingController(text: '0.0');
  final TextEditingController _remarksController =
      TextEditingController();

  bool _farmerFound = false;
  int _bagCount = 1;

  final double _ratePerKg = 116.00;

  @override
  void dispose() {
    _farmerIdController.dispose();
    _grossWeightController.dispose();
    _otherDeductionController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  double get _grossWeight =>
      double.tryParse(_grossWeightController.text) ?? 0;

  double get _bagDeduction => _bagCount * 1.0;

  double get _otherDeduction =>
      double.tryParse(_otherDeductionController.text) ?? 0;

  double get _netWeight {
    final value =
        _grossWeight - _bagDeduction - _otherDeduction;

    return value < 0 ? 0 : value;
  }

  double get _estimatedValue =>
      _netWeight * _ratePerKg;

  void _findFarmer() {
    if (_farmerIdController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a Farmer ID.'),
        ),
      );
      return;
    }

    // TODO:
    // Backend eken farmer ID eka search karanna.
    //
    // Temporary UI testing:
    setState(() {
      _farmerFound = true;
    });
  }

  void _confirmCollection() {
    if (!_farmerFound) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please find a farmer first.'),
        ),
      );
      return;
    }

    if (_grossWeight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid gross weight.'),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _buildConfirmationSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                18,
                18,
                18,
                18,
              ),
              decoration: const BoxDecoration(
                color: primaryGreen,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                ),
              ),
              child: const Text(
                'New Collection',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  18,
                  18,
                  18,
                  28,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Farmer Identification
                    const Text(
                      '1. Farmer Identification',
                      style: TextStyle(
                        color: textDark,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _farmerIdController,
                            textCapitalization:
                                TextCapitalization.characters,
                            decoration: _inputDecoration(
                              hint: 'Enter Farmer ID',
                              icon: Icons.badge_outlined,
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _findFarmer,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryGreen,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(13),
                              ),
                            ),
                            child: const Text(
                              'Find',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (_farmerFound) ...[
                      const SizedBox(height: 12),
                      _buildFarmerCard(),
                    ],

                    const SizedBox(height: 26),

                    // Gross Weight
                    const Text(
                      '2. Gross Weight',
                      style: TextStyle(
                        color: textDark,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: _grossWeightController,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) => setState(() {}),
                      decoration: _inputDecoration(
                        hint: 'Enter gross weight',
                        icon: Icons.scale_outlined,
                        suffix: 'kg',
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Bag Count
                    const Text(
                      '3. Bag Count',
                      style: TextStyle(
                        color: textDark,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: _fieldDecoration(),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.shopping_bag_outlined,
                            color: primaryGreen,
                          ),

                          const SizedBox(width: 12),

                          const Expanded(
                            child: Text(
                              'Number of bags',
                              style: TextStyle(
                                color: textGrey,
                                fontSize: 13,
                              ),
                            ),
                          ),

                          IconButton(
                            onPressed: () {
                              if (_bagCount > 1) {
                                setState(() {
                                  _bagCount--;
                                });
                              }
                            },
                            icon: const Icon(
                              Icons.remove_circle_outline_rounded,
                            ),
                          ),

                          Text(
                            '$_bagCount',
                            style: const TextStyle(
                              color: textDark,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),

                          IconButton(
                            onPressed: () {
                              setState(() {
                                _bagCount++;
                              });
                            },
                            icon: const Icon(
                              Icons.add_circle_outline_rounded,
                              color: primaryGreen,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Deductions
                    const Text(
                      '4. Deductions',
                      style: TextStyle(
                        color: textDark,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 10),

                    _buildReadOnlyValue(
                      title: 'Bag Deduction',
                      subtitle: '1 kg per bag',
                      value:
                          '${_bagDeduction.toStringAsFixed(1)} kg',
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller:
                          _otherDeductionController,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) => setState(() {}),
                      decoration: _inputDecoration(
                        hint:
                            'Other deduction (transport / other)',
                        icon:
                            Icons.local_shipping_outlined,
                        suffix: 'kg',
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Calculated Summary
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        color: lightGreen,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color:
                              primaryGreen.withOpacity(0.10),
                        ),
                      ),
                      child: Column(
                        children: [
                          _summaryRow(
                            'Net Weight',
                            '${_netWeight.toStringAsFixed(1)} kg',
                            highlight: true,
                          ),

                          const SizedBox(height: 12),

                          _summaryRow(
                            'Rate (LKR / kg)',
                            _ratePerKg.toStringAsFixed(2),
                          ),

                          const SizedBox(height: 12),

                          Divider(
                            color:
                                primaryGreen.withOpacity(0.15),
                          ),

                          const SizedBox(height: 10),

                          _summaryRow(
                            'Estimated Value',
                            'LKR ${_estimatedValue.toStringAsFixed(2)}',
                            highlight: true,
                            large: true,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Remarks
                    const Text(
                      '5. Remarks (Optional)',
                      style: TextStyle(
                        color: textDark,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: _remarksController,
                      minLines: 2,
                      maxLines: 4,
                      decoration: _inputDecoration(
                        hint: 'Add any remarks...',
                        icon: Icons.notes_rounded,
                      ),
                    ),

                    const SizedBox(height: 26),

                    // Confirm Button
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton.icon(
                        onPressed: _confirmCollection,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryGreen,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(
                          Icons.check_circle_outline_rounded,
                        ),
                        label: const Text(
                          'Review & Confirm',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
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

  Widget _buildFarmerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: primaryGreen.withOpacity(0.12),
        ),
      ),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 23,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.person_rounded,
              color: primaryGreen,
              size: 28,
            ),
          ),

          SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FRM00125',
                  style: TextStyle(
                    color: primaryGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Kamal Perera',
                  style: TextStyle(
                    color: textDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Bogawantalawa',
                  style: TextStyle(
                    color: textGrey,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          Icon(
            Icons.check_circle_rounded,
            color: primaryGreen,
          ),
        ],
      ),
    );
  }

  Widget _buildReadOnlyValue({
    required String title,
    required String subtitle,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _fieldDecoration(),
      child: Row(
        children: [
          const Icon(
            Icons.remove_circle_outline_rounded,
            color: primaryGreen,
          ),

          const SizedBox(width: 12),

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
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: textGrey,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          Text(
            value,
            style: const TextStyle(
              color: textDark,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool highlight = false,
    bool large = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: textGrey,
              fontSize: 13,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: highlight
                ? primaryGreen
                : textDark,
            fontSize: large ? 20 : 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    String? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xff98A2B3),
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        color: primaryGreen,
      ),
      suffixText: suffix,
      suffixStyle: const TextStyle(
        color: textGrey,
        fontWeight: FontWeight.w600,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: borderColor,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: borderColor,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: primaryGreen,
          width: 1.4,
        ),
      ),
    );
  }

  BoxDecoration _fieldDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(
        color: borderColor,
      ),
    );
  }

  Widget _buildConfirmationSheet() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        20,
        20,
        20,
        30,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(26),
          topRight: Radius.circular(26),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 45,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xffD0D5DD),
                borderRadius: BorderRadius.circular(20),
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              'Confirm Collection',
              style: TextStyle(
                color: textDark,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 20),

            _summaryRow(
              'Gross Weight',
              '${_grossWeight.toStringAsFixed(1)} kg',
            ),

            const SizedBox(height: 11),

            _summaryRow(
              'Bag Count',
              '$_bagCount',
            ),

            const SizedBox(height: 11),

            _summaryRow(
              'Bag Deduction',
              '${_bagDeduction.toStringAsFixed(1)} kg',
            ),

            const SizedBox(height: 11),

            _summaryRow(
              'Other Deduction',
              '${_otherDeduction.toStringAsFixed(1)} kg',
            ),

            const Divider(height: 28),

            _summaryRow(
              'Net Weight',
              '${_netWeight.toStringAsFixed(1)} kg',
              highlight: true,
            ),

            const SizedBox(height: 11),

            _summaryRow(
              'Rate',
              'LKR ${_ratePerKg.toStringAsFixed(2)}',
            ),

            const SizedBox(height: 11),

            _summaryRow(
              'Estimated Value',
              'LKR ${_estimatedValue.toStringAsFixed(2)}',
              highlight: true,
              large: true,
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryGreen,
                      side: const BorderSide(
                        color: primaryGreen,
                      ),
                      minimumSize:
                          const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(13),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);

                      // TODO:
                      // Backend save collection API call here.

                      ScaffoldMessenger.of(context)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Collection saved successfully.',
                          ),
                          backgroundColor: primaryGreen,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize:
                          const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(13),
                      ),
                    ),
                    child: const Text(
                      'Confirm & Save',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}