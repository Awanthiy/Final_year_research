import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF005E2B);

    return Scaffold(
      backgroundColor: primaryGreen,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App Bar Header Title
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Text(
                'Profile',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // White Body Container
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24.0),
                    topRight: Radius.circular(24.0),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // User Info Row (Avatar + Details)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Avatar Stack with Edit Badge
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 42,
                                backgroundColor: const Color(0xFFD2EAD8),
                                child: Icon(
                                  Icons.person_rounded,
                                  size: 50,
                                  color: primaryGreen.withOpacity(0.8),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFFD0D5DD),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.edit_outlined,
                                    size: 14,
                                    color: Color(0xFF344054),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 16.0),

                          // Profile Information Column
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Kamal Perera', // Requested name update
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF101828),
                                ),
                              ),
                              const SizedBox(height: 4.0),
                              const Text(
                                'Farmer ID: FRM00125',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF667085),
                                ),
                              ),
                              const SizedBox(height: 2.0),
                              const Text(
                                'NIC: 199512345678',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF667085),
                                ),
                              ),
                              const SizedBox(height: 4.0),
                              Row(
                                children: const [
                                  Icon(
                                    Icons.phone_outlined,
                                    size: 13,
                                    color: Color(0xFF667085),
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    '+94 77 123 4567',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF667085),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24.0),

                      // Account Section
                      const _SectionHeader(title: 'Account'),
                      const SizedBox(height: 8.0),
                      _buildGroupedCard([
                        const _ProfileTile(
                          icon: Icons.person_outline_rounded,
                          title: 'Personal Information',
                        ),
                        const _ProfileTile(
                          icon: Icons.badge_outlined,
                          title: 'Assigned Collector',
                          trailingText: 'Nimal Silva',
                        ),
                        const _ProfileTile(
                          icon: Icons.map_outlined,
                          title: 'Tea Estate',
                          trailingText: 'Bogawantalawa Estate',
                        ),
                      ]),
                      const SizedBox(height: 24.0),

                      // Settings Section
                      const _SectionHeader(title: 'Settings'),
                      const SizedBox(height: 8.0),
                      _buildGroupedCard([
                        const _ProfileTile(
                          icon: Icons.language_outlined,
                          title: 'Language',
                          trailingText: 'English',
                        ),
                        const _ProfileTile(
                          icon: Icons.notifications_none_rounded,
                          title: 'Notifications',
                        ),
                        const _ProfileTile(
                          icon: Icons.shield_outlined,
                          title: 'Privacy Policy',
                        ),
                      ]),
                      const SizedBox(height: 24.0),

                      // Logout Button
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFF2F4F7)),
                        ),
                        child: ListTile(
                          onTap: () {},
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          leading: const Icon(
                            Icons.logout_rounded,
                            color: Color(0xFFD92D20),
                            size: 20,
                          ),
                          title: const Text(
                            'Logout',
                            style: TextStyle(
                              color: Color(0xFFD92D20),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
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

  // Groups menu options inside a single white card container with dividers
  Widget _buildGroupedCard(List<Widget> tiles) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEAECF0)),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: tiles.length,
        separatorBuilder: (context, index) => const Divider(
          color: Color(0xFFF2F4F7),
          height: 1,
        ),
        itemBuilder: (context, index) => tiles[index],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Color(0xFF101828),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailingText;
  final VoidCallback? onTap;

  const _ProfileTile({
    required this.icon,
    required this.title,
    this.trailingText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap ?? () {},
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16.0, vertical: 2.0),
      leading: Icon(
        icon,
        color: const Color(0xFF344054),
        size: 20,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: Color(0xFF101828),
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null) ...[
            Text(
              trailingText!,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF667085),
              ),
            ),
            const SizedBox(width: 8),
          ],
          const Icon(
            Icons.chevron_right_rounded,
            color: Color(0xFF98A2B3),
            size: 18,
          ),
        ],
      ),
    );
  }
}