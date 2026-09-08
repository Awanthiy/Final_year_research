import 'package:flutter/material.dart';

import '../../../core/services/language_service.dart';

class EditCollectionScreen extends StatefulWidget {
  const EditCollectionScreen({
    super.key,
    required this.farmerId,
    required this.farmerName,
    required this.date,
    required this.grossWeight,
    required this.bagCount,
    required this.otherDeduction,
    required this.rate,
    required this.remarks,
  });

  final String farmerId;
  final String farmerName;
  final String date;

  final double grossWeight;
  final int bagCount;
  final double otherDeduction;
  final double rate;

  final String remarks;

  @override
  State<EditCollectionScreen> createState() =>
      _EditCollectionScreenState();
}

class _EditCollectionScreenState
    extends State<EditCollectionScreen> {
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

  static const Color lightGreen =
      Color(0xffEEF8F1);

  // =========================================================
  // LANGUAGE SERVICE
  // =========================================================

  final LanguageService languageService =
      LanguageService.instance;

  late final TextEditingController
      _grossWeightController;

  late final TextEditingController
      _otherDeductionController;

  late final TextEditingController
      _remarksController;

  late int _bagCount;

  bool _isSaving = false;

  // =========================================================
  // INIT
  // =========================================================

  @override
  void initState() {
    super.initState();

    languageService.addListener(
      _onLanguageChanged,
    );

    _grossWeightController =
        TextEditingController(
      text: widget.grossWeight
          .toStringAsFixed(2),
    );

    _otherDeductionController =
        TextEditingController(
      text: widget.otherDeduction
          .toStringAsFixed(2),
    );

    _remarksController =
        TextEditingController(
      text: widget.remarks,
    );

    _bagCount = widget.bagCount;
  }

  @override
  void dispose() {
    languageService.removeListener(
      _onLanguageChanged,
    );

    _grossWeightController.dispose();
    _otherDeductionController.dispose();
    _remarksController.dispose();

    super.dispose();
  }

  void _onLanguageChanged() {
    if (!mounted) return;

    setState(() {});
  }

  // =========================================================
  // CALCULATIONS
  // =========================================================

  double get _grossWeight =>
      double.tryParse(
        _grossWeightController.text,
      ) ??
      0;

  double get _bagDeduction =>
      _bagCount * 1.0;

  double get _otherDeduction =>
      double.tryParse(
        _otherDeductionController.text,
      ) ??
      0;

  double get _netWeight {
    final value =
        _grossWeight -
            _bagDeduction -
            _otherDeduction;

    return value < 0 ? 0 : value;
  }

  double get _estimatedValue =>
      _netWeight * widget.rate;

  // =========================================================
  // SAVE CHANGES
  // =========================================================

  Future<void> _saveChanges() async {
    final bool isSinhala =
        languageService.isSinhala;

    if (_grossWeight <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            isSinhala
                ? 'කරුණාකර වලංගු දළ බරක් ඇතුළත් කරන්න.'
                : 'Please enter a valid gross weight.',
          ),
        ),
      );

      return;
    }

    if (_netWeight <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            isSinhala
                ? 'ශුද්ධ බර ශුන්‍යයට වඩා වැඩි විය යුතුය.'
                : 'Net weight must be greater than zero.',
          ),
        ),
      );

      return;
    }

    setState(() {
      _isSaving = true;
    });

    /*
      TODO:
      Backend update API call here.

      Send:
      farmerId
      grossWeight
      bagCount
      bagDeduction
      otherDeduction
      netWeight
      rate
      estimatedValue
      remarks

      IMPORTANT:
      This screen should only be accessible when
      collection status == Pending.
    */

    await Future.delayed(
      const Duration(
        milliseconds: 500,
      ),
    );

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(
          languageService.isSinhala
              ? 'එකතු කිරීම සාර්ථකව යාවත්කාලීන කරන ලදී.'
              : 'Collection updated successfully.',
        ),
        backgroundColor:
            primaryGreen,
      ),
    );

    Navigator.pop(
      context,
      true,
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          backgroundColor,

      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child:
                  SingleChildScrollView(
                physics:
                    const BouncingScrollPhysics(),

                padding:
                    const EdgeInsets.fromLTRB(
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

                    const SizedBox(
                      height: 16,
                    ),

                    _fieldLabel(
                      languageService.isSinhala
                          ? 'දිනය'
                          : 'Date',
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    _readOnlyField(
                      widget.date,
                    ),

                    const SizedBox(
                      height: 13,
                    ),

                    Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              _fieldLabel(
                                languageService.isSinhala
                                    ? 'දළ බර (kg)'
                                    : 'Gross Weight (kg)',
                              ),

                              const SizedBox(
                                height: 6,
                              ),

                              TextField(
                                controller:
                                    _grossWeightController,

                                keyboardType:
                                    const TextInputType
                                        .numberWithOptions(
                                  decimal: true,
                                ),

                                onChanged: (_) {
                                  setState(() {});
                                },

                                decoration:
                                    _inputDecoration(
                                  hint: '0.00',
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(
                          width: 10,
                        ),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              _fieldLabel(
                                languageService.isSinhala
                                    ? 'බෑග් ගණන'
                                    : 'Bag Count',
                              ),

                              const SizedBox(
                                height: 6,
                              ),

                              Container(
                                height: 46,

                                decoration:
                                    _fieldDecoration(),

                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment
                                          .spaceAround,

                                  children: [
                                    InkWell(
                                      onTap: () {
                                        if (_bagCount >
                                            1) {
                                          setState(() {
                                            _bagCount--;
                                          });
                                        }
                                      },

                                      child:
                                          const Icon(
                                        Icons
                                            .remove_rounded,
                                        size: 18,
                                        color:
                                            textGrey,
                                      ),
                                    ),

                                    Text(
                                      '$_bagCount',

                                      style:
                                          const TextStyle(
                                        fontSize: 12,
                                        fontWeight:
                                            FontWeight.w700,
                                        color:
                                            textDark,
                                      ),
                                    ),

                                    InkWell(
                                      onTap: () {
                                        setState(() {
                                          _bagCount++;
                                        });
                                      },

                                      child:
                                          const Icon(
                                        Icons
                                            .add_rounded,
                                        size: 18,
                                        color:
                                            primaryGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 13,
                    ),

                    _fieldLabel(
                      languageService.isSinhala
                          ? 'අනුපාතය (LKR/kg)'
                          : 'Rate (LKR/kg)',
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    _readOnlyField(
                      widget.rate
                          .toStringAsFixed(2),
                    ),

                    const SizedBox(
                      height: 13,
                    ),

                    _fieldLabel(
                      languageService.isSinhala
                          ? 'බෑග් අඩු කිරීම'
                          : 'Bag Deduction',
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    _readOnlyField(
                      '${_bagDeduction.toStringAsFixed(1)} kg',
                      subtitle:
                          languageService.isSinhala
                              ? 'බෑගයකට 1 kg'
                              : '1 kg per bag',
                    ),

                    const SizedBox(
                      height: 13,
                    ),

                    _fieldLabel(
                      languageService.isSinhala
                          ? 'වෙනත් අඩු කිරීම (kg)'
                          : 'Other Deduction (kg)',
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    TextField(
                      controller:
                          _otherDeductionController,

                      keyboardType:
                          const TextInputType
                              .numberWithOptions(
                        decimal: true,
                      ),

                      onChanged: (_) {
                        setState(() {});
                      },

                      decoration:
                          _inputDecoration(
                        hint: '0.00',
                      ),
                    ),

                    const SizedBox(
                      height: 13,
                    ),

                    _fieldLabel(
                      languageService.isSinhala
                          ? 'ශුද්ධ බර'
                          : 'Net Weight',
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    _readOnlyField(
                      '${_netWeight.toStringAsFixed(2)} kg',
                      highlight: true,
                    ),

                    const SizedBox(
                      height: 13,
                    ),

                    _fieldLabel(
                      languageService.isSinhala
                          ? 'ඇස්තමේන්තුගත වටිනාකම (LKR)'
                          : 'Estimated Value (LKR)',
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    _readOnlyField(
                      _estimatedValue
                          .toStringAsFixed(2),
                      highlight: true,
                    ),

                    const SizedBox(
                      height: 13,
                    ),

                    _fieldLabel(
                      languageService.isSinhala
                          ? 'සටහන් (විකල්ප)'
                          : 'Remarks (Optional)',
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    TextField(
                      controller:
                          _remarksController,

                      minLines: 2,
                      maxLines: 4,

                      decoration:
                          _inputDecoration(
                        hint:
                            languageService.isSinhala
                                ? 'සටහන් ඇතුළත් කරන්න'
                                : 'Enter remarks',
                      ),
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    _buildPendingInfo(),

                    const SizedBox(
                      height: 16,
                    ),

                    Row(
                      children: [
                        Expanded(
                          child:
                              OutlinedButton(
                            onPressed:
                                _isSaving
                                    ? null
                                    : () {
                                        Navigator.pop(
                                          context,
                                        );
                                      },

                            style:
                                OutlinedButton
                                    .styleFrom(
                              foregroundColor:
                                  textDark,

                              side:
                                  const BorderSide(
                                color:
                                    borderColor,
                              ),

                              minimumSize:
                                  const Size
                                      .fromHeight(
                                47,
                              ),

                              shape:
                                  RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius
                                        .circular(
                                  9,
                                ),
                              ),
                            ),

                            child: Text(
                              languageService
                                      .isSinhala
                                  ? 'අවලංගු කරන්න'
                                  : 'Cancel',

                              style:
                                  const TextStyle(
                                fontSize: 11,
                                fontWeight:
                                    FontWeight.w700,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(
                          width: 10,
                        ),

                        Expanded(
                          flex: 2,

                          child:
                              ElevatedButton
                                  .icon(
                            onPressed:
                                _isSaving
                                    ? null
                                    : _saveChanges,

                            style:
                                ElevatedButton
                                    .styleFrom(
                              backgroundColor:
                                  primaryGreen,

                              foregroundColor:
                                  Colors.white,

                              elevation: 0,

                              minimumSize:
                                  const Size
                                      .fromHeight(
                                47,
                              ),

                              shape:
                                  RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius
                                        .circular(
                                  9,
                                ),
                              ),
                            ),

                            icon: _isSaving
                                ? const SizedBox(
                                    width: 15,
                                    height: 15,
                                    child:
                                        CircularProgressIndicator(
                                      strokeWidth:
                                          2,
                                      color:
                                          Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons
                                        .save_outlined,
                                    size: 16,
                                  ),

                            label: Text(
                              _isSaving
                                  ? (languageService
                                          .isSinhala
                                      ? 'සුරකිමින්...'
                                      : 'Saving...')
                                  : (languageService
                                          .isSinhala
                                      ? 'වෙනස්කම් සුරකින්න'
                                      : 'Save Changes'),

                              style:
                                  const TextStyle(
                                fontSize: 11,
                                fontWeight:
                                    FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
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

  // =========================================================
  // GREEN HEADER
  // =========================================================

  Widget _buildHeader() {
    return Container(
      height: 56,
      width: double.infinity,
      color: primaryGreen,

      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 56,

            child: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },

              padding:
                  EdgeInsets.zero,

              icon: const Icon(
                Icons
                    .arrow_back_ios_new_rounded,
                size: 17,
                color: Colors.white,
              ),
            ),
          ),

          Expanded(
            child: Text(
              languageService.isSinhala
                  ? 'එකතු කිරීම සංස්කරණය'
                  : 'Edit Collection',

              textAlign:
                  TextAlign.center,

              style:
                  const TextStyle(
                fontSize: 15,
                fontWeight:
                    FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),

          const SizedBox(
            width: 48,
            height: 56,
          ),
        ],
      ),
    );
  }

  // =========================================================
  // FARMER CARD
  // =========================================================

  Widget _buildFarmerCard() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.all(12),

      decoration:
          BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(10),
        border: Border.all(
          color: borderColor,
        ),
      ),

      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,

            decoration:
                const BoxDecoration(
              color: lightGreen,
              shape:
                  BoxShape.circle,
            ),

            child: const Icon(
              Icons.person_rounded,
              color: primaryGreen,
              size: 23,
            ),
          ),

          const SizedBox(
            width: 11,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  widget.farmerName,

                  style:
                      const TextStyle(
                    fontSize: 11.5,
                    fontWeight:
                        FontWeight.w700,
                    color: textDark,
                  ),
                ),

                const SizedBox(
                  height: 3,
                ),

                Text(
                  widget.farmerId,

                  style:
                      const TextStyle(
                    fontSize: 8.5,
                    color: textGrey,
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 7,
              vertical: 4,
            ),

            decoration:
                BoxDecoration(
              color:
                  const Color(0xffFFF4E5),
              borderRadius:
                  BorderRadius.circular(5),
            ),

            child: Text(
              languageService.isSinhala
                  ? 'අපේක්ෂිත'
                  : 'Pending',

              style:
                  const TextStyle(
                fontSize: 8,
                fontWeight:
                    FontWeight.w700,
                color:
                    Color(0xffD97706),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // PENDING INFORMATION
  // =========================================================

  Widget _buildPendingInfo() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.all(11),

      decoration:
          BoxDecoration(
        color:
            const Color(0xffFFF8E8),
        borderRadius:
            BorderRadius.circular(9),
        border: Border.all(
          color:
              const Color(0xffF4E2B8),
        ),
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 16,
            color:
                Color(0xffB7791F),
          ),

          const SizedBox(
            width: 8,
          ),

          Expanded(
            child: Text(
              languageService.isSinhala
                  ? 'මෙම එකතු කිරීම තවමත් සත්‍යාපනය සඳහා අපේක්ෂිතව පවතී. පරිපාලකයා විසින් එය සත්‍යාපනය කිරීමට පෙර වැරදි විස්තර නිවැරදි කළ හැකිය.'
                  : 'This collection is still pending verification. You can correct any incorrect details before it is verified by the administrator.',

              style:
                  const TextStyle(
                fontSize: 9,
                height: 1.4,
                color: textGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // FIELD LABEL
  // =========================================================

  Widget _fieldLabel(
    String label,
  ) {
    return Text(
      label,

      style:
          const TextStyle(
        fontSize: 9,
        fontWeight:
            FontWeight.w600,
        color:
            Color(0xff475467),
      ),
    );
  }

  // =========================================================
  // READ ONLY FIELD
  // =========================================================

  Widget _readOnlyField(
    String value, {
    String? subtitle,
    bool highlight = false,
  }) {
    return Container(
      width: double.infinity,

      constraints:
          const BoxConstraints(
        minHeight: 46,
      ),

      padding:
          const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 9,
      ),

      decoration:
          _fieldDecoration(),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        mainAxisAlignment:
            MainAxisAlignment.center,

        children: [
          Text(
            value,

            style: TextStyle(
              fontSize: 11,
              fontWeight:
                  FontWeight.w700,
              color: highlight
                  ? primaryGreen
                  : textDark,
            ),
          ),

          if (subtitle != null) ...[
            const SizedBox(
              height: 2,
            ),

            Text(
              subtitle,

              style:
                  const TextStyle(
                fontSize: 8,
                color: textGrey,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // =========================================================
  // INPUT DECORATION
  // =========================================================

  InputDecoration _inputDecoration({
    required String hint,
  }) {
    return InputDecoration(
      hintText: hint,

      hintStyle:
          const TextStyle(
        color:
            Color(0xff98A2B3),
        fontSize: 11,
      ),

      isDense: true,
      filled: true,
      fillColor:
          Colors.white,

      contentPadding:
          const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),

      border:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(
          10,
        ),
        borderSide:
            const BorderSide(
          color: borderColor,
        ),
      ),

      enabledBorder:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(
          10,
        ),
        borderSide:
            const BorderSide(
          color: borderColor,
        ),
      ),

      focusedBorder:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(
          10,
        ),
        borderSide:
            const BorderSide(
          color: primaryGreen,
          width: 1.2,
        ),
      ),
    );
  }

  // =========================================================
  // FIELD DECORATION
  // =========================================================

  BoxDecoration _fieldDecoration() {
    return BoxDecoration(
      color: Colors.white,

      borderRadius:
          BorderRadius.circular(
        10,
      ),

      border: Border.all(
        color: borderColor,
      ),
    );
  }
}
