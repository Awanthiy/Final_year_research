import 'package:flutter/material.dart';

/// Root shell that holds the bottom navigation bar and switches
/// between the 4 tabs (Home, Passbook, Summary, Profile).
/// Use this as your app's home widget instead of PassbookScreen directly.
class MainNavShell extends StatefulWidget {
  const MainNavShell({super.key, this.initialIndex = 1});

  final int initialIndex;

  @override
  State<MainNavShell> createState() => _MainNavShellState();
}

class _MainNavShellState extends State<MainNavShell> {
  static const primaryGreen = Color(0xFF1B6237);
  late int _selectedIndex = widget.initialIndex;

  final List<Widget> _pages = const [
    _PlaceholderPage(title: 'Home', icon: Icons.home_rounded),
    PassbookScreen(),
    _PlaceholderPage(title: 'Summary', icon: Icons.bar_chart_rounded),
    _PlaceholderPage(title: 'Profile', icon: Icons.person_outline_rounded),
  ];

  void _onNavTap(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: 'Home',
                  selected: _selectedIndex == 0,
                  color: primaryGreen,
                  onTap: () => _onNavTap(0),
                ),
                _NavItem(
                  icon: Icons.menu_book_rounded,
                  label: 'Passbook',
                  selected: _selectedIndex == 1,
                  color: primaryGreen,
                  onTap: () => _onNavTap(1),
                ),
                _NavItem(
                  icon: Icons.bar_chart_rounded,
                  label: 'Summary',
                  selected: _selectedIndex == 2,
                  color: primaryGreen,
                  onTap: () => _onNavTap(2),
                ),
                _NavItem(
                  icon: Icons.person_outline_rounded,
                  label: 'Profile',
                  selected: _selectedIndex == 3,
                  color: primaryGreen,
                  onTap: () => _onNavTap(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  final String title;
  final IconData icon;

  const _PlaceholderPage({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PassbookScreen extends StatefulWidget {
  /// Set to false when this screen is embedded inside MainNavShell
  /// (which already provides its own bottom nav bar).
  final bool showOwnNavBar;

  const PassbookScreen({super.key, this.showOwnNavBar = false});

  @override
  State<PassbookScreen> createState() => _PassbookScreenState();
}

class _PassbookScreenState extends State<PassbookScreen> {
  static const primaryGreen = Color(0xFF1B6237);
  static const darkGreen = Color(0xFF0F4C27);
  static const lightGreenBg = Color(0xFFE6F4EA);
  static const orange = Color(0xFFE27C00);

  // Filter state
  int _dateFilterIndex = 0; // 0: This Month, 1: Last Month, 2: Custom Date
  int _statusFilterIndex = 0; // 0: All, 1: Verified, 2: Pending
  final TextEditingController _searchController = TextEditingController();

  final List<PassbookEntryModel> _allEntries = [
    PassbookEntryModel(
      day: '25',
      month: 'May 2025',
      weekday: 'Sunday',
      grossWeight: 26.0,
      deductions: 3.0,
      netWeight: 23.0,
      bags: 1,
      rate: 116,
      bagDeduction: 1.0,
      transport: 0.5,
      amount: 2842.00,
      isVerified: true,
    ),
    PassbookEntryModel(
      day: '24',
      month: 'May 2025',
      weekday: 'Saturday',
      grossWeight: 20.0,
      deductions: 2.5,
      netWeight: 17.5,
      bags: 1,
      rate: 115,
      bagDeduction: 1.0,
      transport: 0.5,
      amount: 2185.00,
      isVerified: true,
    ),
    PassbookEntryModel(
      day: '23',
      month: 'May 2025',
      weekday: 'Friday',
      grossWeight: 16.0,
      deductions: 2.0,
      netWeight: 14.0,
      bags: 1,
      rate: 115,
      bagDeduction: 1.0,
      transport: 0.5,
      amount: 1725.00,
      isVerified: false,
    ),
    PassbookEntryModel(
      day: '21',
      month: 'May 2025',
      weekday: 'Wednesday',
      grossWeight: 28.0,
      deductions: 3.5,
      netWeight: 24.5,
      bags: 1,
      rate: 116,
      bagDeduction: 1.0,
      transport: 0.5,
      amount: 3105.00,
      isVerified: true,
    ),
  ];

  List<PassbookEntryModel> get _filteredEntries {
    Iterable<PassbookEntryModel> result = _allEntries;

    if (_statusFilterIndex == 1) {
      result = result.where((e) => e.isVerified);
    } else if (_statusFilterIndex == 2) {
      result = result.where((e) => !e.isVerified);
    }

    final query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result.where((e) =>
          e.day.contains(query) ||
          e.month.toLowerCase().contains(query) ||
          e.weekday.toLowerCase().contains(query));
    }

    return result.toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                children: [
                  _EarningsSummaryCard(
                    primaryGreen: primaryGreen,
                  ),
                  const SizedBox(height: 16),
                  _buildDateFilterRow(),
                  const SizedBox(height: 10),
                  _buildStatusFilterRow(),
                  const SizedBox(height: 14),
                  _buildSearchBar(),
                  const SizedBox(height: 16),
                  ..._filteredEntries.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 14.0),
                      child: _PassbookEntryCard(
                        item: item,
                        primaryGreen: primaryGreen,
                        orange: orange,
                      ),
                    ),
                  ),
                  if (_filteredEntries.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(
                          'No collections found',
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.showOwnNavBar ? _buildBottomNav() : null,
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 20, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _RoundIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Digital Passbook',
                  style: TextStyle(
                    color: darkGreen,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'View your complete tea collection history',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _RoundIconButton(
            icon: Icons.download_rounded,
            label: 'PDF',
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildDateFilterRow() {
    final labels = ['This Month', 'Last Month', 'Custom Date'];
    final icons = [
      Icons.calendar_today_rounded,
      Icons.calendar_today_rounded,
      Icons.calendar_today_rounded,
    ];
    return Row(
      children: List.generate(labels.length, (i) {
        final selected = _dateFilterIndex == i;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i != labels.length - 1 ? 8.0 : 0),
            child: _FilterChip(
              label: labels[i],
              icon: icons[i],
              selected: selected,
              selectedColor: primaryGreen,
              selectedTextColor: Colors.white,
              onTap: () => setState(() => _dateFilterIndex = i),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStatusFilterRow() {
    final labels = ['All', 'Verified', 'Pending'];
    final icons = [
      Icons.grid_view_rounded,
      Icons.check_circle_outline_rounded,
      Icons.access_time_rounded,
    ];
    return Row(
      children: List.generate(labels.length, (i) {
        final selected = _statusFilterIndex == i;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i != labels.length - 1 ? 8.0 : 0),
            child: _FilterChip(
              label: labels[i],
              icon: icons[i],
              selected: selected,
              selectedColor: lightGreenBg,
              selectedTextColor: primaryGreen,
              outlined: !selected,
              onTap: () => setState(() => _statusFilterIndex = i),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE4E7E4)),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: Colors.grey.shade500, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search by collection date',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE4E7E4)),
          ),
          child: const Icon(Icons.tune_rounded, color: Color(0xFF344054)),
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(icon: Icons.home_rounded, label: 'Home', selected: false),
              _NavItem(
                  icon: Icons.menu_book_rounded,
                  label: 'Passbook',
                  selected: true,
                  color: primaryGreen),
              _NavItem(icon: Icons.bar_chart_rounded, label: 'Summary', selected: false),
              _NavItem(icon: Icons.person_outline_rounded, label: 'Profile', selected: false),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------ Reusable widgets ------------------

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final String? label;
  final VoidCallback onTap;

  const _RoundIconButton({required this.icon, required this.onTap, this.label});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: label == null ? 44 : 56,
        height: label == null ? 44 : 56,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE4E7E4)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: const Color(0xFF1B6237)),
            if (label != null) ...[
              const SizedBox(height: 2),
              Text(
                label!,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B6237),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color selectedColor;
  final Color selectedTextColor;
  final bool outlined;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.selectedColor,
    required this.selectedTextColor,
    required this.onTap,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? selectedColor : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? selectedColor : const Color(0xFFE4E7E4),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? selectedTextColor : const Color(0xFF667085),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: selected ? selectedTextColor : const Color(0xFF667085),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback? onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    this.color = const Color(0xFF98A2B3),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = selected ? color : const Color(0xFF98A2B3);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: c, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: c,
                fontSize: 11,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
            if (selected) ...[
              const SizedBox(height: 4),
              Container(width: 20, height: 2.5, color: color),
            ],
          ],
        ),
      ),
    );
  }
}

// Summary Card Widget
class _EarningsSummaryCard extends StatelessWidget {
  final Color primaryGreen;
  const _EarningsSummaryCard({required this.primaryGreen});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFDCEFDF),
            const Color(0xFFEFF7EE),
          ],
        ),
        borderRadius: BorderRadius.circular(20.0),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            top: -10,
            child: Icon(
              Icons.eco_rounded,
              size: 90,
              color: primaryGreen.withOpacity(0.10),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'May 2025',
                    style: TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.bold,
                      color: primaryGreen,
                    ),
                  ),
                  Icon(Icons.keyboard_arrow_down_rounded, color: primaryGreen),
                ],
              ),
              const SizedBox(height: 18.0),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _SummaryStat(
                      icon: Icons.eco_outlined,
                      title: 'Total Net Weight',
                      value: '420.0 kg',
                      primaryGreen: primaryGreen,
                    ),
                  ),
                  Expanded(
                    child: _SummaryStat(
                      icon: Icons.account_balance_wallet_outlined,
                      title: 'Total Earnings',
                      value: 'LKR 48,650',
                      primaryGreen: primaryGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18.0),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _SummaryStat(
                      icon: Icons.calendar_today_outlined,
                      title: 'Collection Days',
                      value: '18 Days',
                      primaryGreen: primaryGreen,
                    ),
                  ),
                  Expanded(
                    child: _SummaryStat(
                      icon: Icons.shopping_bag_outlined,
                      title: 'Total Bags',
                      value: '16 Bags',
                      primaryGreen: primaryGreen,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color primaryGreen;

  const _SummaryStat({
    required this.icon,
    required this.title,
    required this.value,
    required this.primaryGreen,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.7),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: primaryGreen, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 11.5, color: Color(0xFF475467)),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 17.0,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF101828),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Individual Entry Card Widget
class _PassbookEntryCard extends StatelessWidget {
  final PassbookEntryModel item;
  final Color primaryGreen;
  final Color orange;

  const _PassbookEntryCard({
    required this.item,
    required this.primaryGreen,
    required this.orange,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = item.isVerified ? primaryGreen : orange;
    final statusBg = item.isVerified ? const Color(0xFFE6F4EA) : const Color(0xFFFFEAD5);
    final statusIcon = item.isVerified ? Icons.check_circle_rounded : Icons.access_time_rounded;
    final statusLabel = item.isVerified ? 'Verified' : 'Pending';

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: const Color(0xFFEDF0ED)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date box
              Container(
                width: 64,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F7F4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      item.day,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: primaryGreen,
                      ),
                    ),
                    Text(
                      item.month,
                      style: const TextStyle(fontSize: 10.5, color: Color(0xFF667085)),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      item.weekday,
                      style: const TextStyle(fontSize: 10.5, color: Color(0xFF667085)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon, size: 13, color: statusColor),
                              const SizedBox(width: 4),
                              Text(
                                statusLabel,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: statusColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'LKR ${item.amount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF101828),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _EntryStat(title: 'Gross Weight', value: '${item.grossWeight} kg'),
              _EntryStat(title: 'Deductions', value: '${item.deductions} kg'),
              _EntryStat(title: 'Net Weight', value: '${item.netWeight} kg'),
              _EntryStat(title: 'Bags', value: '${item.bags} Bag'),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    icon: Icons.sell_outlined,
                    title: 'Rate',
                    value: 'LKR ${item.rate} /kg',
                  ),
                ),
                Expanded(
                  child: _MiniStat(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Bag Deduction',
                    value: '${item.bagDeduction} kg',
                  ),
                ),
                Expanded(
                  child: _MiniStat(
                    icon: Icons.local_shipping_outlined,
                    title: 'Transport',
                    value: '${item.transport} kg',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryGreen,
                side: BorderSide(color: primaryGreen),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'View Details',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryStat extends StatelessWidget {
  final String title;
  final String value;

  const _EntryStat({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 10.5, color: Color(0xFF667085)),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF101828),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _MiniStat({required this.icon, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: const Color(0xFF667085)),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 9.5, color: Color(0xFF667085)),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF344054),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PassbookEntryModel {
  final String day;
  final String month;
  final String weekday;
  final double grossWeight;
  final double deductions;
  final double netWeight;
  final int bags;
  final int rate;
  final double bagDeduction;
  final double transport;
  final double amount;
  final bool isVerified;

  PassbookEntryModel({
    required this.day,
    required this.month,
    required this.weekday,
    required this.grossWeight,
    required this.deductions,
    required this.netWeight,
    required this.bags,
    required this.rate,
    required this.bagDeduction,
    required this.transport,
    required this.amount,
    required this.isVerified,
  });
}