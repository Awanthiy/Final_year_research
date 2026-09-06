import 'package:flutter/material.dart';

import '../../../core/services/farmer_service.dart';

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
        'Please enter the advance amount.',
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
        'Please enter a valid amount.',
      );
      return;
    }

    // --------------------------------------------------------
    // CHECK AVAILABLE EARNINGS
    // --------------------------------------------------------

    if (!_isLoadingEarnings &&
        _availableEarnings <= 0) {
      _showMessage(
        'You do not have any available earnings for this month.',
      );
      return;
    }

    // --------------------------------------------------------
    // AMOUNT CANNOT EXCEED CURRENT MONTH EARNINGS
    // --------------------------------------------------------

    if (!_isLoadingEarnings &&
        amount > _availableEarnings) {
      _showMessage(
        'Advance amount cannot exceed your current month earnings.',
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
              'Failed to submit advance request.',
        );
      }
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Something went wrong. Please try again.',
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

          title: const Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: primaryGreen,
                size: 25,
              ),

              SizedBox(width: 10),

              Text(
                'Request Submitted',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight:
                      FontWeight.w800,
                  color: textDark,
                ),
              ),
            ],
          ),

          content: const Text(
            'Your advance request has been submitted successfully.\n\n'
            'The admin will review your request before approval.',
            style: TextStyle(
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

              child: const Text(
                'Done',
                style: TextStyle(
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

        title: const Text(
          'Advance Request',
          style: TextStyle(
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
                'Available Earnings',
              ),

              const SizedBox(height: 8),

              _buildAvailableEarnings(),

              const SizedBox(height: 20),

              _buildSectionTitle(
                'Advance Amount',
              ),

              const SizedBox(height: 8),

              _buildAmountField(),

              const SizedBox(height: 18),

              _buildSectionTitle(
                'Reason',
              ),

              const SizedBox(height: 8),

              _buildReasonDropdown(),

              const SizedBox(height: 18),

              _buildSectionTitle(
                'Additional Note',
              ),

              const SizedBox(height: 8),

              _buildNoteField(),

              const SizedBox(height: 14),

              _buildApprovalNotice(),

              const SizedBox(height: 22),

              _buildSubmitButton(),

              const SizedBox(height: 10),

              const Center(
                child: Text(
                  'Your request will be reviewed before approval.',
                  style: TextStyle(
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

              const Expanded(
                child: Text(
                  'Need an Advance?',
                  style: TextStyle(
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

          const Text(
            'Request an advance from your available earnings when you need financial support.',
            style: TextStyle(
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

          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  'Current available balance',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight:
                        FontWeight.w600,
                    color:
                        Color(0xFF475467),
                  ),
                ),

                SizedBox(height: 3),

                Text(
                  'Based on your current month earnings',
                  style: TextStyle(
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
            'Enter amount',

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
                    Text(reason),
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
            'Add any additional information...',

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

          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  'Request approval',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight:
                        FontWeight.w800,
                    color:
                        Color(0xFF8A5A0A),
                  ),
                ),

                SizedBox(height: 3),

                Text(
                  'Advance requests are subject to approval. The requested amount may be reviewed based on your available earnings.',
                  style: TextStyle(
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
            : const Text(
                'Submit Advance Request',

                style: TextStyle(
                  fontSize: 12,
                  fontWeight:
                      FontWeight.w800,
                ),
              ),
      ),
    );
  }
}