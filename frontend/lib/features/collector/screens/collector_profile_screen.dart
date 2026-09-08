import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/collector_storage_service.dart';
import '../../../core/services/language_service.dart';
import '../../auth/screens/collector_login_screen.dart';
import 'collector_change_password_screen.dart';

class CollectorProfileScreen extends StatefulWidget {
  const CollectorProfileScreen({super.key});

  @override
  State<CollectorProfileScreen> createState() =>
      _CollectorProfileScreenState();
}

class _CollectorProfileScreenState
    extends State<CollectorProfileScreen> {
  static const Color primaryGreen =
      Color(0xFF0B6B2D);

  static const Color pageBg =
      Color(0xFFF7F9F7);

  static const Color textDark =
      Color(0xFF252B28);

  static const Color textGrey =
      Color(0xFF667085);

  static const Color borderColor =
      Color(0xFFE7ECE8);

  static const Color lightGreen =
      Color(0xFFEEF7F0);

  static const String _photoStorageKey =
      'collector_profile_photo';

  LanguageService get languageService =>
      LanguageService.instance;

  bool get isSinhala =>
      languageService.isSinhala;

  bool _isLoading = true;

  String _fullName = 'Collector';
  String _collectorId = '---';
  String _nicNumber = '---';
  String _phoneNumber = '---';

  String _routeName = 'Not Assigned';
  String _collectionCenter = 'Not Assigned';
  String _district = 'Not Assigned';

  String? _profilePhotoPath;

  final ImagePicker _imagePicker =
      ImagePicker();

  @override
  void initState() {
    super.initState();

    languageService.addListener(
      _onLanguageChanged,
    );

    _loadCollectorData();
  }

  @override
  void dispose() {
    languageService.removeListener(
      _onLanguageChanged,
    );

    super.dispose();
  }

  void _onLanguageChanged() {
    if (!mounted) return;

    setState(() {});
  }

  // =========================================================
  // LOAD COLLECTOR DATA
  // =========================================================

  Future<void> _loadCollectorData() async {
    try {
      final collector =
          await CollectorStorageService.getCollector();

      final prefs =
          await SharedPreferences.getInstance();

      final savedPhotoPath =
          prefs.getString(_photoStorageKey);

      if (!mounted) return;

      setState(() {
        _fullName =
            collector?['full_name']?.toString() ??
                'Collector';

        _collectorId =
            collector?['collector_id']?.toString() ??
                '---';

        _nicNumber =
            collector?['nic_number']?.toString() ??
                '---';

        _phoneNumber =
            collector?['phone_number']?.toString() ??
                '---';

        _routeName =
            collector?['route_name']?.toString() ??
                'Not Assigned';

        _collectionCenter =
            collector?['collection_center']
                    ?.toString() ??
                'Not Assigned';

        _district =
            collector?['district']?.toString() ??
                'Not Assigned';

        _profilePhotoPath =
            savedPhotoPath;

        _isLoading = false;
      });
    } catch (error) {
      debugPrint(
        'Collector profile load error: $error',
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  // =========================================================
  // LANGUAGE
  // =========================================================

  void _selectLanguage(String language) {
    languageService.setLanguage(language);

    if (!mounted) return;

    setState(() {});
  }

  Widget _buildLanguageSelector() {
    final bool sinhalaSelected =
        languageService.isSinhala;

    return PopupMenuButton<String>(
      onSelected: _selectLanguage,

      offset: const Offset(0, 48),

      color: Colors.white,

      elevation: 8,

      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(14),
      ),

      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: 'si',
          child: Row(
            children: [
              const Text(
                '🇱🇰',
                style: TextStyle(
                  fontSize: 19,
                ),
              ),

              const SizedBox(width: 10),

              Text(
                'සිංහල',
                style: TextStyle(
                  color: sinhalaSelected
                      ? primaryGreen
                      : Colors.black87,
                  fontSize: 15,
                  fontWeight: sinhalaSelected
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),

              const Spacer(),

              if (sinhalaSelected)
                const Icon(
                  Icons.check_circle,
                  color: primaryGreen,
                  size: 19,
                ),
            ],
          ),
        ),

        PopupMenuItem<String>(
          value: 'en',
          child: Row(
            children: [
              const Text(
                '🇬🇧',
                style: TextStyle(
                  fontSize: 19,
                ),
              ),

              const SizedBox(width: 10),

              Text(
                'English',
                style: TextStyle(
                  color: !sinhalaSelected
                      ? primaryGreen
                      : Colors.black87,
                  fontSize: 15,
                  fontWeight: !sinhalaSelected
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),

              const Spacer(),

              if (!sinhalaSelected)
                const Icon(
                  Icons.check_circle,
                  color: primaryGreen,
                  size: 19,
                ),
            ],
          ),
        ),
      ],

      child: Container(
        padding:
            const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(22),
          border: Border.all(
            color: borderColor,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.language_rounded,
              size: 15,
              color: primaryGreen,
            ),

            const SizedBox(width: 6),

            Text(
              sinhalaSelected
                  ? 'සිංහල'
                  : 'English',
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight:
                    FontWeight.w700,
                color: primaryGreen,
              ),
            ),

            const SizedBox(width: 3),

            const Icon(
              Icons
                  .keyboard_arrow_down_rounded,
              size: 17,
              color: primaryGreen,
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // SHOW PHOTO OPTIONS
  // =========================================================

  Future<void> _showPhotoOptions() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape:
          const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding:
                const EdgeInsets.fromLTRB(
              20,
              12,
              20,
              20,
            ),
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color:
                        const Color(
                      0xFFD0D5D2,
                    ),
                    borderRadius:
                        BorderRadius.circular(
                      10,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                Align(
                  alignment:
                      Alignment.centerLeft,
                  child: Text(
                    isSinhala
                        ? 'පැතිකඩ ඡායාරූපය'
                        : 'Profile Photo',
                    style:
                        const TextStyle(
                      fontSize: 15,
                      fontWeight:
                          FontWeight.w700,
                      color: textDark,
                    ),
                  ),
                ),

                const SizedBox(height: 5),

                Align(
                  alignment:
                      Alignment.centerLeft,
                  child: Text(
                    isSinhala
                        ? 'ඔබගේ ඡායාරූපය යාවත්කාලීන කරන ආකාරය තෝරන්න.'
                        : 'Choose how you want to update your photo.',
                    style:
                        const TextStyle(
                      fontSize: 10,
                      color: textGrey,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                _PhotoOptionTile(
                  icon:
                      Icons.camera_alt_outlined,
                  title: isSinhala
                      ? 'ඡායාරූපයක් ගන්න'
                      : 'Take Photo',
                  subtitle: isSinhala
                      ? 'ඔබගේ කැමරාව භාවිතා කරන්න'
                      : 'Use your camera',
                  onTap: () {
                    Navigator.pop(
                      sheetContext,
                    );

                    _pickProfilePhoto(
                      ImageSource.camera,
                    );
                  },
                ),

                const SizedBox(height: 10),

                _PhotoOptionTile(
                  icon:
                      Icons
                          .photo_library_outlined,
                  title: isSinhala
                      ? 'ගැලරියෙන් තෝරන්න'
                      : 'Choose from Gallery',
                  subtitle: isSinhala
                      ? 'ඔබගේ උපාංගයෙන් ඡායාරූපයක් තෝරන්න'
                      : 'Select a photo from your device',
                  onTap: () {
                    Navigator.pop(
                      sheetContext,
                    );

                    _pickProfilePhoto(
                      ImageSource.gallery,
                    );
                  },
                ),

                if (_profilePhotoPath !=
                        null &&
                    _profilePhotoPath!
                        .isNotEmpty) ...[
                  const SizedBox(height: 10),

                  _PhotoOptionTile(
                    icon:
                        Icons.delete_outline,
                    title: isSinhala
                        ? 'ඡායාරූපය ඉවත් කරන්න'
                        : 'Remove Photo',
                    subtitle: isSinhala
                        ? 'පෙරනිමි පැතිකඩ අයිකනය භාවිතා කරන්න'
                        : 'Use the default profile icon',
                    iconColor:
                        const Color(
                      0xFFD92D20,
                    ),
                    onTap: () {
                      Navigator.pop(
                        sheetContext,
                      );

                      _removeProfilePhoto();
                    },
                  ),
                ],

                const SizedBox(height: 8),

                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(
                        sheetContext,
                      );
                    },
                    style:
                        TextButton.styleFrom(
                      backgroundColor:
                          const Color(
                        0xFFF7F9F7,
                      ),
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          10,
                        ),
                      ),
                    ),
                    child: Text(
                      isSinhala
                          ? 'අවලංගු කරන්න'
                          : 'Cancel',
                      style:
                          const TextStyle(
                        color: textGrey,
                        fontSize: 11,
                        fontWeight:
                            FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // =========================================================
  // PICK PROFILE PHOTO
  // =========================================================

  Future<void> _pickProfilePhoto(
    ImageSource source,
  ) async {
    try {
      final XFile? pickedFile =
          await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1000,
        maxHeight: 1000,
      );

      if (pickedFile == null) {
        return;
      }

      final prefs =
          await SharedPreferences.getInstance();

      await prefs.setString(
        _photoStorageKey,
        pickedFile.path,
      );

      if (!mounted) return;

      setState(() {
        _profilePhotoPath =
            pickedFile.path;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            isSinhala
                ? 'පැතිකඩ ඡායාරූපය සාර්ථකව යාවත්කාලීන කරන ලදී.'
                : 'Profile photo updated successfully.',
          ),
          backgroundColor: primaryGreen,
        ),
      );
    } catch (error) {
      debugPrint(
        'Profile photo selection error: $error',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            isSinhala
                ? 'පැතිකඩ ඡායාරූපය යාවත්කාලීන කළ නොහැක.'
                : 'Unable to update profile photo.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // =========================================================
  // REMOVE PROFILE PHOTO
  // =========================================================

  Future<void> _removeProfilePhoto() async {
    try {
      final prefs =
          await SharedPreferences.getInstance();

      await prefs.remove(
        _photoStorageKey,
      );

      if (!mounted) return;

      setState(() {
        _profilePhotoPath = null;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            isSinhala
                ? 'පැතිකඩ ඡායාරූපය ඉවත් කරන ලදී.'
                : 'Profile photo removed.',
          ),
          backgroundColor: primaryGreen,
        ),
      );
    } catch (error) {
      debugPrint(
        'Remove profile photo error: $error',
      );
    }
  }

  // =========================================================
  // PROFILE PHOTO WIDGET
  // =========================================================

  Widget _buildProfileAvatar() {
    final hasPhoto =
        _profilePhotoPath != null &&
            _profilePhotoPath!.isNotEmpty &&
            File(
              _profilePhotoPath!,
            ).existsSync();

    return GestureDetector(
      onTap: _showPhotoOptions,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration:
                const BoxDecoration(
              color: Color(0xFFDDEFE2),
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: hasPhoto
                  ? Image.file(
                      File(
                        _profilePhotoPath!,
                      ),
                      width: 68,
                      height: 68,
                      fit: BoxFit.cover,
                    )
                  : const Icon(
                      Icons.person_rounded,
                      size: 42,
                      color: primaryGreen,
                    ),
            ),
          ),

          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 25,
              height: 25,
              decoration:
                  const BoxDecoration(
                color: primaryGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                size: 13,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // LOGOUT
  // =========================================================

  Future<void> _logout() async {
    final shouldLogout =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(14),
          ),
          title: Text(
            isSinhala
                ? 'ඉවත් වන්න'
                : 'Logout',
            style: const TextStyle(
              color: textDark,
              fontWeight:
                  FontWeight.w700,
            ),
          ),
          content: Text(
            isSinhala
                ? 'ඔබගේ එකතුකරු ගිණුමෙන් ඉවත් වීමට අවශ්‍ය බව විශ්වාසද?'
                : 'Are you sure you want to logout from your collector account?',
            style: const TextStyle(
              color: textGrey,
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
              child: Text(
                isSinhala
                    ? 'අවලංගු කරන්න'
                    : 'Cancel',
                style:
                    const TextStyle(
                  color: primaryGreen,
                  fontWeight:
                      FontWeight.w700,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(
                  0xFFD92D20,
                ),
                foregroundColor:
                    Colors.white,
                elevation: 0,
                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                    8,
                  ),
                ),
              ),
              child: Text(
                isSinhala
                    ? 'ඉවත් වන්න'
                    : 'Logout',
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) {
      return;
    }

    await CollectorStorageService
        .clearSession();

    if (!mounted) return;

    Navigator.of(context)
        .pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) =>
            const CollectorLoginScreen(),
      ),
      (route) => false,
    );
  }

  // =========================================================
  // UI
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: RefreshIndicator(
                color: primaryGreen,
                onRefresh:
                    _loadCollectorData,
                child:
                    SingleChildScrollView(
                  physics:
                      const AlwaysScrollableScrollPhysics(
                    parent:
                        BouncingScrollPhysics(),
                  ),
                  padding:
                      const EdgeInsets
                          .fromLTRB(
                    14,
                    16,
                    14,
                    24,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      _buildProfileHeader(),

                      const SizedBox(
                        height: 22,
                      ),

                      Text(
                        isSinhala
                            ? 'පෞද්ගලික තොරතුරු'
                            : 'Personal Information',
                        style:
                            const TextStyle(
                          fontSize: 11,
                          fontWeight:
                              FontWeight.w700,
                          color: textDark,
                        ),
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      _buildPersonalInformationCard(),

                      const SizedBox(
                        height: 16,
                      ),

                      Text(
                        isSinhala
                            ? 'එකතු කිරීමේ පැවරීම'
                            : 'Collection Assignment',
                        style:
                            const TextStyle(
                          fontSize: 11,
                          fontWeight:
                              FontWeight.w700,
                          color: textDark,
                        ),
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      _buildAssignmentCard(),

                      const SizedBox(
                        height: 16,
                      ),

                      Text(
                        isSinhala
                            ? 'ගිණුම සහ සැකසුම්'
                            : 'Account & Settings',
                        style:
                            const TextStyle(
                          fontSize: 11,
                          fontWeight:
                              FontWeight.w700,
                          color: textDark,
                        ),
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      _buildSettingsCard(),

                      const SizedBox(
                        height: 14,
                      ),

                      _buildLogoutButton(),
                    ],
                  ),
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
      alignment: Alignment.center,
      decoration:
          const BoxDecoration(
        color: primaryGreen,
      ),
      child: Text(
        isSinhala
            ? 'පැතිකඩ'
            : 'Profile',
        style: const TextStyle(
          fontSize: 15,
          fontWeight:
              FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  // =========================================================
  // PROFILE HEADER CARD
  // =========================================================

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
        ),
        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withOpacity(
              0.02,
            ),
            blurRadius: 6,
            offset:
                const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildProfileAvatar(),

          const SizedBox(
            width: 14,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  _isLoading
                      ? '...'
                      : _fullName,
                  style:
                      const TextStyle(
                    fontSize: 15,
                    fontWeight:
                        FontWeight.w700,
                    color: textDark,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                Text(
                  isSinhala
                      ? 'එකතුකරු'
                      : 'Collector',
                  style:
                      const TextStyle(
                    fontSize: 10.5,
                    color: textGrey,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                Text(
                  _isLoading
                      ? (isSinhala
                          ? 'එකතුකරු ID: ...'
                          : 'Collector ID: ...')
                      : (isSinhala
                          ? 'එකතුකරු ID: $_collectorId'
                          : 'Collector ID: $_collectorId'),
                  style:
                      const TextStyle(
                    fontSize: 9,
                    fontWeight:
                        FontWeight.w500,
                    color:
                        Color(0xFF98A2B3),
                  ),
                ),

                const SizedBox(
                  height: 6,
                ),

                GestureDetector(
                  onTap:
                      _showPhotoOptions,
                  child: Text(
                    isSinhala
                        ? 'ඡායාරූපය වෙනස් කරන්න'
                        : 'Change photo',
                    style:
                        const TextStyle(
                      fontSize: 8.5,
                      fontWeight:
                          FontWeight.w700,
                      color:
                          primaryGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // PERSONAL INFORMATION CARD
  // =========================================================

  Widget _buildPersonalInformationCard() {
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
          _ProfileRow(
            label: isSinhala
                ? 'ජා.හැ.අංකය'
                : 'NIC',
            value: _isLoading
                ? '...'
                : _nicNumber,
          ),

          _ProfileRow(
            label: isSinhala
                ? 'දුරකථන අංකය'
                : 'Phone Number',
            value: _isLoading
                ? '...'
                : _phoneNumber,
          ),

          _ProfileRow(
            label: isSinhala
                ? 'දිස්ත්‍රික්කය'
                : 'District',
            value: _isLoading
                ? '...'
                : (_district ==
                        'Not Assigned'
                    ? (isSinhala
                        ? 'පවරා නැත'
                        : 'Not Assigned')
                    : _district),
            showDivider: false,
          ),
        ],
      ),
    );
  }

  // =========================================================
  // COLLECTION ASSIGNMENT
  // =========================================================

  Widget _buildAssignmentCard() {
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
          _ProfileRow(
            label: isSinhala
                ? 'පවරා ඇති මාර්ගය'
                : 'Assigned Route',
            value: _isLoading
                ? '...'
                : (_routeName ==
                        'Not Assigned'
                    ? (isSinhala
                        ? 'පවරා නැත'
                        : 'Not Assigned')
                    : _routeName),
          ),

          _ProfileRow(
            label: isSinhala
                ? 'එකතු කිරීමේ මධ්‍යස්ථානය'
                : 'Collection Center',
            value: _isLoading
                ? '...'
                : (_collectionCenter ==
                        'Not Assigned'
                    ? (isSinhala
                        ? 'පවරා නැත'
                        : 'Not Assigned')
                    : _collectionCenter),
            showDivider: false,
          ),
        ],
      ),
    );
  }

  // =========================================================
  // SETTINGS CARD
  // =========================================================

  Widget _buildSettingsCard() {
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
          // LANGUAGE
          _LanguageTile(
            isSinhala: isSinhala,
            languageSelector:
                _buildLanguageSelector(),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // LOGOUT BUTTON
  // =========================================================

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: TextButton(
        onPressed: _logout,
        style:
            TextButton.styleFrom(
          foregroundColor:
              const Color(
            0xFFD92D20,
          ),
          backgroundColor:
              const Color(
            0xFFFFF3F2,
          ),
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
              9,
            ),
          ),
        ),
        child: Text(
          isSinhala
              ? 'ඉවත් වන්න'
              : 'Logout',
          style:
              const TextStyle(
            fontSize: 10.5,
            fontWeight:
                FontWeight.w700,
            color: Color(
              0xFFD92D20,
            ),
          ),
        ),
      ),
    );
  }
}

// =========================================================
// LANGUAGE TILE
// =========================================================

class _LanguageTile
    extends StatelessWidget {
  final bool isSinhala;
  final Widget languageSelector;

  const _LanguageTile({
    required this.isSinhala,
    required this.languageSelector,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 11,
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration:
                BoxDecoration(
              color:
                  const Color(0xFFEEF7F0),
              borderRadius:
                  BorderRadius.circular(
                9,
              ),
            ),
            child: const Icon(
              Icons.language_rounded,
              size: 18,
              color:
                  Color(0xFF0B6B2D),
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
                      ? 'භාෂාව'
                      : 'Language',
                  style:
                      const TextStyle(
                    fontSize: 10.5,
                    fontWeight:
                        FontWeight.w700,
                    color:
                        Color(0xFF252B28),
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  isSinhala
                      ? 'යෙදුමේ භාෂාව වෙනස් කරන්න'
                      : 'Change app language',
                  style:
                      const TextStyle(
                    fontSize: 8.5,
                    color:
                        Color(0xFF667085),
                  ),
                ),
              ],
            ),
          ),

          languageSelector,
        ],
      ),
    );
  }
}

// =========================================================
// PHOTO OPTION TILE
// =========================================================

class _PhotoOptionTile
    extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color iconColor;

  const _PhotoOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor =
        const Color(0xFF0B6B2D),
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius:
          BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding:
            const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color:
              const Color(0xFFF8FAF8),
          borderRadius:
              BorderRadius.circular(12),
          border: Border.all(
            color:
                const Color(0xFFE7ECE8),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration:
                  BoxDecoration(
                color: iconColor
                    .withOpacity(.10),
                shape:
                    BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 19,
                color: iconColor,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style:
                        const TextStyle(
                      fontSize: 11,
                      fontWeight:
                          FontWeight.w700,
                      color:
                          Color(0xFF252B28),
                    ),
                  ),

                  const SizedBox(
                    height: 3,
                  ),

                  Text(
                    subtitle,
                    style:
                        const TextStyle(
                      fontSize: 8.5,
                      color:
                          Color(0xFF667085),
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons
                  .chevron_right_rounded,
              size: 18,
              color:
                  Color(0xFF98A2B3),
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================
// PROFILE INFORMATION ROW
// =========================================================

class _ProfileRow
    extends StatelessWidget {
  final String label;
  final String value;
  final bool showDivider;

  const _ProfileRow({
    required this.label,
    required this.value,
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
        vertical: 11,
      ),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(
                bottom: BorderSide(
                  color:
                      Color(0xFFE7ECE8),
                ),
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style:
                const TextStyle(
              fontSize: 8.5,
              color:
                  Color(0xFF667085),
            ),
          ),

          const SizedBox(
            height: 3,
          ),

          Text(
            value,
            style:
                const TextStyle(
              fontSize: 10.5,
              fontWeight:
                  FontWeight.w700,
              color:
                  Color(0xFF252B28),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
