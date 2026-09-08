import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/services/collection_service.dart';
import '../../../core/services/language_service.dart';

class NewCollectionScreen extends StatefulWidget {
  final String? farmerId;
  final String? farmerName;
  final String? district;

  const NewCollectionScreen({
    super.key,
    this.farmerId,
    this.farmerName,
    this.district,
  });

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

  final LanguageService languageService =
      LanguageService.instance;

  late final TextEditingController _farmerIdController;
  late final TextEditingController _grossWeightController;
  late final TextEditingController _otherDeductionController;
  late final TextEditingController _remarksController;

  bool _farmerFound = false;
  bool _isSearchingFarmer = false;
  bool _isSavingCollection = false;

  int _bagCount = 1;

  final double _ratePerKg = 116.00;

  String _farmerName = '';
  String _district = '';

  DateTime _selectedDate = DateTime.now();

  bool get isSinhala => languageService.isSinhala;

  @override
  void initState() {
    super.initState();

    languageService.addListener(_onLanguageChanged);

    _farmerIdController = TextEditingController(
      text: widget.farmerId ?? 'FRM',
    );

    _grossWeightController = TextEditingController();

    _otherDeductionController = TextEditingController(
      text: '0.0',
    );

    _remarksController = TextEditingController();

    // =========================================================
    // QR SCAN DATA
    // If farmer information came from QR scanner,
    // automatically mark farmer as found.
    // =========================================================

    if (widget.farmerId != null &&
        widget.farmerId!.trim().isNotEmpty) {
      _farmerFound = true;
    }

    if (widget.farmerName != null &&
        widget.farmerName!.trim().isNotEmpty) {
      _farmerName = widget.farmerName!.trim();
    }

    if (widget.district != null) {
      _district = widget.district!.trim();
    }
  }

  @override
  void dispose() {
    languageService.removeListener(_onLanguageChanged);

    _farmerIdController.dispose();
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

  double get _grossWeight {
    return double.tryParse(
          _grossWeightController.text.trim(),
        ) ??
        0;
  }

  double get _bagDeduction {
    return _bagCount * 1.0;
  }

  double get _otherDeduction {
    return double.tryParse(
          _otherDeductionController.text.trim(),
        ) ??
        0;
  }

  double get _netWeight {
    final value =
        _grossWeight -
        _bagDeduction -
        _otherDeduction;

    return value < 0 ? 0 : value;
  }

  double get _estimatedValue {
    return _netWeight * _ratePerKg;
  }

  // =========================================================
  // FIND FARMER
  // =========================================================

  Future<void> _findFarmer() async {
    final farmerId =
        _farmerIdController.text.trim().toUpperCase();

    if (farmerId == 'FRM' ||
        farmerId.length <= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSinhala
                ? 'කරුණාකර ගොවි හැඳුනුම් අංකයක් ඇතුළත් කරන්න.'
                : 'Please enter a Farmer ID.',
          ),
        ),
      );

