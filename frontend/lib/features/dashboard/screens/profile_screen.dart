import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../auth/screens/personal_info_screen.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/profile_image_notifier.dart';
import 'notification_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.currentIndex = 3,
    this.onBottomNavTap,
  });

  final int currentIndex;
  final ValueChanged<int>? onBottomNavTap;

  // =========================================================
  // COLORS
  // =========================================================

  static const Color primaryGreen = Color(0xff0B6B2D);
  static const Color darkGreen = Color(0xff084F23);
  static const Color pageBackground = Color(0xffF8FAF8);
  static const Color textDark = Color(0xff1D2939);
  static const Color textMuted = Color(0xff667085);
  static const Color lightGreen = Color(0xffEEF8F1);
  static const Color borderColor = Color(0xffE6EAE7);

  @override
  State<ProfileScreen> createState() =>
      _ProfileScreenState();
}

class _ProfileScreenState
    extends State<ProfileScreen> {
  // =========================================================
  // FARMER DATA
  // =========================================================

  String _userName = 'Farmer';
  String _farmerId = '---';
  String _nicNumber = '---';
  String _phoneNumber = '---';

  // =========================================================
  // COLLECTION ASSIGNMENT
  // =========================================================

  String _routeName = 'Not Assigned';
  String _collectionCenter = 'Not Assigned';
  String _collectorName = 'Not Assigned';
  String _collectorId = '---';
  String _collectorPhone = '---';

  bool _isLoading = true;
  bool _profileLoadFailed = false;

  // Android emulator -> backend running on this PC
  static const String _baseUrl =
      'http://localhost:5000';

  // =========================================================
  // INIT
  // =========================================================

  @override
  void initState() {
    super.initState();

    _loadFarmerData();

    if (!ProfileImageNotifier.instance.hasLoaded) {
      ProfileImageNotifier.instance.load();
    }
  }

  // =========================================================
  // BACKEND DATA
  // =========================================================

  Future<void> _loadFarmerData() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _profileLoadFailed = false;
      });
    }

    try {
      final token =
          await StorageService.getToken();

      if (token == null || token.isEmpty) {
        await _loadCachedFarmerData();
        return;
      }

      final response = await http.get(
        Uri.parse(
          '$_baseUrl/api/farmers/profile',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true &&
          data['profile'] != null) {
        final profile =
            Map<String, dynamic>.from(
          data['profile'],
        );

        await StorageService.updateFarmer(
          profile,
        );

        if (!mounted) return;

        setState(() {
          _userName =
              profile['full_name']
                      ?.toString() ??
                  'Farmer';

          _farmerId =
              profile['farmer_id']
                      ?.toString() ??
                  '---';

          _nicNumber =
              profile['nic_number']
                      ?.toString() ??
                  '---';

          _phoneNumber =
              profile['phone_number']
                      ?.toString() ??
                  '---';

          _routeName =
              profile['route_name']
                      ?.toString() ??
                  'Not Assigned';

          _collectionCenter =
              profile['collection_center']
                      ?.toString() ??
                  'Not Assigned';

          _collectorName =
              profile['collector_name']
                      ?.toString() ??
                  'Not Assigned';

          _collectorId =
              profile['collector_id']
                      ?.toString() ??
                  '---';

          _collectorPhone =
              profile['collector_phone']
                      ?.toString() ??
                  '---';

          _isLoading = false;
          _profileLoadFailed = false;
        });

        return;
      }

      await _loadCachedFarmerData(
        failed: true,
      );
    } catch (error) {
      debugPrint(
        'Profile load error: $error',
      );

      await _loadCachedFarmerData(
        failed: true,
      );
    }
  }

  // =========================================================
  // CACHED FARMER DATA
  // =========================================================

  Future<void> _loadCachedFarmerData({
    bool failed = false,
  }) async {
    final farmer =
        await StorageService.getFarmer();

    if (!mounted) return;

    setState(() {
      _userName =
          farmer?['full_name']
                  ?.toString() ??
              'Farmer';

      _farmerId =
          farmer?['farmer_id']
                  ?.toString() ??
              '---';

      _nicNumber =
          farmer?['nic_number']
                  ?.toString() ??
              '---';

      _phoneNumber =
          farmer?['phone_number']
                  ?.toString() ??
              '---';

      _routeName =
          farmer?['route_name']
                  ?.toString() ??
              'Not Assigned';

      _collectionCenter =
          farmer?['collection_center']
                  ?.toString() ??
              'Not Assigned';

      _collectorName =
          farmer?['collector_name']
                  ?.toString() ??
              'Not Assigned';

      _collectorId =
          farmer?['collector_id']
                  ?.toString() ??
              '---';

      _collectorPhone =
          farmer?['collector_phone']
                  ?.toString() ??
              '---';

      _isLoading = false;
      _profileLoadFailed = failed;
    });
  }

  // =========================================================
  // PERSONAL INFORMATION
  // =========================================================

  Future<void> _openPersonalInfo(
    BuildContext context,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const PersonalInfoScreen(),
      ),
    );

    _loadFarmerData();
  }

  // =========================================================
  // LANGUAGE
  // =========================================================

  Future<void> _showLanguageSelector(
    BuildContext context,
  ) async {
    final selected =
        await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape:
          const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: [
              const Padding(
                padding:
                    EdgeInsets.all(18),
                child: Text(
                  'Select Language',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight:
                        FontWeight.w800,
                    color:
                        ProfileScreen
                            .textDark,
                  ),
                ),
              ),

              ListTile(
                leading: const Icon(
                  Icons.language_rounded,
                  color:
                      ProfileScreen
                          .primaryGreen,
                ),
                title: const Text(
                  'English',
                  style: TextStyle(
                    color:
                        ProfileScreen
                            .textDark,
                  ),
                ),
                trailing: const Icon(
                  Icons.check_circle,
                  color:
                      ProfileScreen
                          .primaryGreen,
                ),
                onTap: () {
                  Navigator.pop(
                    bottomSheetContext,
                    'English',
                  );
                },
              ),

              ListTile(
                leading: const Icon(
                  Icons.language_rounded,
                  color:
                      ProfileScreen
                          .primaryGreen,
                ),
                title: const Text(
                  'සිංහල (Sinhala)',
                  style: TextStyle(
                    color:
                        ProfileScreen
                            .textDark,
                  ),
                ),
                onTap: () {
                  Navigator.pop(
                    bottomSheetContext,
                    'Sinhala',
                  );
                },
              ),

              const SizedBox(
                height: 12,
              ),
            ],
          ),
        );
      },
    );

    if (selected != null &&
        context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Language set to $selected',
          ),
          backgroundColor:
              ProfileScreen.primaryGreen,
        ),
      );
    }
  }

  // =========================================================
  // PRIVACY POLICY
  // =========================================================

  Future<void> _showPrivacyPolicy(
    BuildContext context,
  ) async {
    showDialog(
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
          title: const Text(
            'Privacy Policy',
            style: TextStyle(
              color:
                  ProfileScreen.textDark,
              fontWeight:
                  FontWeight.w700,
            ),
          ),
          content:
              const SingleChildScrollView(
            child: Text(
              'Tea Collection Management Platform respects your privacy and is '
              'committed to protecting your personal data.\n\n'
              '• Your name, NIC, phone number, and address are collected only '
              'for account verification and collection record-keeping.\n\n'
              '• Your data is not shared with third parties without your consent.\n\n'
              '• Your password is securely encrypted and never stored in plain text.\n\n'
              '• Collection and payment records are used solely to calculate your '
              'earnings and generate reports.\n\n'
              '• You can request account data updates or removal by contacting '
              'system support.\n\n'
              'By using this app, you agree to this privacy policy.',
              style: TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color:
                    ProfileScreen.textMuted,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                );
              },
              style:
                  TextButton.styleFrom(
                foregroundColor:
                    ProfileScreen
                        .primaryGreen,
              ),
              child: const Text(
                'Close',
                style: TextStyle(
                  color:
                      ProfileScreen
                          .primaryGreen,
                  fontWeight:
                      FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // =========================================================
  // LOGOUT
  // =========================================================

  Future<void> _showLogoutDialog(
    BuildContext context,
  ) async {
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
          title: const Text(
            'Logout',
            style: TextStyle(
              color:
                  ProfileScreen.textDark,
              fontWeight:
                  FontWeight.w700,
            ),
          ),
          content: const Text(
            'Are you sure you want to sign out from your account?',
            style: TextStyle(
              color:
                  ProfileScreen.textMuted,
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
                  TextButton.styleFrom(
                foregroundColor:
                    ProfileScreen
                        .primaryGreen,
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color:
                      ProfileScreen
                          .primaryGreen,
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
                    Colors.red,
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
              child:
                  const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true &&
        context.mounted) {
      await StorageService
          .clearSession();

      ProfileImageNotifier.instance
          .clearMemory();

      if (!context.mounted) return;

      Navigator.of(context).popUntil(
        (route) => route.isFirst,
      );
    }
  }

  // =========================================================
  // MAIN UI
  // =========================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          ProfileScreen.pageBackground,

      body: SafeArea(
        child: Column(
          children: [
            // =================================================
            // GREEN PROFILE HEADER
            // =================================================

            _buildTopBar(),

            Expanded(
              child: RefreshIndicator(
                color:
                    ProfileScreen.primaryGreen,

                onRefresh:
                    _loadFarmerData,

                child:
                    SingleChildScrollView(
                  physics:
                      const AlwaysScrollableScrollPhysics(
                    parent:
                        BouncingScrollPhysics(),
                  ),

                  padding:
                      const EdgeInsets.fromLTRB(
                    14,
                    6,
                    14,
                    24,
                  ),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [
                      // =======================================
                      // PROFILE HEADER
                      // =======================================

                      _buildProfileHeader(),

                      const SizedBox(
                        height: 20,
                      ),

                      // =======================================
                      // PERSONAL INFORMATION
                      // =======================================

                      const Text(
                        'Personal Information',
                        style: TextStyle(
                          color:
                              ProfileScreen
                                  .textDark,
                          fontSize: 11,
                          fontWeight:
                              FontWeight.w700,
                        ),
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      _buildPersonalInformation(),

                      const SizedBox(
                        height: 16,
                      ),

                      // =======================================
                      // COLLECTION ASSIGNMENT
                      // =======================================

                      const Text(
                        'Collection Assignment',
                        style: TextStyle(
                          color:
                              ProfileScreen
                                  .textDark,
                          fontSize: 11,
                          fontWeight:
                              FontWeight.w700,
                        ),
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      _buildCollectionAssignment(),

                      if (_profileLoadFailed) ...[
                        const SizedBox(
                          height: 8,
                        ),
                        _buildAssignmentWarning(),
                      ],

                      const SizedBox(
                        height: 16,
                      ),

                      // =======================================
                      // ACCOUNT SETTINGS
                      // =======================================

                      const Text(
                        'Account & Settings',
                        style: TextStyle(
                          color:
                              ProfileScreen
                                  .textDark,
                          fontSize: 11,
                          fontWeight:
                              FontWeight.w700,
                        ),
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      _buildSettingsCard(
                        context,
                      ),

                      const SizedBox(
                        height: 14,
                      ),

                      // =======================================
                      // LOGOUT
                      // =======================================

                      _buildLogoutCard(
                        context,
                      ),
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
  // TOP BAR
  // GREEN - SAME LOGIN SCREEN GREEN
  // =========================================================

  Widget _buildTopBar() {
    return Container(
      height: 54,
      width: double.infinity,

      color: ProfileScreen.primaryGreen,

      child: const Row(
        children: [
          // Left spacing
          SizedBox(width: 48),

          Expanded(
            child: Text(
              'Profile',

              textAlign:
                  TextAlign.center,

              style: TextStyle(
                fontSize: 15,
                fontWeight:
                    FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),

          // Right spacing
          SizedBox(width: 48),
        ],
      ),
    );
  }

  // =========================================================
  // PROFILE HEADER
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
          color:
              ProfileScreen.borderColor,
        ),
      ),

      child: Row(
        children: [
          ValueListenableBuilder<String?>(
            valueListenable:
                ProfileImageNotifier
                    .instance,

            builder: (
              context,
              imagePath,
              child,
            ) {
              return Container(
                width: 68,
                height: 68,

                decoration:
                    BoxDecoration(
                  color:
                      ProfileScreen
                          .lightGreen,

                  shape: BoxShape.circle,

                  image: imagePath != null &&
                          imagePath.isNotEmpty
                      ? DecorationImage(
                          image: FileImage(
                            File(imagePath),
                          ),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),

                child: imagePath == null ||
                        imagePath.isEmpty
                    ? const Icon(
                        Icons
                            .person_rounded,
                        color:
                            ProfileScreen
                                .primaryGreen,
                        size: 42,
                      )
                    : null,
              );
            },
          ),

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
                      : _userName,

                  style:
                      const TextStyle(
                    fontSize: 15,
                    fontWeight:
                        FontWeight.w700,
                    color:
                        ProfileScreen
                            .textDark,
                  ),
                ),

                const SizedBox(
                  height: 5,
                ),

                const Text(
                  'Farmer',

                  style: TextStyle(
                    fontSize: 10.5,
                    color:
                        ProfileScreen
                            .textMuted,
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
  // PERSONAL INFORMATION
  // =========================================================

  Widget _buildPersonalInformation() {
    return Container(
      width: double.infinity,

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(9),

        border: Border.all(
          color:
              ProfileScreen.borderColor,
        ),
      ),

      child: Column(
        children: [
          _InfoRow(
            label: 'Farmer ID',
            value: _isLoading
                ? '...'
                : _farmerId,
          ),

          _InfoRow(
            label: 'NIC',
            value: _isLoading
                ? '...'
                : _nicNumber,
          ),

          _InfoRow(
            label: 'Phone Number',
            value: _isLoading
                ? '...'
                : _phoneNumber,
            showDivider: false,
          ),
        ],
      ),
    );
  }

  // =========================================================
  // COLLECTION ASSIGNMENT
  // =========================================================

  Widget _buildCollectionAssignment() {
    return Container(
      width: double.infinity,

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(9),

        border: Border.all(
          color:
              ProfileScreen.borderColor,
        ),
      ),

      child: Column(
        children: [
          _AssignmentRow(
            icon: Icons.route_rounded,
            label: 'Collection Route',
            value: _isLoading
                ? '...'
                : _routeName,
          ),

          _AssignmentRow(
            icon: Icons
                .store_mall_directory_outlined,
            label: 'Collection Center',
            value: _isLoading
                ? '...'
                : _collectionCenter,
          ),

          _AssignmentRow(
            icon:
                Icons.person_pin_rounded,
            label: 'Assigned Collector',
            value: _isLoading
                ? '...'
                : _collectorName,
          ),

          _AssignmentRow(
            icon: Icons.badge_outlined,
            label: 'Collector ID',
            value: _isLoading
                ? '...'
                : _collectorId,
          ),

          _AssignmentRow(
            icon: Icons.phone_outlined,
            label: 'Collector Contact',
            value: _isLoading
                ? '...'
                : _collectorPhone,
            showDivider: false,
          ),
        ],
      ),
    );
  }

  // =========================================================
  // ASSIGNMENT WARNING
  // =========================================================

  Widget _buildAssignmentWarning() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),

      decoration: BoxDecoration(
        color:
            const Color(0xffFFF8E7),

        borderRadius:
            BorderRadius.circular(9),

        border: Border.all(
          color:
              const Color(0xffF4D99C),
        ),
      ),

      child: const Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 16,
            color:
                Color(0xffB76E00),
          ),

          SizedBox(width: 8),

          Expanded(
            child: Text(
              'Could not refresh the collection assignment. Please check your connection and reopen this page.',
              style: TextStyle(
                fontSize: 9,
                color:
                    Color(0xff8A5A00),
                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // SETTINGS CARD
  // =========================================================

  Widget _buildSettingsCard(
    BuildContext context,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(9),

        border: Border.all(
          color:
              ProfileScreen.borderColor,
        ),
      ),

      child: Column(
        children: [
          // PERSONAL INFORMATION
          _SettingsTile(
            icon:
                Icons.person_outline_rounded,

            title:
                'Personal Information',

            subtitle:
                'View and update your personal details',

            onTap: () =>
                _openPersonalInfo(
              context,
            ),
          ),

          const Divider(
            height: 1,
            color:
                ProfileScreen.borderColor,
          ),

          // LANGUAGE
          _SettingsTile(
            icon:
                Icons.language_rounded,

            title: 'Language',

            subtitle:
                'Change app language',

            trailingText: 'English',

            onTap: () =>
                _showLanguageSelector(
              context,
            ),
          ),

          const Divider(
            height: 1,
            color:
                ProfileScreen.borderColor,
          ),

          // NOTIFICATIONS
          _SettingsTile(
            icon: Icons
                .notifications_none_rounded,

            title: 'Notifications',

            subtitle:
                'View notifications from admin',

            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const NotificationScreen(),
                ),
              );
            },
          ),

          const Divider(
            height: 1,
            color:
                ProfileScreen.borderColor,
          ),

          // PRIVACY
          _SettingsTile(
            icon:
                Icons.shield_outlined,

            title:
                'Privacy Policy',

            subtitle:
                'View our privacy policy',

            onTap: () =>
                _showPrivacyPolicy(
              context,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // LOGOUT CARD
  // =========================================================

  Widget _buildLogoutCard(
    BuildContext context,
  ) {
    return InkWell(
      onTap: () =>
          _showLogoutDialog(context),

      borderRadius:
          BorderRadius.circular(9),

      child: Container(
        width: double.infinity,

        padding:
            const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),

        decoration: BoxDecoration(
          color:
              const Color(0xffFFF3F2),

          borderRadius:
              BorderRadius.circular(9),

          border: Border.all(
            color:
                const Color(0xffFECACA),
          ),
        ),

        child: const Row(
          children: [
            Icon(
              Icons.logout_rounded,
              size: 18,
              color:
                  Color(0xffD92D20),
            ),

            SizedBox(
              width: 10,
            ),

            Expanded(
              child: Text(
                'Logout',

                style: TextStyle(
                  fontSize: 11,
                  fontWeight:
                      FontWeight.w700,
                  color:
                      Color(0xffD92D20),
                ),
              ),
            ),

            Icon(
              Icons
                  .chevron_right_rounded,
              size: 18,
              color:
                  Color(0xffD92D20),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// INFO ROW
// ============================================================

class _InfoRow
    extends StatelessWidget {
  final String label;
  final String value;
  final bool showDivider;

  const _InfoRow({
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
        vertical: 9,
      ),

      decoration: BoxDecoration(
        border: showDivider
            ? const Border(
                bottom: BorderSide(
                  color:
                      ProfileScreen
                          .borderColor,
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

            style: const TextStyle(
              fontSize: 8.5,
              color:
                  ProfileScreen.textMuted,
            ),
          ),

          const SizedBox(
            height: 3,
          ),

          Text(
            value,

            style: const TextStyle(
              fontSize: 10.5,
              fontWeight:
                  FontWeight.w700,
              color:
                  ProfileScreen.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// ASSIGNMENT ROW
// ============================================================

class _AssignmentRow
    extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;

  const _AssignmentRow({
    required this.icon,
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
        vertical: 10,
      ),

      decoration: BoxDecoration(
        border: showDivider
            ? const Border(
                bottom: BorderSide(
                  color:
                      ProfileScreen
                          .borderColor,
                ),
              )
            : null,
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Container(
            width: 30,
            height: 30,

            decoration:
                BoxDecoration(
              color:
                  ProfileScreen
                      .lightGreen,

              borderRadius:
                  BorderRadius.circular(
                8,
              ),
            ),

            child: Icon(
              icon,
              size: 15,
              color:
                  ProfileScreen
                      .primaryGreen,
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
                Text(
                  label,

                  style:
                      const TextStyle(
                    fontSize: 8.5,
                    color:
                        ProfileScreen
                            .textMuted,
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
                        ProfileScreen
                            .textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SETTINGS TILE
// ============================================================

class _SettingsTile
    extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailingText,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? trailingText;

  @override
  Widget build(
    BuildContext context,
  ) {
    return InkWell(
      onTap: onTap,

      child: Padding(
        padding:
            const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),

        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color:
                  ProfileScreen
                      .primaryGreen,
            ),

            const SizedBox(
              width: 11,
            ),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [
                  Text(
                    title,

                    style:
                        const TextStyle(
                      fontSize: 10.5,
                      fontWeight:
                          FontWeight.w700,
                      color:
                          ProfileScreen
                              .textDark,
                    ),
                  ),

                  const SizedBox(
                    height: 2,
                  ),

                  Text(
                    subtitle,

                    style:
                        const TextStyle(
                      fontSize: 8.5,
                      color:
                          ProfileScreen
                              .textMuted,
                    ),
                  ),
                ],
              ),
            ),

            if (trailingText != null) ...[
              Text(
                trailingText!,

                style:
                    const TextStyle(
                  fontSize: 9,
                  fontWeight:
                      FontWeight.w600,
                  color:
                      ProfileScreen
                          .primaryGreen,
                ),
              ),

              const SizedBox(
                width: 4,
              ),
            ],

            const Icon(
              Icons
                  .chevron_right_rounded,
              size: 18,
              color:
                  Color(0xff98A2B3),
            ),
          ],
        ),
      ),
    );
  }
}