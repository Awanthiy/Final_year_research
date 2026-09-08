import 'package:flutter/material.dart';

import '../../../core/services/farmer_service.dart';
import '../../../core/services/language_service.dart';

class AdvanceRequestScreen extends StatefulWidget {
  const AdvanceRequestScreen({super.key});

  @override
  State<AdvanceRequestScreen> createState() =>
      _AdvanceRequestScreenState();
}

class _AdvanceRequestScreenState
    extends State<AdvanceRequestScreen> {
  static const Color primaryGreen =
      Color(0xFF1E7A3F);

  static const Color darkGreen =
      Color(0xFF0C5E33);

  static const Color pageBg =
      Color(0xFFF7F9F7);

  static const Color textDark =
      Color(0xFF18211D);

  static const Color mutedText =
      Color(0xFF667085);

  static const Color borderColor =
      Color(0xFFE7ECE9);

  // ==========================================================
  // LANGUAGE
  // ==========================================================

  LanguageService get languageService =>
      LanguageService.instance;

  bool get isSinhala =>
      languageService.isSinhala;

  // ==========================================================
  // CONTROLLERS
  // ==========================================================

  final TextEditingController _amountController =
      TextEditingController();

  final TextEditingController _reasonController =
      TextEditingController();

  // ==========================================================
  // VARIABLES
  // ==========================================================

  String _selectedReason = 'Personal needs';

  bool _isSubmitting = false;

  bool _isLoadingEarnings = true;

  double _availableEarnings = 0.0;

  // ==========================================================
  // REASONS
  // ==========================================================

  final List<String> _reasons = [
    'Personal needs',
    'Medical expenses',
    'Education',
    'Family expenses',
    'Farm expenses',
    'Other',
  ];

  // ==========================================================
  // REASON TRANSLATION
  // ==========================================================

  String _getReasonLabel(String reason) {
    if (!isSinhala) {
      return reason;
    }

    switch (reason) {
      case 'Personal needs':
        return 'පෞද්ගලික අවශ්‍යතා';
      case 'Medical expenses':
        return 'වෛද්‍ය වියදම්';
      case 'Education':
        return 'අධ්‍යාපන කටයුතු';
      case 'Family expenses':
        return 'පවුලේ වියදම්';
      case 'Farm expenses':
        return 'ගොවිපළ වියදම්';
      case 'Other':
        return 'වෙනත්';
      default:
        return reason;
    }
  }

  // ==========================================================
  // INIT
  // ==========================================================

  @override
  void initState() {
    super.initState();

    _loadAvailableEarnings();
  }

  // ==========================================================
  // DISPOSE
  // ==========================================================

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();

    super.dispose();
  }

  // ==========================================================
  // LOAD CURRENT MONTH EARNINGS
  // ==========================================================

  Future<void> _loadAvailableEarnings() async {
    try {
      final result =
          await FarmerService.getHomeDashboard();

      if (!mounted) return;

      if (result['success'] == true) {
        final monthData = result['month'];

        double earnings = 0.0;

        if (monthData is Map) {
          final rawEarnings =
              monthData['earnings'];

          if (rawEarnings is num) {
            earnings =
                rawEarnings.toDouble();
          } else {
            earnings =
                double.tryParse(
                      rawEarnings
                              ?.toString() ??
                          '',
                    ) ??
                    0.0;
          }
        }

        setState(() {
          _availableEarnings = earnings;
          _isLoadingEarnings = false;
        });
      } else {
        setState(() {
          _availableEarnings = 0.0;
          _isLoadingEarnings = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _availableEarnings = 0.0;
        _isLoadingEarnings = false;
      });
    }
  }

  // ==========================================================
  // SUBMIT REQUEST
  // ==========================================================

  Future<void> _submitRequest() async {
    if (_isSubmitting) return;

    final amountText =
        _amountController.text.trim();

    // --------------------------------------------------------
    // AMOUNT EMPTY
    // --------------------------------------------------------

    if (amountText.isEmpty) {
      _showMessage(
        isSinhala
            ? 'කරුණාකර අත්තිකාරම් මුදල ඇතුළත් කරන්න.'
            : 'Please enter the advance amount.',
      );
      return;
    }

    // --------------------------------------------------------
    // PARSE AMOUNT
    // --------------------------------------------------------

    final amount =
        double.tryParse(amountText);

    if (amount == null || amount <= 0) {
      _showMessage(
        isSinhala
            ? 'කරුණාකර වලංගු මුදලක් ඇතුළත් කරන්න.'
            : 'Please enter a valid amount.',
      );
      return;
    }

    // --------------------------------------------------------
    // CHECK AVAILABLE EARNINGS
    // --------------------------------------------------------

    if (!_isLoadingEarnings &&
        _availableEarnings <= 0) {
      _showMessage(
        isSinhala
            ? 'මෙම මාසය සඳහා ඔබට ලබාගත හැකි ආදායමක් නොමැත.'
            : 'You do not have any available earnings for this month.',
      );
      return;
    }

    // --------------------------------------------------------
    // AMOUNT CANNOT EXCEED CURRENT MONTH EARNINGS
    // --------------------------------------------------------

    if (!_isLoadingEarnings &&
        amount > _availableEarnings) {
      _showMessage(
        isSinhala
            ? 'අත්තිකාරම් මුදල වත්මන් මාසයේ ආදායම ඉක්මවා යා නොහැක.'
            : 'Advance amount cannot exceed your current month earnings.',
      );
      return;
    }

    // --------------------------------------------------------
    // START SUBMITTING
    // --------------------------------------------------------

    setState(() {
      _isSubmitting = true;
    });

    try {
      final result =
          await FarmerService.createAdvanceRequest(
        amount: amount,
        reason: _selectedReason,
        note: _reasonController.text.trim(),
      );

      if (!mounted) return;

      // ------------------------------------------------------
      // SUCCESS
      // ------------------------------------------------------

      if (result['success'] == true) {
        await _showSuccessDialog();
      }

      // ------------------------------------------------------
      // ERROR
      // ------------------------------------------------------

      else {
        _showMessage(
          result['message']?.toString() ??
              (isSinhala
                  ? 'අත්තිකාරම් ඉල්ලීම ඉදිරිපත් කිරීමට නොහැකි විය.'
                  : 'Failed to submit advance request.'),
        );
      }
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        isSinhala
            ? 'යම් දෝෂයක් සිදුවී ඇත. කරුණාකර නැවත උත්සාහ කරන්න.'
            : 'Something went wrong. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  // ==========================================================
  // SUCCESS DIALOG
  // ==========================================================

  Future<void> _showSuccessDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(20),
          ),

          titlePadding:
              const EdgeInsets.fromLTRB(
            22,
            22,
            22,
            0,
          ),

          contentPadding:
              const EdgeInsets.fromLTRB(
            22,
            14,
            22,
            4,
          ),

          actionsPadding:
              const EdgeInsets.fromLTRB(
            12,
            4,
            12,
            12,
          ),

          title: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: primaryGreen,
                size: 25,
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  isSinhala
                      ? 'ඉල්ලීම සාර්ථකයි'
                      : 'Request Submitted',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight:
                        FontWeight.w800,
                    color: textDark,
                  ),
                ),
              ),
            ],
          ),

          content: Text(
            isSinhala
                ? 'ඔබගේ අත්තිකාරම් ඉල්ලීම සාර්ථකව ඉදිරිපත් කර ඇත.\n\n'
                  'අනුමත කිරීමට පෙර පරිපාලකවරයා විසින් ඔබගේ ඉල්ලීම පරීක්ෂා කරනු ඇත.'
                : 'Your advance request has been submitted successfully.\n\n'
                  'The admin will review your request before approval.',
            style: const TextStyle(
              fontSize: 12,
              height: 1.5,
              color: mutedText,
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                );

                if (mounted) {
                  Navigator.pop(context);
                }
              },

              child: Text(
                isSinhala
                    ? 'අවසන්'
                    : 'Done',
                style: const TextStyle(
                  color: primaryGreen,
                  fontSize: 12,
                  fontWeight:
                      FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ==========================================================
  // SHOW MESSAGE
  // ==========================================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .hideCurrentSnackBar();

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontSize: 11,
            fontWeight:
                FontWeight.w600,
          ),
        ),

        behavior:
            SnackBarBehavior.floating,

        margin:
            const EdgeInsets.all(14),

        shape:
            RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(12),
        ),
      ),
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final bool sinhala = isSinhala;

    return Scaffold(
      backgroundColor: pageBg,

      // ======================================================
      // APP BAR
      // ======================================================

      appBar: AppBar(
        backgroundColor: pageBg,
        elevation: 0,
        surfaceTintColor:
            Colors.transparent,

        leading: IconButton(
          onPressed: _isSubmitting
              ? null
              : () => Navigator.pop(
                    context,
                  ),

          splashRadius: 22,

          icon: const Icon(
            Icons
                .arrow_back_ios_new_rounded,
            size: 18,
            color: textDark,
          ),
        ),

        title: Text(
          sinhala
              ? 'අත්තිකාරම් ඉල්ලීම'
              : 'Advance Request',
          style: const TextStyle(
            fontSize: 18,
            fontWeight:
                FontWeight.w800,
            color: textDark,
          ),
        ),

        centerTitle: false,
      ),

      // ======================================================
      // BODY
      // ======================================================

      body: SafeArea(
        child: SingleChildScrollView(
          physics:
              const BouncingScrollPhysics(),

          padding:
              const EdgeInsets.fromLTRB(
            16,
            4,
            16,
            30,
          ),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              _buildIntroCard(),

              const SizedBox(height: 20),

              _buildSectionTitle(
                sinhala
                    ? 'ලබාගත හැකි ආදායම'
                    : 'Available Earnings',
              ),

              const SizedBox(height: 8),

              _buildAvailableEarnings(),

              const SizedBox(height: 20),

              _buildSectionTitle(
                sinhala
                    ? 'අත්තිකාරම් මුදල'
                    : 'Advance Amount',
              ),

              const SizedBox(height: 8),

              _buildAmountField(),

              const SizedBox(height: 18),

              _buildSectionTitle(
                sinhala
                    ? 'හේතුව'
                    : 'Reason',
              ),

              const SizedBox(height: 8),

              _buildReasonDropdown(),

              const SizedBox(height: 18),

              _buildSectionTitle(
                sinhala
                    ? 'අමතර සටහන'
                    : 'Additional Note',
              ),

              const SizedBox(height: 8),

              _buildNoteField(),

              const SizedBox(height: 14),

              _buildApprovalNotice(),

              const SizedBox(height: 22),

              _buildSubmitButton(),

              const SizedBox(height: 10),

              Center(
                child: Text(
                  sinhala
                      ? 'ඔබගේ ඉල්ලීම අනුමත කිරීමට පෙර පරීක්ෂා කරනු ඇත.'
                      : 'Your request will be reviewed before approval.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 8.5,
                    color:
                        Color(0xFF98A2B3),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // INTRO CARD
  // ==========================================================

  Widget _buildIntroCard() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: primaryGreen,

        borderRadius:
            BorderRadius.circular(18),

        boxShadow: [
          BoxShadow(
            color:
                primaryGreen
                    .withOpacity(0.16),

            blurRadius: 16,

            offset:
                const Offset(0, 7),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,

                decoration:
                    BoxDecoration(
                  color:
                      const Color(
                    0x24FFFFFF,
                  ),

                  borderRadius:
                      BorderRadius.circular(
                    13,
                  ),
                ),

                child: const Icon(
                  Icons
                      .account_balance_wallet_outlined,
                  color:
                      Colors.white,
                  size: 22,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  isSinhala
                      ? 'අත්තිකාරමක් අවශ්‍යද?'
                      : 'Need an Advance?',
                  style: const TextStyle(
                    color:
                        Colors.white,
                    fontSize: 16,
                    fontWeight:
                        FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          Container(
            height: 1,
            color:
                const Color(
              0x24FFFFFF,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            isSinhala
                ? 'මූල්‍ය සහාය අවශ්‍ය අවස්ථාවලදී ඔබට ලබාගත හැකි ආදායමෙන් අත්තිකාරමක් ඉල්ලා සිටින්න.'
                : 'Request an advance from your available earnings when you need financial support.',
            style: const TextStyle(
              color:
                  Color(0xE0FFFFFF),
              fontSize: 10.5,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // SECTION TITLE
  // ==========================================================

  Widget _buildSectionTitle(
    String title,
  ) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 11,
        fontWeight:
            FontWeight.w700,
        color: textDark,
      ),
    );
  }

  // ==========================================================
  // AVAILABLE EARNINGS
  // ==========================================================

  Widget _buildAvailableEarnings() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(14),

        border: Border.all(
          color: borderColor,
        ),

        boxShadow: [
          BoxShadow(
            color:
                Colors.black
                    .withOpacity(0.02),

            blurRadius: 8,

            offset:
                const Offset(0, 3),
          ),
        ],
      ),

      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,

            decoration:
                BoxDecoration(
              color:
                  const Color(
                0xFFEBF5EE,
              ),

              borderRadius:
                  BorderRadius.circular(
                11,
              ),
            ),

            child: const Icon(
              Icons.payments_outlined,
              color: primaryGreen,
              size: 21,
            ),
          ),

          const SizedBox(width: 11),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  isSinhala
                      ? 'දැනට ලබාගත හැකි ශේෂය'
                      : 'Current available balance',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight:
                        FontWeight.w600,
                    color:
                        Color(0xFF475467),
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  isSinhala
                      ? 'වත්මන් මාසයේ ආදායම මත පදනම් වේ'
                      : 'Based on your current month earnings',
                  style: const TextStyle(
                    fontSize: 8.5,
                    color:
                        Color(0xFF98A2B3),
                  ),
                ),
              ],
            ),
          ),

          // --------------------------------------------------
          // LOADING
          // --------------------------------------------------

          if (_isLoadingEarnings)
            const SizedBox(
              width: 18,
              height: 18,

              child:
                  CircularProgressIndicator(
                strokeWidth: 2,

                color:
                    primaryGreen,
              ),
            )

          // --------------------------------------------------
          // EARNINGS
          // --------------------------------------------------

          else
            Text(
              'LKR ${_availableEarnings.toStringAsFixed(2)}',

              style:
                  const TextStyle(
                fontSize: 13,
                fontWeight:
                    FontWeight.w800,
                color: darkGreen,
              ),
            ),
        ],
      ),
    );
  }

  // ==========================================================
  // AMOUNT FIELD
  // ==========================================================

  Widget _buildAmountField() {
    return TextField(
      controller:
          _amountController,

      enabled:
          !_isSubmitting,

      keyboardType:
          const TextInputType.numberWithOptions(
        decimal: true,
      ),

      decoration:
          InputDecoration(
        hintText:
            isSinhala
                ? 'මුදල ඇතුළත් කරන්න'
                : 'Enter amount',

        prefixText:
            'LKR  ',

        prefixStyle:
            const TextStyle(
          fontSize: 12,
          fontWeight:
              FontWeight.w800,
          color: darkGreen,
        ),

        hintStyle:
            const TextStyle(
          fontSize: 11,
          color:
              Color(0xFF98A2B3),
        ),

        filled: true,

        fillColor:
            Colors.white,

        contentPadding:
            const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),

        border:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
            13,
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
            13,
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
            13,
          ),

          borderSide:
              const BorderSide(
            color: primaryGreen,
            width: 1.3,
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // REASON DROPDOWN
  // ==========================================================

  Widget _buildReasonDropdown() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.symmetric(
        horizontal: 13,
      ),

      decoration:
          BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          13,
        ),

        border: Border.all(
          color: borderColor,
        ),
      ),

      child:
          DropdownButtonHideUnderline(
        child:
            DropdownButton<String>(
          value:
              _selectedReason,

          isExpanded: true,

          icon: const Icon(
            Icons
                .keyboard_arrow_down_rounded,
            color: mutedText,
            size: 21,
          ),

          dropdownColor:
              Colors.white,

          borderRadius:
              BorderRadius.circular(
            13,
          ),

          style:
              const TextStyle(
            fontSize: 11,
            color: textDark,
            fontWeight:
                FontWeight.w600,
          ),

          items:
              _reasons.map(
            (reason) {
              return DropdownMenuItem<
                  String>(
                value: reason,

                child:
                    Text(
                  _getReasonLabel(reason),
                ),
              );
            },
          ).toList(),

          onChanged:
              _isSubmitting
                  ? null
                  : (value) {
                      if (value ==
                          null) {
                        return;
                      }

                      setState(() {
                        _selectedReason =
                            value;
                      });
                    },
        ),
      ),
    );
  }

  // ==========================================================
  // NOTE FIELD
  // ==========================================================

  Widget _buildNoteField() {
    return TextField(
      controller:
          _reasonController,

      enabled:
          !_isSubmitting,

      maxLines: 4,

      textInputAction:
          TextInputAction.newline,

      decoration:
          InputDecoration(
        hintText:
            isSinhala
                ? 'අමතර තොරතුරු ඇතුළත් කරන්න...'
                : 'Add any additional information...',

        hintStyle:
            const TextStyle(
          fontSize: 11,
          color:
              Color(0xFF98A2B3),
        ),

        filled: true,

        fillColor:
            Colors.white,

        contentPadding:
            const EdgeInsets.all(14),

        border:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
            13,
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
            13,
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
            13,
          ),

          borderSide:
              const BorderSide(
            color: primaryGreen,
            width: 1.3,
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // APPROVAL NOTICE
  // ==========================================================

  Widget _buildApprovalNotice() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.all(12),

      decoration:
          BoxDecoration(
        color:
            const Color(
          0xFFFFF8EC,
        ),

        borderRadius:
            BorderRadius.circular(
          12,
        ),

        border: Border.all(
          color:
              const Color(
            0xFFF5E1B7,
          ),
        ),
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Container(
            width: 28,
            height: 28,

            decoration:
                BoxDecoration(
              color:
                  const Color(
                0xFFFFF0D5,
              ),

              borderRadius:
                  BorderRadius.circular(
                8,
              ),
            ),

            child: const Icon(
              Icons.info_outline_rounded,
              size: 16,
              color:
                  Color(0xFFB56A0A),
            ),
          ),

          const SizedBox(width: 9),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  isSinhala
                      ? 'ඉල්ලීම අනුමත කිරීම'
                      : 'Request approval',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight:
                        FontWeight.w800,
                    color:
                        Color(0xFF8A5A0A),
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  isSinhala
                      ? 'අත්තිකාරම් ඉල්ලීම් අනුමැතියට යටත් වේ. ඔබට ලබාගත හැකි ආදායම අනුව ඉල්ලූ මුදල පරීක්ෂා කළ හැක.'
                      : 'Advance requests are subject to approval. The requested amount may be reviewed based on your available earnings.',
                  style: const TextStyle(
                    fontSize: 9,
                    height: 1.4,
                    color:
                        Color(0xFF8A5A0A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // SUBMIT BUTTON
  // ==========================================================

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,

      height: 50,

      child: ElevatedButton(
        onPressed:
            _isSubmitting
                ? null
                : _submitRequest,

        style:
            ElevatedButton.styleFrom(
          backgroundColor:
              primaryGreen,

          disabledBackgroundColor:
              primaryGreen
                  .withOpacity(0.55),

          foregroundColor:
              Colors.white,

          elevation: 0,

          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
              13,
            ),
          ),
        ),

        child: _isSubmitting
            ? const SizedBox(
                width: 20,
                height: 20,

                child:
                    CircularProgressIndicator(
                  strokeWidth: 2.2,

                  valueColor:
                      AlwaysStoppedAnimation<
                          Color>(
                    Colors.white,
                  ),
                ),
              )
            : Text(
                isSinhala
                    ? 'අත්තිකාරම් ඉල්ලීම ඉදිරිපත් කරන්න'
                    : 'Submit Advance Request',

                textAlign: TextAlign.center,

                style: const TextStyle(
                  fontSize: 12,
                  fontWeight:
                      FontWeight.w800,
                ),
              ),
      ),
    );
  }
}