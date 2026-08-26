import 'package:flutter/material.dart';
import '../../../core/services/farmer_notifier.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const Color primaryGreen = Color(0xFF1E7A3F);
  static const Color darkGreen = Color(0xFF0C5E33);
  static const Color iconBg = Color(0xFFEBF5EE);
  static const Color pageBg = Color(0xFFF7F9F7);
  static const Color textDark = Color(0xFF18211D);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();

    // Load farmer data only once.
    // FarmerNotifier keeps Home/Profile/etc. synced automatically.
    if (!FarmerNotifier.instance.hasLoaded) {
      FarmerNotifier.instance.load();
    }
  }

  // =========================================================
  // GREETING
  // =========================================================

  String _greeting() {
    final hour = DateTime.now().hour;

    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeScreen.pageBg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            16,
            14,
            16,
            28,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              _buildHeader(),

              const SizedBox(height: 22),

              // BANNER
              _buildWelcomeBanner(),

              const SizedBox(height: 14),

              // TODAY COLLECTION
              _buildTodayCollection(),

              const SizedBox(height: 20),

              // THIS MONTH
              _buildThisMonthSection(),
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: HomeScreen.primaryGreen,
                ),
              ),

              const SizedBox(height: 4),

              // =====================================================
              // FARMER NAME FROM FARMER NOTIFIER
              // =====================================================

              ValueListenableBuilder<Map<String, dynamic>?>(
                valueListenable: FarmerNotifier.instance,
                builder: (context, farmer, child) {
                  final String farmerName =
                      farmer?['full_name']?.toString() ?? '';

                  return Text(
                    farmerName.isEmpty ? '...' : farmerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 20,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      color: HomeScreen.textDark,
                    ),
                  );
                },
              ),

              const SizedBox(height: 5),

              // =====================================================
              // FARMER ID FROM FARMER NOTIFIER
              // =====================================================

              ValueListenableBuilder<Map<String, dynamic>?>(
                valueListenable: FarmerNotifier.instance,
                builder: (context, farmer, child) {
                  final String farmerId =
                      farmer?['farmer_id']?.toString() ?? '';

                  return Text(
                    'Farmer ID: ${farmerId.isEmpty ? '...' : farmerId}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF667085),
                    ),
                  );
                },
              ),
            ],
          ),
        ),

        // =========================================================
        // NOTIFICATION
        // =========================================================

        IconButton(
          onPressed: () {
            // Connect notification navigation later.
          },
          splashRadius: 22,
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.notifications_none_rounded,
                size: 23,
                color: HomeScreen.textDark,
              ),

              Positioned(
                right: 1,
                top: 0,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE05252),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 4),

        // =========================================================
        // PROFILE
        // =========================================================

        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: HomeScreen.iconBg,
            shape: BoxShape.circle,
            border: Border.all(
              color: HomeScreen.primaryGreen.withOpacity(0.12),
            ),
          ),
          child: const Icon(
            Icons.person_rounded,
            size: 22,
            color: HomeScreen.darkGreen,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // WELCOME BANNER
  // =========================================================

  Widget _buildWelcomeBanner() {
    return Container(
      width: double.infinity,
      height: 122,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/home.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) {
              return Container(
                color: HomeScreen.darkGreen,
              );
            },
          ),

          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.black.withOpacity(0.55),
                  Colors.black.withOpacity(0.20),
                  Colors.transparent,
                ],
              ),
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 17,
              vertical: 18,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Fresh leaves,',
                  style: TextStyle(
                    fontSize: 17,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),

                SizedBox(height: 2),

                Text(
                  'Better future.',
                  style: TextStyle(
                    fontSize: 17,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),

                SizedBox(height: 8),

                Text(
                  'Thank you for your hard work!',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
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
  // TODAY'S COLLECTION
  // =========================================================

  Widget _buildTodayCollection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE7ECE9),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Today's Collection",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF667085),
                  ),
                ),

                SizedBox(height: 4),

                Text(
                  '126.5 kg',
                  style: TextStyle(
                    fontSize: 20,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    color: HomeScreen.textDark,
                  ),
                ),

                SizedBox(height: 7),

                Text(
                  'LKR 5,692.50',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: HomeScreen.primaryGreen,
                  ),
                ),
              ],
            ),
          ),

          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: HomeScreen.iconBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.eco_rounded,
              size: 28,
              color: HomeScreen.primaryGreen,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // THIS MONTH
  // =========================================================

  Widget _buildThisMonthSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'This Month',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: HomeScreen.textDark,
          ),
        ),

        const SizedBox(height: 10),

        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFE7ECE9),
            ),
          ),
          child: Column(
            children: [
              _buildSummaryRow(
                icon: Icons.eco_outlined,
                label: 'Collection',
                value: '525.8 kg',
                iconColor: const Color(0xFF1E7A3F),
                iconBackground: const Color(0xFFEBF5EE),
              ),

              _divider(),

              _buildSummaryRow(
                icon: Icons.payments_outlined,
                label: 'Earnings',
                value: 'LKR 25,250.00',
                iconColor: const Color(0xFF1E7A3F),
                iconBackground: const Color(0xFFEBF5EE),
              ),

              _divider(),

              _buildSummaryRow(
                icon: Icons.account_balance_wallet_outlined,
                label: 'Payments',
                value: 'LKR 20,000.00',
                iconColor: const Color(0xFF3974C8),
                iconBackground: const Color(0xFFEEF4FF),
              ),

              _divider(),

              _buildSummaryRow(
                icon: Icons.schedule_rounded,
                label: 'Pending',
                value: 'LKR 5,250.00',
                iconColor: const Color(0xFFE58A16),
                iconBackground: const Color(0xFFFFF4E5),
                valueColor: const Color(0xFFB56A0A),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================
  // SUMMARY ROW
  // =========================================================

  Widget _buildSummaryRow({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
    required Color iconBackground,
    Color valueColor = HomeScreen.darkGreen,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 12,
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              icon,
              size: 16,
              color: iconColor,
            ),
          ),

          const SizedBox(width: 11),

          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF475467),
              ),
            ),
          ),

          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return const Divider(
      height: 1,
      thickness: 1,
      indent: 13,
      endIndent: 13,
      color: Color(0xFFF0F2F1),
    );
  }
}