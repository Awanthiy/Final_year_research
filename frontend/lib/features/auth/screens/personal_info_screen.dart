import 'package:flutter/material.dart';
import '../../../core/services/farmer_service.dart';
import '../../../core/services/storage_service.dart';

class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  State<PersonalInfoScreen> createState() =>
      _PersonalInfoScreenState();
}

class _PersonalInfoScreenState
    extends State<PersonalInfoScreen> {
  static const Color primaryGreen =
      Color(0xff0B6B2D);

  static const Color darkGreen =
      Color(0xff084F23);

  static const Color textDark =
      Color(0xff1D2939);

  static const Color textGrey =
      Color(0xff667085);

  static const Color lightGreenBg =
      Color(0xffEEF8F1);

  static const Color pageBackground =
      Color(0xffF8FAF9);

  static const Color borderColor =
      Color(0xffE6EAE7);

  final _formKey = GlobalKey<FormState>();

  bool _isEditing = false;
  bool _isSaving = false;
  bool _isLoading = true;

  late final TextEditingController
      _fullNameController;

  late final TextEditingController
      _addressController;

  late final TextEditingController
      _phoneController;

  String _farmerId = '---';
  String _nicNumber = '---';

  Map<String, String> _savedValues = {};

  /* =========================================================
     INITIALIZE
  ========================================================= */

  @override
  void initState() {
    super.initState();

    _fullNameController =
        TextEditingController();

    _addressController =
        TextEditingController();

    _phoneController =
        TextEditingController();

    _loadProfile();
  }

  /* =========================================================
     LOAD PROFILE - UNCHANGED BACKEND
  ========================================================= */

  Future<void> _loadProfile() async {
    final result =
        await FarmerService.getProfile();

    if (!mounted) return;

    if (result['success'] == true) {
      final profile =
          result['profile']
              as Map<String, dynamic>;

      _fullNameController.text =
          profile['full_name'] ?? '';

      _phoneController.text =
          profile['phone_number'] ?? '';

      _addressController.text =
          profile['district'] ?? '';

      _farmerId =
          profile['farmer_id'] ?? '---';

      _nicNumber =
          profile['nic_number'] ?? '---';

      _saveCurrentValues();

      setState(() {
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ??
                'Failed to load profile',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();

    super.dispose();
  }

  /* =========================================================
     SAVED VALUES
  ========================================================= */

  void _saveCurrentValues() {
    _savedValues = {
      'fullName':
          _fullNameController.text,
      'phone':
          _phoneController.text,
      'address':
          _addressController.text,
    };
  }

  void _restoreSavedValues() {
    _fullNameController.text =
        _savedValues['fullName'] ?? '';

    _phoneController.text =
        _savedValues['phone'] ?? '';

    _addressController.text =
        _savedValues['address'] ?? '';
  }

  void _startEditing() {
    setState(() {
      _isEditing = true;
    });
  }

  void _cancelEditing() {
    _restoreSavedValues();

    setState(() {
      _isEditing = false;
    });
  }

  /* =========================================================
     SAVE CHANGES - UNCHANGED BACKEND
  ========================================================= */

  Future<void> _saveChanges() async {
    final isValid =
        _formKey.currentState
                ?.validate() ??
            false;

    if (!isValid) return;

    setState(() {
      _isSaving = true;
    });

    final result =
        await FarmerService.updateProfile(
      fullName:
          _fullNameController.text.trim(),
      phoneNumber:
          _phoneController.text.trim(),
      district:
          _addressController.text.trim(),
    );

    if (!mounted) return;

    if (result['success'] == true) {
      final currentFarmer =
          await StorageService.getFarmer() ??
              {};

      currentFarmer['full_name'] =
          _fullNameController.text.trim();

      currentFarmer['phone_number'] =
          _phoneController.text.trim();

      currentFarmer['district'] =
          _addressController.text.trim();

      currentFarmer['farmer_id'] =
          _farmerId;

      currentFarmer['nic_number'] =
          _nicNumber;

      await StorageService.updateFarmer(
        currentFarmer,
      );

      _saveCurrentValues();

      setState(() {
        _isSaving = false;
        _isEditing = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Personal information updated successfully.',
          ),
          backgroundColor: primaryGreen,
        ),
      );

      Navigator.pop(context, true);
    } else {
      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ??
                'Unable to save changes. Please try again.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /* =========================================================
     MAIN UI
  ========================================================= */

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isEditing,

      onPopInvokedWithResult:
          (didPop, _) {
        if (!didPop && _isEditing) {
          _showDiscardDialog();
        }
      },

      child: Scaffold(
        backgroundColor:
            pageBackground,

        body: SafeArea(
          child: _isLoading
              ? const Center(
                  child:
                      CircularProgressIndicator(
                    color: primaryGreen,
                  ),
                )
              : Column(
                  children: [
                    _buildHeader(),

                    Expanded(
                      child: Form(
                        key: _formKey,

                        child:
                            SingleChildScrollView(
                          physics:
                              const BouncingScrollPhysics(),

                          padding:
                              const EdgeInsets
                                  .fromLTRB(
                            14,
                            10,
                            14,
                            24,
                          ),

                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                            children: [
                              /* PROFILE */

                              _buildProfileSummary(),

                              const SizedBox(
                                height: 20,
                              ),

                              /* TITLE */

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment
                                        .spaceBetween,
                                children: [
                                  const Text(
                                    'Personal Details',
                                    style:
                                        TextStyle(
                                      fontSize:
                                          11,
                                      fontWeight:
                                          FontWeight
                                              .w700,
                                      color:
                                          textDark,
                                    ),
                                  ),

                                  if (_isEditing)
                                    Container(
                                      padding:
                                          const EdgeInsets
                                              .symmetric(
                                        horizontal:
                                            8,
                                        vertical:
                                            3,
                                      ),
                                      decoration:
                                          BoxDecoration(
                                        color:
                                            lightGreenBg,
                                        borderRadius:
                                            BorderRadius
                                                .circular(
                                          5,
                                        ),
                                      ),
                                      child:
                                          const Text(
                                        'Editing',
                                        style:
                                            TextStyle(
                                          fontSize:
                                              8,
                                          fontWeight:
                                              FontWeight
                                                  .w700,
                                          color:
                                              primaryGreen,
                                        ),
                                      ),
                                    ),
                                ],
                              ),

                              const SizedBox(
                                height: 8,
                              ),

                              /* DETAILS CARD */

                              _buildPersonalDetailsCard(),

                              if (_isEditing) ...[
                                const SizedBox(
                                  height: 16,
                                ),

                                _buildEditActions(),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  /* =========================================================
     HEADER
  ========================================================= */

  Widget _buildHeader() {
    return Container(
      height: 54,
      color: Colors.white,

      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: IconButton(
              onPressed: () {
                if (_isEditing) {
                  _showDiscardDialog();
                } else {
                  Navigator.pop(
                    context,
                  );
                }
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
              'Personal Information',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight:
                    FontWeight.w700,
                color: textDark,
              ),
            ),
          ),

          SizedBox(
            width: 58,

            child: !_isEditing
                ? TextButton(
                    onPressed:
                        _startEditing,

                    style:
                        TextButton.styleFrom(
                      foregroundColor:
                          primaryGreen,
                      padding:
                          EdgeInsets.zero,
                    ),

                    child: const Row(
                      mainAxisAlignment:
                          MainAxisAlignment
                              .center,
                      children: [
                        Icon(
                          Icons.edit_outlined,
                          size: 15,
                        ),

                        SizedBox(width: 3),

                        Text(
                          'Edit',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight:
                                FontWeight
                                    .w700,
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox(),
          ),
        ],
      ),
    );
  }

  /* =========================================================
     PROFILE SUMMARY
  ========================================================= */

  Widget _buildProfileSummary() {
    return Row(
      children: [
        /* AVATAR */

        Stack(
          clipBehavior: Clip.none,
          children: [
            const CircleAvatar(
              radius: 34,
              backgroundColor:
                  Color(0xffDDEFE2),

              child: Icon(
                Icons.person_rounded,
                size: 42,
                color: primaryGreen,
              ),
            ),

            if (_isEditing)
              Positioned(
                right: -2,
                bottom: -2,

                child: Container(
                  width: 26,
                  height: 26,

                  decoration:
                      BoxDecoration(
                    color: primaryGreen,
                    shape:
                        BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 2,
                    ),
                  ),

                  child: const Icon(
                    Icons
                        .camera_alt_rounded,
                    size: 13,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(width: 14),

        /* NAME */

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              ValueListenableBuilder<
                  TextEditingValue>(
                valueListenable:
                    _fullNameController,

                builder:
                    (_, value, __) {
                  return Text(
                    value.text,

                    style:
                        const TextStyle(
                      fontSize: 15,
                      fontWeight:
                          FontWeight.w700,
                      color: textDark,
                    ),
                  );
                },
              ),

              const SizedBox(height: 4),

              const Text(
                'Farmer',
                style: TextStyle(
                  fontSize: 10.5,
                  color: textGrey,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                'Farmer ID: $_farmerId',
                style: const TextStyle(
                  fontSize: 9,
                  color:
                      Color(0xff98A2B3),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /* =========================================================
     DETAILS CARD
  ========================================================= */

  Widget _buildPersonalDetailsCard() {
    return Container(
      width: double.infinity,

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(10),

        border: Border.all(
          color: borderColor,
        ),
      ),

      child: Column(
        children: [
          /* FULL NAME */

          _EditableProfileRow(
            label: 'Full Name',
            controller:
                _fullNameController,
            isEditing: _isEditing,

            validator: (value) {
              if (value == null ||
                  value.trim().isEmpty) {
                return 'Please enter the full name.';
              }

              return null;
            },
          ),

          /* FARMER ID */

          _ReadOnlyProfileRow(
            label: 'Farmer ID',
            value: _farmerId,
          ),

          /* NIC */

          _ReadOnlyProfileRow(
            label: 'NIC Number',
            value: _nicNumber,
          ),

          /* PHONE */

          _EditableProfileRow(
            label: 'Phone Number',

            controller:
                _phoneController,

            isEditing: _isEditing,

            keyboardType:
                TextInputType.phone,

            validator: (value) {
              if (value == null ||
                  value.trim().isEmpty) {
                return 'Please enter a phone number.';
              }

              if (value
                      .replaceAll(
                        RegExp(
                          r'[^0-9]',
                        ),
                        '',
                      )
                      .length <
                  9) {
                return 'Please enter a valid phone number.';
              }

              return null;
            },
          ),

          /* ADDRESS */

          _EditableProfileRow(
            label:
                'Address / District',

            controller:
                _addressController,

            isEditing:
                _isEditing,

            keyboardType:
                TextInputType
                    .streetAddress,

            maxLines: 3,

            showDivider: false,

            validator: (value) {
              if (value == null ||
                  value.trim().isEmpty) {
                return 'Please enter the address.';
              }

              return null;
            },
          ),
        ],
      ),
    );
  }

  /* =========================================================
     EDIT ACTIONS
  ========================================================= */

  Widget _buildEditActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed:
                _isSaving
                    ? null
                    : _cancelEditing,

            style:
                OutlinedButton.styleFrom(
              foregroundColor:
                  textDark,

              side: const BorderSide(
                color: borderColor,
              ),

              minimumSize:
                  const Size.fromHeight(
                48,
              ),

              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  9,
                ),
              ),
            ),

            child: const Text(
              'Cancel',

              style: TextStyle(
                fontSize: 11,
                fontWeight:
                    FontWeight.w700,
              ),
            ),
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          flex: 2,

          child:
              ElevatedButton.icon(
            onPressed:
                _isSaving
                    ? null
                    : _saveChanges,

            style:
                ElevatedButton.styleFrom(
              backgroundColor:
                  primaryGreen,

              foregroundColor:
                  Colors.white,

              disabledBackgroundColor:
                  primaryGreen
                      .withOpacity(0.55),

              minimumSize:
                  const Size.fromHeight(
                48,
              ),

              elevation: 0,

              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  9,
                ),
              ),
            ),

            icon: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,

                    child:
                        CircularProgressIndicator(
                      strokeWidth: 2,
                      color:
                          Colors.white,
                    ),
                  )
                : const Icon(
                    Icons.save_outlined,
                    size: 17,
                  ),

            label: Text(
              _isSaving
                  ? 'Saving...'
                  : 'Save Changes',

              style: const TextStyle(
                fontSize: 11,
                fontWeight:
                    FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /* =========================================================
     DISCARD DIALOG - SAME FUNCTION
  ========================================================= */

  Future<void>
      _showDiscardDialog() async {
    final shouldDiscard =
        await showDialog<bool>(
      context: context,

      builder:
          (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Discard changes?',
          ),

          content: const Text(
            'Your unsaved changes will be lost.',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },

              child:
                  const Text(
                'Keep Editing',
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },

              child: const Text(
                'Discard',
                style: TextStyle(
                  color:
                      Colors.red,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDiscard != true ||
        !mounted) {
      return;
    }

    _cancelEditing();

    Navigator.pop(context);
  }
}

/* =========================================================
   EDITABLE ROW
========================================================= */

class _EditableProfileRow
    extends StatelessWidget {
  final String label;

  final TextEditingController
      controller;

  final bool isEditing;

  final TextInputType?
      keyboardType;

  final String? Function(String?)?
      validator;

  final int maxLines;

  final bool showDivider;

  const _EditableProfileRow({
    required this.label,
    required this.controller,
    required this.isEditing,
    this.keyboardType,
    this.validator,
    this.maxLines = 1,
    this.showDivider = true,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 9,
      ),

      decoration: BoxDecoration(
        border: showDivider
            ? const Border(
                bottom:
                    BorderSide(
                  color:
                      _PersonalInfoScreenState
                          .borderColor,
                ),
              )
            : null,
      ),

      child: isEditing
          ? TextFormField(
              controller:
                  controller,

              keyboardType:
                  keyboardType,

              validator:
                  validator,

              maxLines:
                  maxLines,

              minLines:
                  maxLines > 1
                      ? 2
                      : 1,

              style:
                  const TextStyle(
                fontSize: 11,
                fontWeight:
                    FontWeight.w600,
                color:
                    _PersonalInfoScreenState
                        .textDark,
              ),

              decoration:
                  InputDecoration(
                labelText:
                    label,

                labelStyle:
                    const TextStyle(
                  fontSize: 10,
                  color:
                      _PersonalInfoScreenState
                          .textGrey,
                ),

                filled: true,

                fillColor:
                    _PersonalInfoScreenState
                        .lightGreenBg,

                contentPadding:
                    const EdgeInsets
                        .symmetric(
                  horizontal: 11,
                  vertical: 10,
                ),

                border:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius
                          .circular(8),

                  borderSide:
                      BorderSide.none,
                ),

                enabledBorder:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius
                          .circular(8),

                  borderSide:
                      BorderSide(
                    color:
                        _PersonalInfoScreenState
                            .primaryGreen
                            .withOpacity(
                              0.10,
                            ),
                  ),
                ),

                focusedBorder:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius
                          .circular(8),

                  borderSide:
                      const BorderSide(
                    color:
                        _PersonalInfoScreenState
                            .primaryGreen,
                    width: 1.2,
                  ),
                ),

                errorBorder:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius
                          .circular(8),

                  borderSide:
                      const BorderSide(
                    color:
                        Colors.red,
                  ),
                ),
              ),
            )
          : Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [
                Text(
                  label,

                  style:
                      const TextStyle(
                    fontSize: 8.5,
                    color:
                        _PersonalInfoScreenState
                            .textGrey,
                  ),
                ),

                const SizedBox(
                  height: 3,
                ),

                Text(
                  controller.text,

                  style:
                      const TextStyle(
                    fontSize: 10.5,
                    fontWeight:
                        FontWeight
                            .w700,
                    color:
                        _PersonalInfoScreenState
                            .textDark,
                    height: 1.35,
                  ),
                ),
              ],
            ),
    );
  }
}

/* =========================================================
   READ ONLY ROW
========================================================= */

class _ReadOnlyProfileRow
    extends StatelessWidget {
  final String label;
  final String value;

  const _ReadOnlyProfileRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 9,
      ),

      decoration:
          const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color:
                _PersonalInfoScreenState
                    .borderColor,
          ),
        ),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Text(
                label,

                style:
                    const TextStyle(
                  fontSize: 8.5,
                  color:
                      _PersonalInfoScreenState
                          .textGrey,
                ),
              ),

              const SizedBox(
                width: 4,
              ),

              const Icon(
                Icons
                    .lock_outline_rounded,
                size: 10,
                color:
                    _PersonalInfoScreenState
                        .textGrey,
              ),
            ],
          ),

          const SizedBox(height: 3),

          Text(
            value,

            style:
                const TextStyle(
              fontSize: 10.5,
              fontWeight:
                  FontWeight.w700,
              color:
                  _PersonalInfoScreenState
                      .textDark,
            ),
          ),
        ],
      ),
    );
  }
}