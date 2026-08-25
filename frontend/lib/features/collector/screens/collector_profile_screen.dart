import 'package:flutter/material.dart';

class CollectorProfileScreen extends StatelessWidget {
  const CollectorProfileScreen({super.key});

  static const Color primaryGreen = Color(0xFF0B6B2D);
  static const Color pageBg = Color(0xFFF7F9F7);
  static const Color textDark = Color(0xFF252B28);
  static const Color textGrey = Color(0xFF667085);
  static const Color borderColor = Color(0xFFE7ECE8);
  static const Color lightGreen = Color(0xFFEEF7F0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  14,
                  16,
                  14,
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProfileHeader(),

                    const SizedBox(height: 22),

                    const Text(
                      'Personal Information',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: textDark,
                      ),
                    ),

                    const SizedBox(height: 8),

                    _buildPersonalInformationCard(),

                    const SizedBox(height: 16),

                    _buildChangePasswordButton(),

                    const SizedBox(height: 10),

                    _buildLogoutButton(),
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
      height: 54,
      width: double.infinity,
      color: Colors.white,
      alignment: Alignment.center,
      child: const Text(
        'Profile',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: textDark,
        ),
      ),
    );
  }

  // =========================================================
  // PROFILE HEADER
  // =========================================================

  Widget _buildProfileHeader() {
    return Row(
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: const BoxDecoration(
            color: Color(0xFFDDEFE2),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.person_rounded,
            size: 42,
            color: primaryGreen,
          ),
        ),

        const SizedBox(width: 14),

        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'S. Perera',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                ),
              ),

              SizedBox(height: 4),

              Text(
                'Collector',
                style: TextStyle(
                  fontSize: 10.5,
                  color: textGrey,
                ),
              ),

              SizedBox(height: 4),

              Text(
                'Collector ID: COL00125',
                style: TextStyle(
                  fontSize: 9,
                  color: Color(0xFF98A2B3),
                ),
              ),
            ],
          ),
        ),
      ],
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
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: const Column(
        children: [
          _ProfileRow(
            label: 'NIC',
            value: '198765432V',
          ),

          _ProfileRow(
            label: 'Phone Number',
            value: '077 123 4567',
          ),

          _ProfileRow(
            label: 'Address',
            value: 'Bogawantalawa, Nuwara Eliya',
          ),

          _ProfileRow(
            label: 'Collection Center',
            value: 'Green Valley Collection Center',
            showDivider: false,
          ),
        ],
      ),
    );
  }

  // =========================================================
  // CHANGE PASSWORD
  // =========================================================

  Widget _buildChangePasswordButton() {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: OutlinedButton.icon(
        onPressed: () {
          // Add navigation later
        },
        icon: const Icon(
          Icons.lock_outline_rounded,
          size: 16,
        ),
        label: const Text(
          'Change Password',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryGreen,
          side: const BorderSide(
            color: primaryGreen,
            width: 1,
          ),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // LOGOUT
  // =========================================================

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: TextButton.icon(
        onPressed: () {
          // Add logout logic later
        },
        icon: const Icon(
          Icons.logout_rounded,
          size: 16,
        ),
        label: const Text(
          'Logout',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFFD92D20),
          backgroundColor: const Color(0xFFFFF5F4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
        ),
      ),
    );
  }
}

// =========================================================
// PROFILE INFORMATION ROW
// =========================================================

class _ProfileRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showDivider;

  const _ProfileRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 11,
      ),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(
                bottom: BorderSide(
                  color: Color(0xFFE7ECE8),
                ),
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 8.5,
              color: Color(0xFF667085),
            ),
          ),

          const SizedBox(height: 3),

          Text(
            value,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF252B28),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}