      return;
    }

    setState(() {
      _isSearchingFarmer = true;
      _farmerFound = false;
      _farmerName = '';
      _district = '';
    });

    try {
      final result =
          await CollectionService.findFarmer(
        farmerId: farmerId,
      );

      if (!mounted) return;

      if (result['success'] == true &&
          result['farmer'] != null) {
        final farmer =
            Map<String, dynamic>.from(
          result['farmer'],
        );

        final foundFarmerId =
            farmer['farmer_id']
                    ?.toString() ??
                farmerId;

        final foundFarmerName =
            farmer['full_name']
                    ?.toString() ??
                'Farmer';

        final foundDistrict =
            farmer['district']
                    ?.toString() ??
                '';

        setState(() {
          _farmerFound = true;

          _farmerName =
              foundFarmerName;

          _district =
              foundDistrict;

          _farmerIdController.text =
              foundFarmerId;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isSinhala
                  ? 'ගොවියා සොයාගන්නා ලදී: $foundFarmerName'
                  : 'Farmer found: $foundFarmerName',
            ),
            backgroundColor: primaryGreen,
          ),
        );
      } else {
        setState(() {
          _farmerFound = false;
          _farmerName = '';
          _district = '';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message']?.toString() ??
                  (isSinhala
                      ? 'ගොවියා සොයාගත නොහැක.'
                      : 'Farmer not found.'),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _farmerFound = false;
        _farmerName = '';
        _district = '';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSinhala
                ? 'ගොවියා සෙවිය නොහැක. නැවත උත්සාහ කරන්න.'
                : 'Unable to search farmer. Please try again.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSearchingFarmer = false;
        });
      }
    }
  }

  // =========================================================
  // SELECT DATE
  // =========================================================

  Future<void> _selectDate() async {
    final DateTime? picked =
        await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryGreen,
              onPrimary: Colors.white,
              onSurface: textDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // =========================================================
  // CONFIRM COLLECTION
  // =========================================================

  void _confirmCollection() {
    if (!_farmerFound) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSinhala
                ? 'කරුණාකර පළමුව ගොවියෙකු සොයන්න.'
                : 'Please find a farmer first.',
          ),
        ),
      );

      return;
    }

    if (_grossWeight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSinhala
                ? 'ශුද්ධ බර 0 kg ට වඩා වැඩි විය යුතුය.'
                : 'Net weight must be greater than 0 kg.',
          ),
        ),
      );

      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _buildConfirmationSheet(),
    );
  }

  // =========================================================
  // SAVE COLLECTION
  // =========================================================

  Future<void> _saveCollection() async {
    if (_isSavingCollection) return;

    setState(() {
      _isSavingCollection = true;
    });

    try {
      final result =
          await CollectionService.createCollection(
        farmerId:
            _farmerIdController.text.trim(),
        collectionDate:
            _formatApiDate(_selectedDate),
        grossWeight:
            _grossWeight,
        bagCount:
            _bagCount,
        otherDeduction:
            _otherDeduction,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        Navigator.pop(context);

        final collection =
            result['collection'];

        final collectionId =
            collection is Map
                ? collection[
                        'collection_id']
                    ?.toString()
                : null;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              collectionId == null
                  ? (isSinhala
                      ? 'එකතු කිරීම සාර්ථකව සුරකින ලදී.'
                      : 'Collection saved successfully.')
                  : (isSinhala
                      ? 'එකතු කිරීම $collectionId සාර්ථකව සුරකින ලදී.'
                      : 'Collection $collectionId saved successfully.'),
            ),
            backgroundColor: primaryGreen,
          ),
        );

        await Future.delayed(
          const Duration(
            milliseconds: 300,
          ),
        );

        if (!mounted) return;

        Navigator.pop(
          context,
          true,
        );
      } else {
        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message']?.toString() ??
                  (isSinhala
                      ? 'එකතු කිරීම සුරැකිය නොහැක.'
                      : 'Unable to save collection.'),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSinhala
                ? 'එකතු කිරීම සුරැකිය නොහැක. නැවත උත්සාහ කරන්න.'
                : 'Unable to save collection. Please try again.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSavingCollection = false;
        });
      }
    }
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: SingleChildScrollView(
                physics:
                    const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.fromLTRB(
                  18,
                  14,
                  18,
                  28,
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    _fieldLabel(
                      isSinhala
                          ? 'ගොවි හැඳුනුම් අංකය'
                          : 'Farmer ID',
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    TextField(
                      controller:
                          _farmerIdController,

                      keyboardType:
                          TextInputType.number,

                      inputFormatters: [
                        const _FarmerIdFormatter(),
                      ],

                      onTap: () {
                        _farmerIdController.selection =
                            TextSelection.collapsed(
                          offset:
                              _farmerIdController
                                  .text
                                  .length,
                        );
                      },

                      onChanged: (_) {
                        if (_farmerFound) {
                          setState(() {
                            _farmerFound = false;
                            _farmerName = '';
                            _district = '';
                          });
                        }
                      },

                      onSubmitted: (_) {
                        _findFarmer();
                      },

                      decoration:
                          _inputDecoration(
                        hint:
                            isSinhala
                                ? 'ගොවි හැඳුනුම් අංකය ඇතුළත් කරන්න'
                                : 'Enter Farmer ID',
                        suffixWidget:
                            _isSearchingFarmer
                                ? const Padding(
                                    padding:
                                        EdgeInsets.all(
                                      13,
                                    ),
                                    child:
                                        SizedBox(
                                      width: 17,
                                      height: 17,
                                      child:
                                          CircularProgressIndicator(
                                        strokeWidth:
                                            2,
                                        color:
                                            primaryGreen,
                                      ),
                                    ),
                                  )
                                : IconButton(
                                    onPressed:
                                        _findFarmer,
                                    icon: Icon(
                                      _farmerFound
                                          ? Icons
                                              .check_rounded
                                          : Icons
                                              .search_rounded,
                                      color:
                                          primaryGreen,
                                      size: 19,
                                    ),
                                  ),
                      ),
                    ),

                    const SizedBox(
                      height: 13,
                    ),

                    _fieldLabel(
                      isSinhala
                          ? 'ගොවියාගේ නම'
                          : 'Farmer Name',
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    Container(
                      width:
                          double.infinity,
                      height: 46,
                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 12,
                      ),
                      alignment:
                          Alignment.centerLeft,
                      decoration:
                          BoxDecoration(
                        color: _farmerFound
                            ? Colors.white
                            : const Color(
                                0xffF2F4F3,
                              ),
                        borderRadius:
                            BorderRadius
                                .circular(
                          10,
                        ),
                        border:
                            Border.all(
                          color:
                              borderColor,
                        ),
                      ),
                      child: Text(
                        _farmerFound
                            ? _farmerName
                            : (isSinhala
                                ? 'ගොවියාගේ නම මෙහි දිස්වනු ඇත'
                                : 'Farmer name will appear here'),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              _farmerFound
                                  ? FontWeight
                                      .w600
                                  : FontWeight
                                      .w400,
                          color:
                              _farmerFound
                                  ? textDark
                                  : const Color(
                                      0xff98A2B3,
                                    ),
                        ),
                      ),
                    ),

                    // =================================================
                    // DISTRICT
                    // =================================================

                    if (_district.isNotEmpty) ...[
                      const SizedBox(
                        height: 13,
                      ),

                      _fieldLabel(
                        isSinhala
                            ? 'දිස්ත්‍රික්කය'
                            : 'District',
                      ),

                      const SizedBox(
                        height: 6,
                      ),

                      _readOnlyField(
                        _district,
                      ),
                    ],

                    const SizedBox(
                      height: 13,
                    ),

                    _fieldLabel(
                      isSinhala
                          ? 'දිනය'
                          : 'Date',
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    InkWell(
                      onTap:
                          _selectDate,
                      borderRadius:
                          BorderRadius
                              .circular(
                        10,
                      ),
                      child:
                          Container(
                        height: 46,
                        padding:
                            const EdgeInsets
                                .symmetric(
                          horizontal: 12,
                        ),
                        decoration:
                            _fieldDecoration(),
                        child: Row(
                          children: [
                            const Icon(
                              Icons
                                  .calendar_month_outlined,
                              size: 17,
                              color:
                                  primaryGreen,
                            ),
                            const SizedBox(
                              width: 9,
                            ),
                            Expanded(
                              child:
                                  Text(
                                _formatDate(
                                  _selectedDate,
                                ),
                                style:
                                    const TextStyle(
                                  fontSize:
                                      11,
                                  fontWeight:
                                      FontWeight
                                          .w600,
                                  color:
                                      textDark,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons
                                  .keyboard_arrow_down_rounded,
                              size: 18,
                              color:
                                  textGrey,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 13,
                    ),

                    Row(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                            children: [
                              _fieldLabel(
                                isSinhala
                                    ? 'බර (kg)'
                                    : 'Weight (kg)',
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
                                  decimal:
                                      true,
                                ),
                                onChanged:
                                    (_) {
                                  setState(
                                    () {},
                                  );
                                },
                                decoration:
                                    _inputDecoration(
                                  hint:
                                      '58.50',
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
                                CrossAxisAlignment
                                    .start,
                            children: [
                              _fieldLabel(
                                isSinhala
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
                                child:
                                    Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment
                                          .spaceAround,
                                  children: [
                                    InkWell(
                                      onTap:
                                          () {
                                        if (_bagCount >
                                            1) {
                                          setState(
                                            () {
                                              _bagCount--;
                                            },
                                          );
                                        }
                                      },
                                      child:
                                          const Icon(
                                        Icons
                                            .remove_rounded,
                                        size:
                                            18,
                                        color:
                                            textGrey,
                                      ),
                                    ),
                                    Text(
                                      '$_bagCount',
                                      style:
                                          const TextStyle(
                                        fontSize:
                                            12,
                                        fontWeight:
                                            FontWeight
                                                .w700,
                                        color:
                                            textDark,
                                      ),
                                    ),
                                    InkWell(
                                      onTap:
                                          () {
                                        setState(
                                          () {
                                            _bagCount++;
                                          },
                                        );
                                      },
                                      child:
                                          const Icon(
                                        Icons
                                            .add_rounded,
                                        size:
                                            18,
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
                      isSinhala
                          ? 'අනුපාතය (LKR/kg)'
                          : 'Rate (LKR/kg)',
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    _readOnlyField(
                      _ratePerKg
                          .toStringAsFixed(
                        2,
                      ),
                    ),

                    const SizedBox(
                      height: 13,
                    ),

                    _fieldLabel(
                      isSinhala
                          ? 'බෑග් අඩු කිරීම'
                          : 'Bag Deduction',
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    _readOnlyField(
                      '${_bagDeduction.toStringAsFixed(1)} kg',
                      subtitle:
                          isSinhala
                              ? 'බෑගයකට 1 kg'
                              : '1 kg per bag',
                    ),

                    const SizedBox(
                      height: 13,
                    ),

                    _fieldLabel(
                      isSinhala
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
                      onChanged:
                          (_) {
                        setState(
                          () {},
                        );
                      },
                      decoration:
                          _inputDecoration(
                        hint: '0.0',
                      ),
                    ),

                    const SizedBox(
                      height: 13,
                    ),

                    _fieldLabel(
                      isSinhala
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
                      isSinhala
                          ? 'ඇස්තමේන්තුගත වටිනාකම (LKR)'
                          : 'Estimated Value (LKR)',
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    _readOnlyField(
                      _estimatedValue
                          .toStringAsFixed(
                        2,
                      ),
                      highlight: true,
                    ),

                    const SizedBox(
                      height: 13,
                    ),

                    _fieldLabel(
                      isSinhala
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
                            isSinhala
                                ? 'ඕනෑම සටහනක් ඇතුළත් කරන්න'
                                : 'Enter any remarks',
                      ),
                    ),

                    const SizedBox(
                      height: 20,
                    ),

                    SizedBox(
                      width:
                          double.infinity,
                      height: 47,
                      child:
                          ElevatedButton(
                        onPressed:
                            _confirmCollection,
                        style:
                            ElevatedButton
                                .styleFrom(
                          backgroundColor:
                              primaryGreen,
                          foregroundColor:
                              Colors.white,
                          elevation: 0,
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                              9,
                            ),
                          ),
                        ),
                        child:
                            Text(
                          isSinhala
                              ? 'එකතු කිරීම සුරකින්න'
                              : 'Save Collection',
                          style:
                              const TextStyle(
                            fontSize: 11,
                            fontWeight:
                                FontWeight
                                    .w700,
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

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader() {
    return Container(
      height: 56,
      width: double.infinity,
      color: primaryGreen,
      child: Row(
        children: [
          SizedBox(
            width: 50,
            height: 56,
            child: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              padding: EdgeInsets.zero,
              splashRadius: 20,
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
          ),

          Expanded(
            child: Text(
              isSinhala
                  ? 'ගොවියා සොයන්න'
                  : 'Search Farmer',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight:
                    FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),

          const SizedBox(
            width: 50,
            height: 56,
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
      style: const TextStyle(
        fontSize: 9,
        fontWeight:
            FontWeight.w600,
        color: Color(0xff475467),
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
              fontSize: 11.5,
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
    Widget? suffixWidget,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle:
          const TextStyle(
        color: Color(0xff98A2B3),
        fontSize: 11,
      ),
      suffixIcon:
          suffixWidget,
      filled: true,
      fillColor: Colors.white,
      isDense: true,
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

  // =========================================================
  // DATE FORMAT
  // =========================================================

  String _formatDate(
    DateTime date,
  ) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // =========================================================
  // API DATE FORMAT
  // =========================================================

  String _formatApiDate(
    DateTime date,
  ) {
    final year =
        date.year.toString().padLeft(
              4,
              '0',
            );

    final month =
        date.month.toString().padLeft(
              2,
              '0',
            );

    final day =
        date.day.toString().padLeft(
              2,
              '0',
            );

    return '$year-$month-$day';
  }

  // =========================================================
  // CONFIRMATION SHEET
  // =========================================================

  Widget _buildConfirmationSheet() {
    return Container(
      padding:
          const EdgeInsets.fromLTRB(
        20,
        18,
        20,
        28,
      ),
      decoration:
          const BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.vertical(
          top: Radius.circular(
            22,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration:
                  BoxDecoration(
                color:
                    const Color(
                  0xffD0D5DD,
                ),
                borderRadius:
                    BorderRadius
                        .circular(
                  20,
                ),
              ),
            ),

            const SizedBox(
              height: 16,
            ),

            Text(
              isSinhala
                  ? 'එකතු කිරීම තහවුරු කරන්න'
                  : 'Confirm Collection',
              style: const TextStyle(
                fontSize: 16,
                fontWeight:
                    FontWeight.w800,
                color: textDark,
              ),
            ),

            const SizedBox(
              height: 18,
            ),

            _summaryRow(
              isSinhala
                  ? 'ගොවියා'
                  : 'Farmer',
              _farmerName,
            ),

            const SizedBox(
              height: 10,
            ),

            _summaryRow(
              isSinhala
                  ? 'ගොවි හැඳුනුම් අංකය'
                  : 'Farmer ID',
              _farmerIdController
                  .text,
            ),

            const SizedBox(
              height: 10,
            ),

            if (_district.isNotEmpty) ...[
              _summaryRow(
                isSinhala
                    ? 'දිස්ත්‍රික්කය'
                    : 'District',
                _district,
              ),
              const SizedBox(
                height: 10,
              ),
            ],

            _summaryRow(
              isSinhala
                  ? 'දිනය'
                  : 'Date',
              _formatDate(
                _selectedDate,
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            _summaryRow(
              isSinhala
                  ? 'දළ බර'
                  : 'Gross Weight',
              '${_grossWeight.toStringAsFixed(2)} kg',
            ),

            const SizedBox(
              height: 10,
            ),

            _summaryRow(
              isSinhala
                  ? 'බෑග් ගණන'
                  : 'Bag Count',
              '$_bagCount',
            ),

            const SizedBox(
              height: 10,
            ),

            _summaryRow(
              isSinhala
                  ? 'බෑග් අඩු කිරීම'
                  : 'Bag Deduction',
              '${_bagDeduction.toStringAsFixed(1)} kg',
            ),

            const SizedBox(
              height: 10,
            ),

            _summaryRow(
              isSinhala
                  ? 'වෙනත් අඩු කිරීම'
                  : 'Other Deduction',
              '${_otherDeduction.toStringAsFixed(1)} kg',
            ),

            const Divider(
              height: 24,
            ),

            _summaryRow(
              isSinhala
                  ? 'ශුද්ධ බර'
                  : 'Net Weight',
              '${_netWeight.toStringAsFixed(2)} kg',
              highlight: true,
            ),

            const SizedBox(
              height: 10,
            ),

            _summaryRow(
              isSinhala
                  ? 'අනුපාතය'
                  : 'Rate',
              'LKR ${_ratePerKg.toStringAsFixed(2)}',
            ),

            const SizedBox(
              height: 10,
            ),

            _summaryRow(
              isSinhala
                  ? 'ඇස්තමේන්තුගත වටිනාකම'
                  : 'Estimated Value',
              'LKR ${_estimatedValue.toStringAsFixed(2)}',
              highlight: true,
            ),

            const SizedBox(
              height: 20,
            ),

            Row(
              children: [
                Expanded(
                  child:
                      OutlinedButton(
                    onPressed: () {
                      Navigator.pop(
                        context,
                      );
                    },
                    style:
                        OutlinedButton
                            .styleFrom(
                      foregroundColor:
                          primaryGreen,
                      side:
                          const BorderSide(
                        color:
                            primaryGreen,
                      ),
                      minimumSize:
                          const Size
                              .fromHeight(
                        46,
                      ),
                    ),
                    child:
                        Text(
                      isSinhala
                          ? 'අවලංගු කරන්න'
                          : 'Cancel',
                    ),
                  ),
                ),

                const SizedBox(
                  width: 10,
                ),

                Expanded(
                  flex: 2,
                  child:
                      ElevatedButton(
                    onPressed:
                        _isSavingCollection
                            ? null
                            : _saveCollection,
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
                        46,
                      ),
                    ),
                    child:
                        _isSavingCollection
                            ? const SizedBox(
                                width: 17,
                                height: 17,
                                child:
                                    CircularProgressIndicator(
                                  strokeWidth:
                                      2,
                                  color:
                                      Colors.white,
                                ),
                              )
                            : Text(
                                isSinhala
                                    ? 'තහවුරු කර සුරකින්න'
                                    : 'Confirm & Save',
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

  // =========================================================
  // SUMMARY ROW
  // =========================================================

  Widget _summaryRow(
    String label,
    String value, {
    bool highlight = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style:
                const TextStyle(
              fontSize: 10,
              color: textGrey,
            ),
          ),
        ),

        Text(
          value,
          textAlign:
              TextAlign.right,
          style: TextStyle(
            fontSize: 11,
            fontWeight:
                FontWeight.w700,
            color: highlight
                ? primaryGreen
                : textDark,
          ),
        ),
      ],
    );
  }
}

// ===========================================================
// FARMER ID INPUT FORMATTER
//
// FRM remains inside the same TextField.
// Collector can type only numbers after FRM.
// ===========================================================

class _FarmerIdFormatter
    extends TextInputFormatter {
  const _FarmerIdFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    const prefix = 'FRM';

    String digits =
        newValue.text;

    if (digits
        .toUpperCase()
        .startsWith(prefix)) {
      digits =
          digits.substring(
        prefix.length,
      );
    }

    digits =
        digits.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    final updatedText =
        '$prefix$digits';

    return TextEditingValue(
      text: updatedText,
      selection:
          TextSelection.collapsed(
        offset:
            updatedText.length,
      ),
    );
  }
}