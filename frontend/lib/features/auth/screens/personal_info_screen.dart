import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/services/farmer_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/farmer_notifier.dart';
import '../../../core/services/profile_image_notifier.dart';

class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  State<PersonalInfoScreen> createState() =>
      _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  static const Color primaryGreen = Color(0xff0B6B2D);
  static const Color darkGreen = Color(0xff084F23);
  static const Color textDark = Color(0xff1D2939);
  static const Color textGrey = Color(0xff667085);
  static const Color lightGreenBg = Color(0xffEEF8F1);
  static const Color pageBackground = Color(0xffF8FAF9);
  static const Color borderColor = Color(0xffE6EAE7);

  final _formKey = GlobalKey<FormState>();

  bool _isEditing = false;
  bool _isSaving = false;
  bool _isLoading = true;

  late final TextEditingController _fullNameController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;

  String _farmerId = '---';
  String _nicNumber = '---';

  String? _profileImagePath;
  final ImagePicker _imagePicker = ImagePicker();

  Map<String, String> _savedValues = {};

  // =========================================================
  // INITIALIZE
  // =========================================================

  @override
  void initState() {
    super.initState();

    _fullNameController = TextEditingController();
    _addressController = TextEditingController();
    _phoneController = TextEditingController();

    _loadProfile();
    _loadProfileImage();
  }

  // =========================================================
  // LOAD PROFILE
  // =========================================================

  Future<void> _loadProfile() async {
    final result = await FarmerService.getProfile();

    if (!mounted) return;

    if (result['success'] == true) {
      final profile =
          result['profile'] as Map<String, dynamic>;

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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ??
                'පැතිකඩ පූරණය කිරීමට නොහැකි විය',
          ),
        ),
      );
    }
  }

  // =========================================================
  // PROFILE IMAGE - LOCAL ONLY
  // =========================================================

  Future<void> _loadProfileImage() async {
    if (!ProfileImageNotifier.instance.hasLoaded) {
      await ProfileImageNotifier.instance.load();
    }

    if (!mounted) return;

    setState(() {
      _profileImagePath =
          ProfileImageNotifier.instance.value;
    });
  }

  Future<void> _showImageSourceSheet() async {
    if (!_isEditing) return;

    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(
              top: 8,
              bottom: 12,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xffD0D5DD),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'පැතිකඩ ඡායාරූපය යාවත්කාලීන කරන්න',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: textDark,
                  ),
                ),

                const SizedBox(height: 8),

                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_outlined,
                    color: primaryGreen,
                  ),
                  title: const Text(
                    'ඡායාරූපයක් ගන්න',
                    style: TextStyle(
                      color: textDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(
                      sheetContext,
                      'camera',
                    );
                  },
                ),

                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: primaryGreen,
                  ),
                  title: const Text(
                    'ගැලරියෙන් තෝරන්න',
                    style: TextStyle(
                      color: textDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(
                      sheetContext,
                      'gallery',
                    );
                  },
                ),

                if (_profileImagePath != null)
                  ListTile(
                    leading: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.red,
                    ),
                    title: const Text(
                      'ඡායාරූපය ඉවත් කරන්න',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(
                        sheetContext,
                        'remove',
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) return;

    if (action == 'camera') {
      await _pickImage(ImageSource.camera);
    } else if (action == 'gallery') {
      await _pickImage(ImageSource.gallery);
    } else if (action == 'remove') {
      await _removeProfileImage();
    }
  }

  Future<void> _pickImage(
    ImageSource source,
  ) async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1000,
        imageQuality: 85,
      );

      if (pickedFile == null || !mounted) return;

      await ProfileImageNotifier.instance.updateImage(
        pickedFile.path,
      );

      if (!mounted) return;

      setState(() {
        _profileImagePath =
            ProfileImageNotifier.instance.value;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'පැතිකඩ ඡායාරූපය යාවත්කාලීන කරන ලදී.',
          ),
          backgroundColor: primaryGreen,
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'කැමරාව හෝ ගැලරිය විවෘත කිරීමට නොහැකි විය.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _removeProfileImage() async {
    final shouldRemove =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: const Text(
            'ඡායාරූපය ඉවත් කරන්නද?',
            style: TextStyle(
              color: textDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Text(
            'ඔබ තෝරාගත් පැතිකඩ ඡායාරූපය මෙම උපාංගයෙන් ඉවත් කරනු ලැබේ.',
            style: TextStyle(
              color: textGrey,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text(
                'අවලංගු කරන්න',
                style: TextStyle(
                  color: primaryGreen,
                  fontWeight: FontWeight.w700,
                ),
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
                'ඉවත් කරන්න',
                style: TextStyle(
                  color: primaryGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldRemove != true || !mounted) return;

    await ProfileImageNotifier.instance.clearImage();

    if (!mounted) return;

    setState(() {
      _profileImagePath = null;
    });
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();

    super.dispose();
  }

  // =========================================================
  // SAVED VALUES
  // =========================================================

  void _saveCurrentValues() {
    _savedValues = {
      'fullName': _fullNameController.text,
      'phone': _phoneController.text,
      'address': _addressController.text,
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

  // =========================================================
  // EDIT MODE
  // =========================================================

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

  // =========================================================
  // SAVE CHANGES
  // =========================================================

  Future<void> _saveChanges() async {
    final isValid =
        _formKey.currentState?.validate() ?? false;

    if (!isValid) return;

    setState(() {
      _isSaving = true;
    });

    final result =
        await FarmerService.updateProfile(
      fullName: _fullNameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      district: _addressController.text.trim(),
    );

    if (!mounted) return;

    if (result['success'] == true) {
      final currentFarmer =
          await StorageService.getFarmer() ?? {};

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

      // Keep Home/Profile and other farmer screens in sync immediately.
      // FarmerNotifier also persists the updated farmer data.
      await FarmerNotifier.instance.updateFarmer(
        currentFarmer,
      );

      _saveCurrentValues();

      setState(() {
        _isSaving = false;
        _isEditing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'පුද්ගලික තොරතුරු සාර්ථකව යාවත්කාලීන කරන ලදී.',
          ),
          backgroundColor: primaryGreen,
        ),
      );

      // Go back to the page that opened PersonalInfoScreen.
      Navigator.pop(context, true);
    } else {
      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ??
                'වෙනස්කම් සුරැකීමට නොහැකි විය. කරුණාකර නැවත උත්සාහ කරන්න.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // =========================================================
  // MAIN UI
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isEditing,

      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isEditing) {
          _showDiscardAndLeaveDialog();
        }
      },

      child: Scaffold(
        backgroundColor: pageBackground,

        body: SafeArea(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: primaryGreen,
                  ),
                )
              : Column(
                  children: [
                    _buildHeader(),

                    Expanded(
                      child: Form(
                        key: _formKey,

                        child: SingleChildScrollView(
                          physics:
                              const BouncingScrollPhysics(),

                          padding:
                              const EdgeInsets.fromLTRB(
                            14,
                            10,
                            14,
                            24,
                          ),

                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,

                            children: [
                              // =========================
                              // PROFILE SUMMARY
                              // =========================

                              _buildProfileSummary(),

                              const SizedBox(
                                height: 20,
                              ),

                              // =========================
                              // PERSONAL DETAILS TITLE
                              // =========================

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment
                                        .spaceBetween,

                                children: [
                                  const Text(
                                    'පුද්ගලික තොරතුරු',

                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight:
                                          FontWeight.w700,
                                      color: textDark,
                                    ),
                                  ),

                                  if (_isEditing)
                                    Container(
                                      padding:
                                          const EdgeInsets
                                              .symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),

                                      decoration:
                                          BoxDecoration(
                                        color:
                                            lightGreenBg,

                                        borderRadius:
                                            BorderRadius
                                                .circular(5),
                                      ),

                                      child: const Text(
                                        'සංස්කරණය කරමින්',

                                        style: TextStyle(
                                          fontSize: 8,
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

                              // =========================
                              // DETAILS CARD
                              // =========================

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

  // =========================================================
  // HEADER
  // =========================================================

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
                  _showDiscardAndLeaveDialog();
                } else {
                  // Returns to Profile page,
                  // if PersonalInfoScreen was opened with Navigator.push().
                  Navigator.pop(context);
                }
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
              'පුද්ගලික තොරතුරු',

              textAlign:
                  TextAlign.center,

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
                          color: primaryGreen,
                        ),

                        SizedBox(
                          width: 3,
                        ),

                        Text(
                          'සංස්කරණය',

                          style: TextStyle(
                            fontSize: 9,
                            fontWeight:
                                FontWeight
                                    .w700,
                            color:
                                primaryGreen,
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

  // =========================================================
  // PROFILE SUMMARY
  // =========================================================

  Widget _buildProfileSummary() {
    return Row(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: const Color(0xffDDEFE2),
              backgroundImage:
                  _profileImagePath != null &&
                          _profileImagePath!.isNotEmpty
                      ? FileImage(
                          File(_profileImagePath!),
                        )
                      : null,
              child:
                  _profileImagePath == null ||
                          _profileImagePath!.isEmpty
                      ? const Icon(
                          Icons.person_rounded,
                          size: 42,
                          color: primaryGreen,
                        )
                      : null,
            ),

            if (_isEditing)
              Positioned(
                right: -2,
                bottom: -2,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _showImageSourceSheet,
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: primaryGreen,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(
          width: 14,
        ),

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment
                    .start,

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
                          FontWeight
                              .w700,

                      color:
                          textDark,
                    ),
                  );
                },
              ),

              const SizedBox(
                height: 4,
              ),

              const Text(
                'ගොවියා',

                style: TextStyle(
                  fontSize: 10.5,
                  color: textGrey,
                ),
              ),

              const SizedBox(
                height: 4,
              ),

              Text(
                'ගොවි අංකය: $_farmerId',

                style:
                    const TextStyle(
                  fontSize: 9,

                  color:
                      Color(
                    0xff98A2B3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================
  // PERSONAL DETAILS CARD
  // =========================================================

  Widget _buildPersonalDetailsCard() {
    return Container(
      width:
          double.infinity,

      decoration:
          BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius
                .circular(10),

        border: Border.all(
          color:
              borderColor,
        ),
      ),

      child: Column(
        children: [
          // FULL NAME

          _EditableProfileRow(
            label:
                'සම්පූර්ණ නම',

            controller:
                _fullNameController,

            isEditing:
                _isEditing,

            validator:
                (value) {
              if (value ==
                      null ||
                  value
                      .trim()
                      .isEmpty) {
                return 'කරුණාකර සම්පූර්ණ නම ඇතුළත් කරන්න.';
              }

              return null;
            },
          ),

          // FARMER ID

          _ReadOnlyProfileRow(
            label:
                'ගොවි අංකය',

            value:
                _farmerId,
          ),

          // NIC NUMBER

          _ReadOnlyProfileRow(
            label:
                'ජාතික හැඳුනුම්පත් අංකය',

            value:
                _nicNumber,
          ),

          // PHONE

          _EditableProfileRow(
            label:
                'දුරකථන අංකය',

            controller:
                _phoneController,

            isEditing:
                _isEditing,

            keyboardType:
                TextInputType
                    .phone,

            validator:
                (value) {
              if (value ==
                      null ||
                  value
                      .trim()
                      .isEmpty) {
                return 'කරුණාකර දුරකථන අංකයක් ඇතුළත් කරන්න.';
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
                return 'කරුණාකර වලංගු දුරකථන අංකයක් ඇතුළත් කරන්න.';
              }

              return null;
            },
          ),

          // ADDRESS

          _EditableProfileRow(
            label:
                'ලිපිනය / දිස්ත්‍රික්කය',

            controller:
                _addressController,

            isEditing:
                _isEditing,

            keyboardType:
                TextInputType
                    .streetAddress,

            maxLines: 3,

            showDivider:
                false,

            validator:
                (value) {
              if (value ==
                      null ||
                  value
                      .trim()
                      .isEmpty) {
                return 'කරුණාකර ලිපිනය ඇතුළත් කරන්න.';
              }

              return null;
            },
          ),
        ],
      ),
    );
  }

  // =========================================================
  // EDIT ACTIONS
  // =========================================================

  Widget _buildEditActions() {
    return Row(
      children: [
        // =========================
        // CANCEL
        // =========================

        Expanded(
          child:
              OutlinedButton(
            onPressed:
                _isSaving
                    ? null
                    : _showCancelDialog,

            style:
                OutlinedButton
                    .styleFrom(
              foregroundColor:
                  primaryGreen,

              disabledForegroundColor:
                  primaryGreen
                      .withOpacity(
                    0.45,
                  ),

              side:
                  const BorderSide(
                color:
                    primaryGreen,

                width: 1,
              ),

              minimumSize:
                  const Size
                      .fromHeight(
                48,
              ),

              elevation: 0,

              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius
                        .circular(9),
              ),
            ),

            child:
                const Text(
              'අවලංගු කරන්න',

              style:
                  TextStyle(
                fontSize: 10,

                fontWeight:
                    FontWeight
                        .w700,

                color:
                    primaryGreen,
              ),
            ),
          ),
        ),

        const SizedBox(
          width: 10,
        ),

        // =========================
        // SAVE CHANGES
        // NO ICON
        // =========================

        Expanded(
          flex: 2,

          child:
              ElevatedButton(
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

              disabledBackgroundColor:
                  primaryGreen
                      .withOpacity(
                    0.55,
                  ),

              disabledForegroundColor:
                  Colors.white,

              minimumSize:
                  const Size
                      .fromHeight(
                48,
              ),

              elevation: 0,

              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius
                        .circular(9),
              ),
            ),

            child: _isSaving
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
                : const Text(
                    'වෙනස්කම් සුරකින්න',

                    style:
                        TextStyle(
                      fontSize:
                          10,

                      fontWeight:
                          FontWeight
                              .w700,

                      color:
                          Colors.white,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // CANCEL EDITING DIALOG
  //
  // Does NOT leave page.
  // =========================================================

  Future<void> _showCancelDialog() async {
    final shouldDiscard =
        await showDialog<bool>(
      context: context,

      builder:
          (dialogContext) {
        return AlertDialog(
          backgroundColor:
              Colors.white,

          surfaceTintColor:
              Colors.white,

          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius
                    .circular(14),
          ),

          title:
              const Text(
            'වෙනස්කම් ඉවතලන්නද?',

            style:
                TextStyle(
              color:
                  textDark,

              fontSize: 17,

              fontWeight:
                  FontWeight
                      .w700,
            ),
          ),

          content:
              const Text(
            'ඔබ සුරැකීමට පෙර කළ වෙනස්කම් නැතිවී යනු ඇත.',

            style:
                TextStyle(
              color:
                  textGrey,

              fontSize: 13,
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },

              style:
                  TextButton
                      .styleFrom(
                foregroundColor:
                    primaryGreen,
              ),

              child:
                  const Text(
                'සංස්කරණය කරගෙන යන්න',

                style:
                    TextStyle(
                  color:
                      primaryGreen,

                  fontWeight:
                      FontWeight
                          .w700,
                ),
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },

              style:
                  TextButton
                      .styleFrom(
                foregroundColor:
                    primaryGreen,
              ),

              child:
                  const Text(
                'ඉවතලන්න',

                style:
                    TextStyle(
                  color:
                      primaryGreen,

                  fontWeight:
                      FontWeight
                          .w700,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDiscard ==
            true &&
        mounted) {
      _cancelEditing();
    }
  }

  // =========================================================
  // BACK BUTTON DISCARD DIALOG
  //
  // Discard -> returns to previous/Profile screen.
  // =========================================================

  Future<void> _showDiscardAndLeaveDialog() async {
    final shouldDiscard =
        await showDialog<bool>(
      context: context,

      builder:
          (dialogContext) {
        return AlertDialog(
          backgroundColor:
              Colors.white,

          surfaceTintColor:
              Colors.white,

          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius
                    .circular(14),
          ),

          title:
              const Text(
            'වෙනස්කම් ඉවතලන්නද?',

            style:
                TextStyle(
              color:
                  textDark,

              fontSize: 17,

              fontWeight:
                  FontWeight
                      .w700,
            ),
          ),

          content:
              const Text(
            'ඔබ සුරැකීමට පෙර කළ වෙනස්කම් නැතිවී යනු ඇත.',

            style:
                TextStyle(
              color:
                  textGrey,

              fontSize: 13,
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },

              style:
                  TextButton
                      .styleFrom(
                foregroundColor:
                    primaryGreen,
              ),

              child:
                  const Text(
                'සංස්කරණය කරගෙන යන්න',

                style:
                    TextStyle(
                  color:
                      primaryGreen,

                  fontWeight:
                      FontWeight
                          .w700,
                ),
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },

              style:
                  TextButton
                      .styleFrom(
                foregroundColor:
                    primaryGreen,
              ),

              child:
                  const Text(
                'ඉවතලන්න',

                style:
                    TextStyle(
                  color:
                      primaryGreen,

                  fontWeight:
                      FontWeight
                          .w700,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDiscard !=
            true ||
        !mounted) {
      return;
    }

    _cancelEditing();

    if (!mounted) {
      return;
    }

    Navigator.pop(
      context,
    );
  }
}

// =========================================================
// EDITABLE PROFILE ROW
// =========================================================

class _EditableProfileRow
    extends StatelessWidget {
  final String label;

  final TextEditingController
      controller;

  final bool
      isEditing;

  final TextInputType?
      keyboardType;

  final String? Function(
    String?,
  )? validator;

  final int
      maxLines;

  final bool
      showDivider;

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
      width:
          double.infinity,

      padding:
          const EdgeInsets
              .symmetric(
        horizontal: 12,
        vertical: 9,
      ),

      decoration:
          BoxDecoration(
        border:
            showDivider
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

              cursorColor:
                  _PersonalInfoScreenState
                      .primaryGreen,

              style:
                  const TextStyle(
                fontSize: 11,

                fontWeight:
                    FontWeight
                        .w600,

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

                floatingLabelStyle:
                    const TextStyle(
                  fontSize: 10,

                  color:
                      _PersonalInfoScreenState
                          .primaryGreen,
                ),

                filled:
                    true,

                fillColor:
                    _PersonalInfoScreenState
                        .lightGreenBg,

                contentPadding:
                    const EdgeInsets
                        .symmetric(
                  horizontal:
                      11,

                  vertical:
                      10,
                ),

                border:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius
                          .circular(
                    8,
                  ),

                  borderSide:
                      BorderSide
                          .none,
                ),

                enabledBorder:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius
                          .circular(
                    8,
                  ),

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
                          .circular(
                    8,
                  ),

                  borderSide:
                      const BorderSide(
                    color:
                        _PersonalInfoScreenState
                            .primaryGreen,

                    width:
                        1.2,
                  ),
                ),

                errorBorder:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius
                          .circular(
                    8,
                  ),

                  borderSide:
                      const BorderSide(
                    color:
                        Colors.red,
                  ),
                ),

                focusedErrorBorder:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius
                          .circular(
                    8,
                  ),

                  borderSide:
                      const BorderSide(
                    color:
                        Colors.red,

                    width:
                        1.2,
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
                    fontSize:
                        8.5,

                    color:
                        _PersonalInfoScreenState
                            .textGrey,
                  ),
                ),

                const SizedBox(
                  height:
                      3,
                ),

                Text(
                  controller
                      .text,

                  style:
                      const TextStyle(
                    fontSize:
                        10.5,

                    fontWeight:
                        FontWeight
                            .w700,

                    color:
                        _PersonalInfoScreenState
                            .textDark,

                    height:
                        1.35,
                  ),
                ),
              ],
            ),
    );
  }
}

// =========================================================
// READ ONLY PROFILE ROW
// =========================================================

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
      width:
          double.infinity,

      padding:
          const EdgeInsets
              .symmetric(
        horizontal: 12,
        vertical: 9,
      ),

      decoration:
          const BoxDecoration(
        border: Border(
          bottom:
              BorderSide(
            color:
                _PersonalInfoScreenState
                    .borderColor,
          ),
        ),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment
                .start,

        children: [
          Row(
            children: [
              Text(
                label,

                style:
                    const TextStyle(
                  fontSize:
                      8.5,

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

                size:
                    10,

                color:
                    _PersonalInfoScreenState
                        .textGrey,
              ),
            ],
          ),

          const SizedBox(
            height:
                3,
          ),

          Text(
            value,

            style:
                const TextStyle(
              fontSize:
                  10.5,

              fontWeight:
                  FontWeight
                      .w700,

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