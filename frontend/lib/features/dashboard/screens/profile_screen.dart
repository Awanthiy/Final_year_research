import 'package:flutter/material.dart';
import '../../auth/screens/personal_info_screen.dart';
import '../../../core/services/storage_service.dart';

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
  String _userName = 'Farmer';
  String _farmerId = '---';
  String _nicNumber = '---';
  String _phoneNumber = '---';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFarmerData();
  }

  Future<void> _loadFarmerData() async {
    final farmer = await StorageService.getFarmer();

    if (!mounted) return;

    setState(() {
      _userName = farmer?['full_name'] ?? 'Farmer';
      _farmerId = farmer?['farmer_id'] ?? '---';
      _nicNumber = farmer?['nic_number'] ?? '---';
      _phoneNumber = farmer?['phone_number'] ?? '---';
      _isLoading = false;
    });
  }

  Future<void> _openPersonalInfo(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PersonalInfoScreen(),
      ),
    );
    _loadFarmerData();
  }

  Future<void> _showLanguageSelector(BuildContext context) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(18),
                child: Text(
                  'Select Language',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: ProfileScreen.textDark,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.language_rounded, color: ProfileScreen.primaryGreen),
                title: const Text('English'),
                trailing: const Icon(Icons.check_circle, color: ProfileScreen.primaryGreen),
                onTap: () => Navigator.pop(bottomSheetContext, 'English'),
              ),
              ListTile(
                leading: const Icon(Icons.language_rounded, color: ProfileScreen.primaryGreen),
                title: const Text('සිංහල (Sinhala)'),
                onTap: () => Navigator.pop(bottomSheetContext, 'Sinhala'),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );

    if (selected != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Language set to $selected')),
      );
    }
  }

  Future<void> _showPrivacyPolicy(BuildContext context) async {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Privacy Policy'),
          content: const SingleChildScrollView(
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
              style: TextStyle(fontSize: 13.5, height: 1.5, color: ProfileScreen.textMuted),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close', style: TextStyle(color: ProfileScreen.primaryGreen)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showLogoutDialog(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text(
            'Are you sure you want to sign out from your account?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true && context.mounted) {
      await StorageService.clearSession();

      if (!context.mounted) return;

      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileScreen.pageBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context),
                    const SizedBox(height: 22),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Account & Settings',
                            style: TextStyle(
                              color: ProfileScreen.textDark,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildSettingsCard(context),
                          const SizedBox(height: 18),
                          _buildLogoutCard(context),
                          const SizedBox(height: 26),
                        ],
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

  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/home.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: ProfileScreen.primaryGreen,
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    ProfileScreen.darkGreen.withOpacity(0.88),
                    ProfileScreen.primaryGreen.withOpacity(0.70),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Profile',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Manage your account and\nview your details',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.20),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.35),
                        ),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isLoading ? '...' : _userName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _HeaderInfoRow(
                            icon: Icons.person_outline_rounded,
                            text: 'Farmer ID: ${_isLoading ? '...' : _farmerId}',
                          ),
                          const SizedBox(height: 5),
                          _HeaderInfoRow(
                            icon: Icons.badge_outlined,
                            text: 'NIC: ${_isLoading ? '...' : _nicNumber}',
                          ),
                          const SizedBox(height: 5),
                          _HeaderInfoRow(
                            icon: Icons.phone_outlined,
                            text: _isLoading ? '...' : _phoneNumber,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ProfileScreen.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          _SettingsTile(
            icon: Icons.person_outline_rounded,
            title: 'Personal Information',
            subtitle: 'View and update your personal details',
            onTap: () => _openPersonalInfo(context),
          ),
          const Divider(height: 1, color: ProfileScreen.borderColor),
          _SettingsTile(
            icon: Icons.language_rounded,
            title: 'Language',
            subtitle: 'Change app language',
            trailingText: 'English',
            onTap: () => _showLanguageSelector(context),
          ),
          const Divider(height: 1, color: ProfileScreen.borderColor),
          _SettingsTile(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            subtitle: 'Manage your notifications',
            onTap: () {
              // TODO: Open notifications settings.
            },
          ),
          const Divider(height: 1, color: ProfileScreen.borderColor),
          _SettingsTile(
            icon: Icons.shield_outlined,
            title: 'Privacy Policy',
            subtitle: 'View our privacy policy',
            onTap: () => _showPrivacyPolicy(context),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutCard(BuildContext context) {
    return InkWell(
      onTap: () => _showLogoutDialog(context),
      borderRadius: BorderRadius.circular(17),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 17,
          vertical: 16,
        ),
        decoration: BoxDecoration(
          color: const Color(0xffFFF3F2),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: const Color(0xffFECACA),
          ),
        ),
        child: const Row(
          children: [
            _DangerIcon(),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Logout',
                    style: TextStyle(
                      color: Color(0xffD92D20),
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Sign out from your account',
                    style: TextStyle(
                      color: ProfileScreen.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Color(0xffD92D20),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderInfoRow extends StatelessWidget {
  const _HeaderInfoRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: Colors.white70,
          size: 14,
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 17,
          vertical: 16,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: ProfileScreen.lightGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: ProfileScreen.primaryGreen,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: ProfileScreen.textDark,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: ProfileScreen.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: const TextStyle(
                  color: ProfileScreen.primaryGreen,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 7),
            ],
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xff98A2B3),
              size: 21,
            ),
          ],
        ),
      ),
    );
  }
}

class _DangerIcon extends StatelessWidget {
  const _DangerIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(
        Icons.logout_rounded,
        color: Color(0xffD92D20),
        size: 22,
      ),
    );
  }
} 