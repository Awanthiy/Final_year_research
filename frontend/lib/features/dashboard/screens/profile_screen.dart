import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../core/services/farmer_service.dart';
import '../../../core/services/farmer_notifier.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/profile_image_notifier.dart';
import '../../../core/services/language_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.currentIndex = 3,
    this.onBottomNavTap,
  });

  final int currentIndex;
  final ValueChanged<int>? onBottomNavTap;

  static const Color primaryGreen = Color(0xff0B6B2D);
  static const Color darkGreen = Color(0xff084F23);
  static const Color pageBackground = Color(0xffF8FAF8);
  static const Color textDark = Color(0xff1D2939);
  static const Color textMuted = Color(0xff667085);
  static const Color lightGreen = Color(0xffEEF8F1);
  static const Color borderColor = Color(0xffE6EAE7);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  LanguageService get languageService => LanguageService.instance;

  bool get isSinhala => languageService.isSinhala;

  String _userName = 'Farmer';
  String _farmerId = '---';
  String _nicNumber = '---';
  String _phoneNumber = '---';
  String _address = '';

  String _routeName = 'Not Assigned';
  String _collectorName = 'Not Assigned';
  String _collectorId = '---';
  String _collectorPhone = '---';

  bool _isLoading = true;
  bool _profileLoadFailed = false;
  bool _isSavingAddress = false;

  final ImagePicker _imagePicker = ImagePicker();

  static const String _baseUrl = 'https://final-year-research-rust.vercel.app';

  @override
  void initState() {
    super.initState();

    languageService.addListener(_onLanguageChanged);

    _loadFarmerData();

    if (!ProfileImageNotifier.instance.hasLoaded) {
      ProfileImageNotifier.instance.load();
    }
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

  // ============================================================
  // LOAD FARMER DATA
  // ============================================================

  Future<void> _loadFarmerData() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _profileLoadFailed = false;
      });
    }

    try {
      final token = await StorageService.getToken();

      if (token == null || token.isEmpty) {
        await _loadCachedFarmerData();
        return;
      }

      final response = await http.get(
        Uri.parse('$_baseUrl/api/farmers/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true &&
          data['profile'] != null) {
        final profile = Map<String, dynamic>.from(data['profile']);

        await StorageService.updateFarmer(profile);

        if (!mounted) return;

        setState(() {
          _userName = profile['full_name']?.toString() ?? 'Farmer';
          _farmerId = profile['farmer_id']?.toString() ?? '---';
          _nicNumber = profile['nic_number']?.toString() ?? '---';
          _phoneNumber = profile['phone_number']?.toString() ?? '---';
          _address = profile['district']?.toString() ?? '';

          _routeName = profile['route_name']?.toString() ?? 'Not Assigned';

          _collectorName =
              profile['collector_name']?.toString() ?? 'Not Assigned';

          _collectorId = profile['collector_id']?.toString() ?? '---';

          _collectorPhone = profile['collector_phone']?.toString() ?? '---';

          _isLoading = false;
          _profileLoadFailed = false;
        });

        return;
      }

      await _loadCachedFarmerData(failed: true);
    } catch (error) {
      debugPrint('Profile load error: $error');

      await _loadCachedFarmerData(failed: true);
    }
  }

  // ============================================================
  // LOAD CACHED DATA
  // ============================================================

  Future<void> _loadCachedFarmerData({
    bool failed = false,
  }) async {
    final farmer = await StorageService.getFarmer();

    if (!mounted) return;

    setState(() {
      _userName = farmer?['full_name']?.toString() ?? 'Farmer';
      _farmerId = farmer?['farmer_id']?.toString() ?? '---';
      _nicNumber = farmer?['nic_number']?.toString() ?? '---';
      _phoneNumber = farmer?['phone_number']?.toString() ?? '---';
      _address = farmer?['district']?.toString() ?? '';

      _routeName = farmer?['route_name']?.toString() ?? 'Not Assigned';

      _collectorName =
          farmer?['collector_name']?.toString() ?? 'Not Assigned';

      _collectorId = farmer?['collector_id']?.toString() ?? '---';

      _collectorPhone = farmer?['collector_phone']?.toString() ?? '---';

      _isLoading = false;
      _profileLoadFailed = failed;
    });
  }

  // ============================================================
  // SNACKBAR HELPER
  // ============================================================

  void _showSnack(String message, {Color? color}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  // ============================================================
  // PROFILE PHOTO
  // ============================================================

  Future<void> _showImageSourceSheet() async {
    final hasImage = (ProfileImageNotifier.instance.value ?? '').isNotEmpty;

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
            padding: const EdgeInsets.only(top: 8, bottom: 12),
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
                Text(
                  isSinhala
                      ? 'පැතිකඩ ඡායාරූපය යාවත්කාලීන කරන්න'
                      : 'Update Profile Photo',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: ProfileScreen.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_outlined,
                    color: ProfileScreen.primaryGreen,
                  ),
                  title: Text(
                    isSinhala ? 'ඡායාරූපයක් ගන්න' : 'Take a Photo',
                    style: const TextStyle(
                      color: ProfileScreen.textDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => Navigator.pop(sheetContext, 'camera'),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: ProfileScreen.primaryGreen,
                  ),
                  title: Text(
                    isSinhala ? 'ගැලරියෙන් තෝරන්න' : 'Choose from Gallery',
                    style: const TextStyle(
                      color: ProfileScreen.textDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => Navigator.pop(sheetContext, 'gallery'),
                ),
                if (hasImage)
                  ListTile(
                    leading: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.red,
                    ),
                    title: Text(
                      isSinhala ? 'ඡායාරූපය ඉවත් කරන්න' : 'Remove Photo',
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: () => Navigator.pop(sheetContext, 'remove'),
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

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1000,
        imageQuality: 85,
      );

      if (pickedFile == null || !mounted) return;

      await ProfileImageNotifier.instance.updateImage(pickedFile.path);

      _showSnack(
        isSinhala
            ? 'පැතිකඩ ඡායාරූපය යාවත්කාලීන කරන ලදී.'
            : 'Profile photo updated.',
        color: ProfileScreen.primaryGreen,
      );
    } catch (_) {
      _showSnack(
        isSinhala
            ? 'කැමරාව හෝ ගැලරිය විවෘත කිරීමට නොහැකි විය.'
            : 'Could not open the camera or gallery.',
        color: Colors.red,
      );
    }
  }

  Future<void> _removeProfileImage() async {
    final shouldRemove = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: Text(
            isSinhala ? 'ඡායාරූපය ඉවත් කරන්නද?' : 'Remove Photo?',
            style: const TextStyle(
              color: ProfileScreen.textDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            isSinhala
                ? 'ඔබ තෝරාගත් පැතිකඩ ඡායාරූපය මෙම උපාංගයෙන් ඉවත් කරනු ලැබේ.'
                : 'The selected profile photo will be removed from this device.',
            style: const TextStyle(color: ProfileScreen.textMuted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                isSinhala ? 'අවලංගු කරන්න' : 'Cancel',
                style: const TextStyle(
                  color: ProfileScreen.primaryGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                isSinhala ? 'ඉවත් කරන්න' : 'Remove',
                style: const TextStyle(
                  color: Colors.red,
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

    _showSnack(
      isSinhala
          ? 'පැතිකඩ ඡායාරූපය ඉවත් කරන ලදී.'
          : 'Profile photo removed.',
      color: ProfileScreen.primaryGreen,
    );
  }

  // ============================================================
  // ADDRESS EDIT
  // ============================================================

  Future<void> _editAddress() async {
    if (_isLoading || _profileLoadFailed) {
      _showSnack(
        isSinhala
            ? 'පැතිකඩ දත්ත පූරණය වී නැත. කරුණාකර නැවත උත්සාහ කරන්න.'
            : 'Profile data is not loaded. Please try again.',
        color: Colors.red,
      );
      return;
    }

    final newValue = await showDialog<String>(
      context: context,
      builder: (_) => _AddressDialog(
        initialValue: _address,
        isSinhala: isSinhala,
      ),
    );

    if (newValue == null || !mounted) return;

    if (newValue == _address.trim()) return;

    setState(() => _isSavingAddress = true);

    final result = await FarmerService.updateProfile(
      fullName: _userName,
      phoneNumber: _phoneNumber,
      district: newValue,
    );

    if (!mounted) return;

    if (result['success'] == true) {
      final currentFarmer = await StorageService.getFarmer() ?? {};

      currentFarmer['district'] = newValue;

      await FarmerNotifier.instance.updateFarmer(currentFarmer);

      if (!mounted) return;

      setState(() {
        _address = newValue;
        _isSavingAddress = false;
      });

      _showSnack(
        isSinhala
            ? 'ලිපිනය සාර්ථකව යාවත්කාලීන කරන ලදී.'
            : 'Address updated successfully.',
        color: ProfileScreen.primaryGreen,
      );
    } else {
      setState(() => _isSavingAddress = false);

      _showSnack(
        result['message']?.toString() ??
            (isSinhala
                ? 'වෙනස්කම් සුරැකීමට නොහැකි විය. කරුණාකර නැවත උත්සාහ කරන්න.'
                : 'Could not save changes. Please try again.'),
        color: Colors.red,
      );
    }
  }

  // ============================================================
  // LANGUAGE
  // ============================================================

  void _selectLanguage(String language) {
    languageService.setLanguage(language);

    if (!mounted) return;

    setState(() {});
  }

  Widget _buildLanguageSelector() {
    final bool sinhalaSelected = languageService.isSinhala;

    return PopupMenuButton<String>(
      onSelected: _selectLanguage,
      offset: const Offset(0, 48),
      color: Colors.white,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: 'si',
          child: Row(
            children: [
              const Text(
                '🇱🇰',
                style: TextStyle(fontSize: 19),
              ),
              const SizedBox(width: 10),
              Text(
                'සිංහල',
                style: TextStyle(
                  color: sinhalaSelected
                      ? ProfileScreen.primaryGreen
                      : Colors.black87,
                  fontSize: 15,
                  fontWeight:
                      sinhalaSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const Spacer(),
              if (sinhalaSelected)
                const Icon(
                  Icons.check_circle,
                  color: ProfileScreen.primaryGreen,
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
                style: TextStyle(fontSize: 19),
              ),
              const SizedBox(width: 10),
              Text(
                'English',
                style: TextStyle(
                  color: !sinhalaSelected
                      ? ProfileScreen.primaryGreen
                      : Colors.black87,
                  fontSize: 15,
                  fontWeight:
                      !sinhalaSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const Spacer(),
              if (!sinhalaSelected)
                const Icon(
                  Icons.check_circle,
                  color: ProfileScreen.primaryGreen,
                  size: 19,
                ),
            ],
          ),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: ProfileScreen.borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.language_rounded,
              size: 15,
              color: ProfileScreen.primaryGreen,
            ),
            const SizedBox(width: 6),
            Text(
              sinhalaSelected ? 'සිංහල' : 'English',
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: ProfileScreen.primaryGreen,
              ),
            ),
            const SizedBox(width: 3),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 17,
              color: ProfileScreen.primaryGreen,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // PRIVACY POLICY
  // ============================================================

  Future<void> _showPrivacyPolicy(BuildContext context) async {
    final bool sinhala = isSinhala;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: Text(
            sinhala ? 'පෞද්ගලිකත්ව ප්‍රතිපත්තිය' : 'Privacy Policy',
            style: const TextStyle(
              color: ProfileScreen.textDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: SingleChildScrollView(
            child: Text(
              sinhala
                  ? 'තේ එකතු කිරීමේ කළමනාකරණ පද්ධතිය ඔබගේ පෞද්ගලිකත්වයට ගරු කරන අතර ඔබගේ පෞද්ගලික දත්ත ආරක්ෂා කිරීමට කැපවී සිටී.\n\n'
                      '• ඔබගේ නම, ජාතික හැඳුනුම්පත් අංකය, දුරකථන අංකය සහ ලිපිනය ගිණුම් සත්‍යාපනය සහ තේ එකතු කිරීමේ වාර්තා පවත්වාගෙන යාම සඳහා පමණක් භාවිතා කරයි.\n\n'
                      '• ඔබගේ අවසරයකින් තොරව ඔබගේ දත්ත තෙවන පාර්ශවයන් සමඟ බෙදා නොගනී.\n\n'
                      '• ඔබගේ මුරපදය ආරක්ෂිතව සංකේතනය කර ඇති අතර සාමාන්‍ය පෙළක් ලෙස ගබඩා නොකරයි.\n\n'
                      '• තේ එකතු කිරීමේ සහ ගෙවීම් වාර්තා ඔබගේ ආදායම ගණනය කිරීමට සහ වාර්තා සකස් කිරීමට පමණක් භාවිතා කරයි.\n\n'
                      '• පද්ධති සහාය අමතා ඔබගේ ගිණුම් දත්ත යාවත්කාලීන කිරීම හෝ ඉවත් කිරීම ඉල්ලා සිටිය හැක.\n\n'
                      'මෙම යෙදුම භාවිතා කිරීමෙන් ඔබ මෙම පෞද්ගලිකත්ව ප්‍රතිපත්තියට එකඟ වේ.'
                  : 'Tea Collection Management Platform respects your privacy and is committed to protecting your personal data.\n\n'
                      '• Your name, NIC, phone number, and address are collected only for account verification and collection record-keeping.\n\n'
                      '• Your data is not shared with third parties without your consent.\n\n'
                      '• Your password is securely encrypted and never stored in plain text.\n\n'
                      '• Collection and payment records are used solely to calculate your earnings and generate reports.\n\n'
                      '• You can request account data updates or removal by contacting system support.\n\n'
                      'By using this app, you agree to this privacy policy.',
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: ProfileScreen.textMuted,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              style: TextButton.styleFrom(
                foregroundColor: ProfileScreen.primaryGreen,
              ),
              child: Text(
                sinhala ? 'වසන්න' : 'Close',
                style: const TextStyle(
                  color: ProfileScreen.primaryGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> _showLogoutDialog(BuildContext context) async {
    final bool sinhala = isSinhala;

    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: Text(
            sinhala ? 'ඉවත් වන්න' : 'Logout',
            style: const TextStyle(
              color: ProfileScreen.textDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            sinhala
                ? 'ඔබගේ ගිණුමෙන් ඉවත් වීමට අවශ්‍ය බව විශ්වාසද?'
                : 'Are you sure you want to sign out from your account?',
            style: const TextStyle(color: ProfileScreen.textMuted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                sinhala ? 'අවලංගු කරන්න' : 'Cancel',
                style: const TextStyle(
                  color: ProfileScreen.primaryGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(sinhala ? 'ඉවත් වන්න' : 'Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true && context.mounted) {
      await StorageService.clearSession();

      ProfileImageNotifier.instance.clearMemory();

      if (!context.mounted) return;

      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileScreen.pageBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: RefreshIndicator(
                color: ProfileScreen.primaryGreen,
                onRefresh: _loadFarmerData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProfileHeader(),
                      const SizedBox(height: 20),
                      Text(
                        isSinhala ? 'පෞද්ගලික තොරතුරු' : 'Personal Information',
                        style: const TextStyle(
                          color: ProfileScreen.textDark,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildPersonalInformation(),
                      const SizedBox(height: 6),
                      Text(
                        isSinhala
                            ? 'නම හෝ දුරකථන අංකය වෙනස් කිරීමට ඔබගේ එකතුකරු හෝ පද්ධති සහාය අමතන්න.'
                            : 'To change your name or phone number, please contact your collector or system support.',
                        style: const TextStyle(
                          color: ProfileScreen.textMuted,
                          fontSize: 8.5,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isSinhala
                            ? 'එකතු කිරීමේ පැවරීම'
                            : 'Collection Assignment',
                        style: const TextStyle(
                          color: ProfileScreen.textDark,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildCollectionAssignment(),
                      if (_profileLoadFailed) ...[
                        const SizedBox(height: 8),
                        _buildAssignmentWarning(),
                      ],
                      const SizedBox(height: 16),
                      Text(
                        isSinhala ? 'ගිණුම සහ සැකසුම්' : 'Account & Settings',
                        style: const TextStyle(
                          color: ProfileScreen.textDark,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildSettingsCard(context),
                      const SizedBox(height: 14),
                      _buildLogoutCard(context),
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

  // ============================================================
  // TOP BAR
  // ============================================================

  Widget _buildTopBar() {
    return Container(
      height: 54,
      width: double.infinity,
      color: ProfileScreen.primaryGreen,
      child: Row(
        children: [
          const SizedBox(width: 48),
          Expanded(
            child: Text(
              isSinhala ? 'පැතිකඩ' : 'Profile',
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

  // ============================================================
  // PROFILE HEADER
  // ============================================================

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ProfileScreen.borderColor),
      ),
      child: Row(
        children: [
          ValueListenableBuilder<String?>(
            valueListenable: ProfileImageNotifier.instance,
            builder: (context, imagePath, child) {
              final hasImage = imagePath != null && imagePath.isNotEmpty;

              return GestureDetector(
                onTap: _showImageSourceSheet,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: ProfileScreen.lightGreen,
                        shape: BoxShape.circle,
                        image: hasImage
                            ? DecorationImage(
                                image: FileImage(File(imagePath)),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: !hasImage
                          ? const Icon(
                              Icons.person_rounded,
                              color: ProfileScreen.primaryGreen,
                              size: 42,
                            )
                          : null,
                    ),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: ProfileScreen.primaryGreen,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isLoading ? '...' : _userName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: ProfileScreen.textDark,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  isSinhala ? 'ගොවියා' : 'Farmer',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: ProfileScreen.textMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isLoading
                      ? (isSinhala ? 'ගොවි ID: ...' : 'Farmer ID: ...')
                      : (isSinhala
                          ? 'ගොවි ID: $_farmerId'
                          : 'Farmer ID: $_farmerId'),
                  style: const TextStyle(
                    fontSize: 9,
                    color: Color(0xff8A96A5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PERSONAL INFORMATION
  // ============================================================

  Widget _buildPersonalInformation() {
    final String addressText = _isLoading
        ? '...'
        : (_address.trim().isEmpty
            ? (isSinhala ? 'ලබා දී නැත' : 'Not Provided')
            : _address);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: ProfileScreen.borderColor),
      ),
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.badge_outlined,
            label: isSinhala ? 'ගොවි ID' : 'Farmer ID',
            value: _isLoading ? '...' : _farmerId,
          ),
          _InfoRow(
            icon: Icons.credit_card_outlined,
            label: isSinhala ? 'ජා.හැ.අංකය' : 'NIC',
            value: _isLoading ? '...' : _nicNumber,
          ),
          _InfoRow(
            icon: Icons.phone_outlined,
            label: isSinhala ? 'දුරකථන අංකය' : 'Phone Number',
            value: _isLoading ? '...' : _phoneNumber,
          ),
          _InfoRow(
            icon: Icons.location_on_outlined,
            label: isSinhala ? 'ලිපිනය / දිස්ත්‍රික්කය' : 'Address / District',
            value: addressText,
            showDivider: false,
            isSaving: _isSavingAddress,
            onEdit: _isSavingAddress ? null : _editAddress,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // COLLECTION ASSIGNMENT
  // ============================================================

  Widget _buildCollectionAssignment() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: ProfileScreen.borderColor),
      ),
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.route_rounded,
            label: isSinhala ? 'එකතු කිරීමේ මාර්ගය' : 'Collection Route',
            value: _isLoading
                ? '...'
                : (_routeName == 'Not Assigned'
                    ? (isSinhala ? 'පවරා නැත' : 'Not Assigned')
                    : _routeName),
          ),
          _InfoRow(
            icon: Icons.person_pin_rounded,
            label: isSinhala ? 'පවරා ඇති එකතුකරු' : 'Assigned Collector',
            value: _isLoading
                ? '...'
                : (_collectorName == 'Not Assigned'
                    ? (isSinhala ? 'පවරා නැත' : 'Not Assigned')
                    : _collectorName),
          ),
          _InfoRow(
            icon: Icons.badge_outlined,
            label: isSinhala ? 'එකතුකරුගේ ID' : 'Collector ID',
            value: _isLoading ? '...' : _collectorId,
          ),
          _InfoRow(
            icon: Icons.phone_outlined,
            label:
                isSinhala ? 'එකතුකරුගේ සම්බන්ධතා අංකය' : 'Collector Contact',
            value: _isLoading ? '...' : _collectorPhone,
            showDivider: false,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ASSIGNMENT WARNING
  // ============================================================

  Widget _buildAssignmentWarning() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xffFFF8E7),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xffF4D99C)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: Color(0xffB76E00),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isSinhala
                  ? 'එකතු කිරීමේ පැවරීම යාවත්කාලීන කළ නොහැක. කරුණාකර ඔබගේ සම්බන්ධතාවය පරීක්ෂා කර මෙම පිටුව නැවත විවෘත කරන්න.'
                  : 'Could not refresh the collection assignment. Please check your connection and reopen this page.',
              style: const TextStyle(
                fontSize: 9,
                color: Color(0xff8A5A00),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SETTINGS CARD
  // ============================================================

  Widget _buildSettingsCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: ProfileScreen.borderColor),
      ),
      child: Column(
        children: [
          _LanguageTile(
            isSinhala: isSinhala,
            languageSelector: _buildLanguageSelector(),
          ),
          const Divider(height: 1, color: ProfileScreen.borderColor),
          _SettingsTile(
            icon: Icons.shield_outlined,
            title: isSinhala ? 'පෞද්ගලිකත්ව ප්‍රතිපත්තිය' : 'Privacy Policy',
            subtitle: isSinhala
                ? 'අපගේ පෞද්ගලිකත්ව ප්‍රතිපත්තිය බලන්න'
                : 'View our privacy policy',
            onTap: () => _showPrivacyPolicy(context),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // LOGOUT CARD
  // ============================================================

  Widget _buildLogoutCard(BuildContext context) {
    return InkWell(
      onTap: () => _showLogoutDialog(context),
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xffFFF3F2),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: const Color(0xffFECACA)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.logout_rounded,
              size: 18,
              color: Color(0xffD92D20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isSinhala ? 'ඉවත් වන්න' : 'Logout',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xffD92D20),
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: Color(0xffD92D20),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// ADDRESS DIALOG
// ============================================================

class _AddressDialog extends StatefulWidget {
  const _AddressDialog({
    required this.initialValue,
    required this.isSinhala,
  });

  final String initialValue;
  final bool isSinhala;

  @override
  State<_AddressDialog> createState() => _AddressDialogState();
}

class _AddressDialogState extends State<_AddressDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();

    if (value.isEmpty) {
      setState(() {
        _error = widget.isSinhala
            ? 'කරුණාකර ලිපිනය ඇතුළත් කරන්න.'
            : 'Please enter your address.';
      });
      return;
    }

    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    final sinhala = widget.isSinhala;

    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      title: Text(
        sinhala ? 'ලිපිනය වෙනස් කරන්න' : 'Edit Address',
        style: const TextStyle(
          color: ProfileScreen.textDark,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: 3,
        minLines: 2,
        keyboardType: TextInputType.streetAddress,
        cursorColor: ProfileScreen.primaryGreen,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: ProfileScreen.textDark,
        ),
        decoration: InputDecoration(
          labelText: sinhala ? 'ලිපිනය / දිස්ත්‍රික්කය' : 'Address / District',
          labelStyle: const TextStyle(
            fontSize: 12,
            color: ProfileScreen.textMuted,
          ),
          floatingLabelStyle: const TextStyle(
            fontSize: 12,
            color: ProfileScreen.primaryGreen,
          ),
          errorText: _error,
          filled: true,
          fillColor: ProfileScreen.lightGreen,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(
              color: ProfileScreen.primaryGreen,
              width: 1.2,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.red),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.red, width: 1.2),
          ),
        ),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            sinhala ? 'අවලංගු කරන්න' : 'Cancel',
            style: const TextStyle(
              color: ProfileScreen.primaryGreen,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: ProfileScreen.primaryGreen,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(sinhala ? 'සුරකින්න' : 'Save'),
        ),
      ],
    );
  }
}

// ============================================================
// LANGUAGE TILE
// ============================================================

class _LanguageTile extends StatelessWidget {
  final bool isSinhala;
  final Widget languageSelector;

  const _LanguageTile({
    required this.isSinhala,
    required this.languageSelector,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: ProfileScreen.lightGreen,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.language_rounded,
              size: 18,
              color: ProfileScreen.primaryGreen,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isSinhala ? 'භාෂාව' : 'Language',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: ProfileScreen.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isSinhala
                      ? 'යෙදුමේ භාෂාව වෙනස් කරන්න'
                      : 'Change app language',
                  style: const TextStyle(
                    fontSize: 8.5,
                    color: ProfileScreen.textMuted,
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

// ============================================================
// INFO ROW (used for both Personal Info and Collection Assignment)
// ============================================================

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;
  final VoidCallback? onEdit;
  final bool isSaving;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.showDivider = true,
    this.onEdit,
    this.isSaving = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool editable = onEdit != null || isSaving;

    final row = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(
                bottom: BorderSide(color: ProfileScreen.borderColor),
              )
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: ProfileScreen.lightGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 15,
              color: ProfileScreen.primaryGreen,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 8.5,
                    color: ProfileScreen.textMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: ProfileScreen.textDark,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          if (isSaving)
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: ProfileScreen.primaryGreen,
              ),
            )
          else if (editable)
            const Icon(
              Icons.edit_outlined,
              size: 16,
              color: ProfileScreen.primaryGreen,
            ),
        ],
      ),
    );

    if (onEdit == null) return row;

    return InkWell(
      onTap: onEdit,
      child: row,
    );
  }
}

// ============================================================
// SETTINGS TILE
// ============================================================

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: ProfileScreen.primaryGreen,
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: ProfileScreen.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 8.5,
                      color: ProfileScreen.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: Color(0xff98A2B3),
            ),
          ],
        ),
      ),
    );
  }
}