import 'package:flutter/material.dart';
import '../../../core/services/storage_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const Color primaryGreen = Color(0xFF1E7A3F);
  static const Color darkGreen = Color(0xFF0C5E33);
  static const Color iconBg = Color(0xFFEBF5EE);
  static const Color pageBg = Color(0xFFF5F7F4);
  static const Color textDark = Color(0xFF14301F);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _farmerName = '';
  String _farmerId = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFarmerData();
  }

  // NEW: Load logged-in farmer's name + ID from local storage
  Future<void> _loadFarmerData() async {
    final farmer = await StorageService.getFarmer();

    if (!mounted) return;

    setState(() {
      _farmerName = farmer?['full_name'] ?? 'Farmer';
      _farmerId = farmer?['farmer_id'] ?? '---';
      _isLoading = false;
    });
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeScreen.pageBg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _buildHeaderImage(context),
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: -110,
                    child: _buildTodaysCollectionCard(),
                  ),
                ],
              ),
              const SizedBox(height: 128),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  children: [
                    _buildMonthSummaryHeader(),
                    const SizedBox(height: 12),
                    _buildStatsGrid(),
                    const SizedBox(height: 16),
                    _buildCollectionTrendCard(),
                    const SizedBox(height: 16),
                    _buildRecentCollectionsCard(),
                    const SizedBox(height: 16),
                    _buildSettlementBar(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- Header ----------------

  Widget _buildHeaderImage(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 300,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/home.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: HomeScreen.darkGreen),
          ),

          // Dark scrim so white text stays readable over the tea field.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.38),
                  Colors.black.withOpacity(0.14),
                  Colors.black.withOpacity(0.28),
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _greeting(),
                            style: const TextStyle(
                              fontSize: 16,
                              height: 1.2,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          // UPDATED: Real farmer name from storage (with loading placeholder)
                          Text(
                            _isLoading ? '...' : _farmerName,
                            style: const TextStyle(
                              fontSize: 28,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      elevation: 1,
                      child: InkWell(
                        onTap: () {
                          // TODO: Navigate to notification screen.
                        },
                        customBorder: const CircleBorder(),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              const Icon(
                                Icons.notifications_none_rounded,
                                size: 20,
                                color: HomeScreen.textDark,
                              ),
                              Positioned(
                                right: -6,
                                top: -6,
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  constraints: const BoxConstraints(
                                    minWidth: 16,
                                    minHeight: 16,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: Colors.redAccent,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Text(
                                    '3',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      height: 1.1,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const CircleAvatar(
                        radius: 25,
                        backgroundColor: Colors.white,
                        backgroundImage: NetworkImage(
                          'https://i.pravatar.cc/150?img=12',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 16,
                        color: HomeScreen.darkGreen,
                      ),
                      const SizedBox(width: 6),
                      // UPDATED: Real farmer ID from storage
                      Text(
                        'Farmer ID: ${_isLoading ? '...' : _farmerId}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: HomeScreen.darkGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Today's Collection ----------------

  Widget _buildTodaysCollectionCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7F2),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: HomeScreen.primaryGreen.withOpacity(0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.055),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  "Today's Collection",
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: HomeScreen.textDark,
                  ),
                ),
              ),
              const Icon(
                Icons.calendar_today_outlined,
                size: 13,
                color: HomeScreen.primaryGreen,
              ),
              const SizedBox(width: 5),
              Text(
                '25 May 2025',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: HomeScreen.primaryGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 13,
                      color: Colors.white,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Completed',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _todayStat(
                  icon: Icons.scale_outlined,
                  value: '26.0',
                  unit: 'kg',
                  label: 'Gross Weight',
                  sublabel: 'Total weight',
                ),
              ),
              _verticalDivider(),
              Expanded(
                child: _todayStat(
                  icon: Icons.remove_circle_outline_rounded,
                  value: '3.0',
                  unit: 'kg',
                  label: 'Deduction',
                  sublabel: 'Transport & others',
                ),
              ),
              _verticalDivider(),
              Expanded(
                child: _todayStat(
                  icon: Icons.eco_outlined,
                  value: '23.0',
                  unit: 'kg',
                  label: 'Net Weight',
                  sublabel: 'Accepted weight',
                ),
              ),
              _verticalDivider(),
              Expanded(
                child: _todayStat(
                  icon: Icons.shopping_bag_outlined,
                  value: '3',
                  unit: '',
                  label: 'Bags',
                  sublabel: 'Submitted',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: HomeScreen.primaryGreen.withOpacity(0.12), height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 16,
                  color: HomeScreen.primaryGreen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Today's Estimated Earnings",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
              const Text(
                'LKR 1,150.00',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: HomeScreen.primaryGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(
      width: 1,
      height: 66,
      margin: const EdgeInsets.only(top: 18),
      color: HomeScreen.primaryGreen.withOpacity(0.10),
    );
  }

  Widget _todayStat({
    required IconData icon,
    required String value,
    required String unit,
    required String label,
    required String sublabel,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 17, color: HomeScreen.primaryGreen),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          maxLines: 1,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 9.5,
            color: Color(0xFF405448),
          ),
        ),
        const SizedBox(height: 3),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: value,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: HomeScreen.textDark,
                ),
              ),
              if (unit.isNotEmpty)
                TextSpan(
                  text: ' $unit',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF526158),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          sublabel,
          maxLines: 1,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 8,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  // ---------------- Month Summary Header ----------------

  Widget _buildMonthSummaryHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'This Month Summary',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15.5,
              color: HomeScreen.textDark,
            ),
          ),
        ),
        InkWell(
          onTap: () {
            // TODO: Navigate to full monthly summary.
          },
          borderRadius: BorderRadius.circular(8),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'View All',
                  style: TextStyle(
                    color: HomeScreen.primaryGreen,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(width: 2),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 15,
                  color: HomeScreen.primaryGreen,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- Monthly Stats ----------------

  Widget _buildStatsGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _horizontalStatCard(
                icon: Icons.eco_outlined,
                title: 'Total Net Weight',
                value: '420',
                unit: 'kg',
                subtitle: 'This Month',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _horizontalStatCard(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Total Earnings',
                value: 'LKR 48,650',
                unit: '',
                subtitle: 'This Month',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _horizontalStatCard(
                icon: Icons.trending_up_rounded,
                title: 'Avg. Price / kg',
                value: 'LKR 405',
                unit: '',
                subtitle: 'This Month',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _horizontalStatCard(
                icon: Icons.calendar_month_outlined,
                title: 'Collection Days',
                value: '18',
                unit: 'Days',
                subtitle: 'This Month',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _horizontalStatCard({
    required IconData icon,
    required String title,
    required String value,
    required String unit,
    required String subtitle,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 96),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.018),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: const BoxDecoration(
              color: HomeScreen.iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 19, color: HomeScreen.primaryGreen),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: value,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: HomeScreen.primaryGreen,
                          ),
                        ),
                        if (unit.isNotEmpty)
                          TextSpan(
                            text: ' $unit',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade800,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Collection Trend ----------------

  Widget _buildCollectionTrendCard() {
    const values = <double>[
      10, 12, 15, 18, 22, 14, 8, 11, 13, 15, 17, 20, 24, 22, 25, 23,
    ];
    const xLabels = [
      '1 May',
      '5 May',
      '10 May',
      '15 May',
      '20 May',
      '25 May',
      '31 May',
    ];
    const yLabels = ['30', '20', '10', '0'];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    children: [
                      const TextSpan(
                        text: 'Collection Trend ',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                          color: Colors.black,
                        ),
                      ),
                      TextSpan(
                        text: '(Net Weight)',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  // TODO: Show month filter.
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'This Month',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: Colors.grey.shade700,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 190,
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'kg',
                        style: TextStyle(
                          fontSize: 9,
                          color: Colors.grey.shade400,
                        ),
                      ),
                      ...yLabels.map(
                        (label) => Text(
                          label,
                          style: TextStyle(
                            fontSize: 9,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: CustomPaint(
                    painter: _LineChartPainter(
                      values: values,
                      lineColor: HomeScreen.primaryGreen,
                      maxValue: 30,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: xLabels
                  .map(
                    (label) => Text(
                      label,
                      style: TextStyle(
                        fontSize: 8.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.trending_up_rounded,
                  size: 15,
                  color: HomeScreen.primaryGreen,
                ),
                const SizedBox(width: 6),
                const Text(
                  '+12%',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: HomeScreen.primaryGreen,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'Compared to last month',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Recent Collections ----------------

  Widget _buildRecentCollectionsCard() {
    const collections = [
      {
        'date': '25 May 2025',
        'day': 'Sunday',
        'net': '23.0 kg',
        'earnings': 'LKR 1,150.00',
      },
      {
        'date': '24 May 2025',
        'day': 'Saturday',
        'net': '18.0 kg',
        'earnings': 'LKR 900.00',
      },
      {
        'date': '23 May 2025',
        'day': 'Friday',
        'net': '21.0 kg',
        'earnings': 'LKR 1,020.00',
      },
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Recent Collections',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  // TODO: Navigate to passbook/all collections.
                },
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Row(
                    children: [
                      Text(
                        'View All',
                        style: TextStyle(
                          color: HomeScreen.primaryGreen,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 17,
                        color: HomeScreen.primaryGreen,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...List.generate(
            collections.length,
            (index) => _collectionListItem(
              date: collections[index]['date']!,
              day: collections[index]['day']!,
              net: collections[index]['net']!,
              earnings: collections[index]['earnings']!,
              showDivider: index != collections.length - 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _collectionListItem({
    required String date,
    required String day,
    required String net,
    required String earnings,
    bool showDivider = true,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: HomeScreen.iconBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: HomeScreen.primaryGreen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      date,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      day,
                      style: TextStyle(
                        fontSize: 9.5,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  net,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: HomeScreen.textDark,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  earnings,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: HomeScreen.primaryGreen,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: HomeScreen.iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Verified',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: HomeScreen.primaryGreen,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
        if (showDivider) Divider(height: 1, color: Colors.grey.shade200),
      ],
    );
  }

  // ---------------- Settlement ----------------

  Widget _buildSettlementBar() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: HomeScreen.iconBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: HomeScreen.primaryGreen.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              size: 19,
              color: HomeScreen.primaryGreen,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: _settlementColumn(
              title: 'Latest Settlement',
              date: '15 May 2025 • Paid',
              amount: 'LKR 42,300',
            ),
          ),
          Container(
            width: 1,
            height: 52,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            color: HomeScreen.primaryGreen.withOpacity(0.13),
          ),
          Expanded(
            child: _settlementColumn(
              title: 'Next Settlement',
              date: '31 May 2025',
              amount: 'Pending',
              isPending: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _settlementColumn({
    required String title,
    required String date,
    required String amount,
    bool isPending = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF334A3D),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          date,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 9.5,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          amount,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: isPending ? 10.5 : 13.5,
            fontWeight: FontWeight.w800,
            color: isPending ? Colors.grey.shade600 : HomeScreen.primaryGreen,
          ),
        ),
      ],
    );
  }
}

// ---------------- Line Chart Painter ----------------

class _LineChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final double maxValue;

  const _LineChartPainter({
    required this.values,
    required this.lineColor,
    required this.maxValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2 || maxValue <= 0) return;

    final gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1;

    for (int i = 0; i <= 3; i++) {
      final y = size.height * (i / 3);
      canvas.drawLine(Offset.zero.translate(0, y), Offset(size.width, y), gridPaint);
    }

    final dx = size.width / (values.length - 1);
    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final safeValue = values[i].clamp(0, maxValue);
      final y = size.height - ((safeValue / maxValue) * size.height);
      points.add(Offset(dx * i, y));
    }

    final fillPath = Path()
      ..moveTo(points.first.dx, size.height)
      ..lineTo(points.first.dx, points.first.dy);

    for (final point in points.skip(1)) {
      fillPath.lineTo(point.dx, point.dy);
    }

    fillPath
      ..lineTo(points.last.dx, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withOpacity(0.22),
          lineColor.withOpacity(0.02),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      linePath.lineTo(point.dx, point.dy);
    }

    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);

    final outerDotPaint = Paint()..color = lineColor;
    final innerDotPaint = Paint()..color = Colors.white;

    for (final point in points) {
      canvas.drawCircle(point, 3.8, outerDotPaint);
      canvas.drawCircle(point, 2.0, innerDotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.maxValue != maxValue;
  }
}