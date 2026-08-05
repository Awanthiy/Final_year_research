import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Colors specific to this screen. If your `AppColors` file already has
/// matching shades (e.g. AppColors.primary, AppColors.primaryLight) feel
/// free to swap these out for those instead.
class _SummaryColors {
  static const Color primaryDark = Color(0xFF1B4D2E); // deep forest green
  static const Color primary = Color(0xFF1E7A34); // buttons / accents
  static const Color primaryLight = Color(0xFFE7F3E9); // light green bg
  static const Color iconBg = Color(0xFFDCEEDF); // circular icon backgrounds
  static const Color textMuted = Color(0xFF6B7280);
  static const Color cardBorder = Color(0xFFE5E7EB);
  static const Color success = Color(0xFF1E9E4A);
}

enum _RangeFilter { thisMonth, lastMonth, yearly, custom }

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  _RangeFilter _selectedFilter = _RangeFilter.thisMonth;

  // Sample trend data (day-of-month -> net weight kg)
  final List<double> _trendData = const [
    12, 18, 21, 22, 22, 24, 33, 21, 27, 28,
    27, 30, 24, 26, 30, 33, 38, 32, 30, 28,
    26, 33, 40, 34, 28,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F7),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildFilterRow(),
            const SizedBox(height: 16),
            _buildOverviewCard(),
            const SizedBox(height: 16),
            _buildComparisonCard(),
            const SizedBox(height: 16),
            _buildTrendCard(),
            const SizedBox(height: 16),
            _buildInsightsCard(),
            const SizedBox(height: 16),
            _buildYearlyOverviewCard(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Header
  // ---------------------------------------------------------------------
  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Collection Summary',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: _SummaryColors.primaryDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Analyse your tea collection performance',
                style: TextStyle(
                  fontSize: 13,
                  color: _SummaryColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        OutlinedButton.icon(
          onPressed: () {
            // TODO: hook up PDF download
          },
          icon: Icon(Icons.download_rounded,
              size: 18, color: _SummaryColors.primary),
          label: Text(
            'Download PDF',
            style: TextStyle(
              color: _SummaryColors.primary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: _SummaryColors.primary.withOpacity(0.5)),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // Filter pill row
  // ---------------------------------------------------------------------
  Widget _buildFilterRow() {
    final filters = [
      (_RangeFilter.thisMonth, 'This Month', Icons.calendar_today_rounded),
      (_RangeFilter.lastMonth, 'Last Month', Icons.calendar_today_rounded),
      (_RangeFilter.yearly, 'Yearly', Icons.bar_chart_rounded),
      (_RangeFilter.custom, 'Custom Range', Icons.calendar_month_rounded),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final selected = _selectedFilter == f.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: GestureDetector(
              onTap: () => setState(() => _selectedFilter = f.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: selected ? _SummaryColors.primaryDark : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: selected
                        ? _SummaryColors.primaryDark
                        : _SummaryColors.cardBorder,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      f.$3,
                      size: 16,
                      color: selected ? Colors.white : Colors.black87,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      f.$2,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Overview card (green tinted, 4 stats)
  // ---------------------------------------------------------------------
  Widget _buildOverviewCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _SummaryColors.primaryLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            top: -10,
            child: Icon(Icons.eco,
                size: 90, color: _SummaryColors.primary.withOpacity(0.08)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'May 2025',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _SummaryColors.primaryDark,
                ),
              ),
              Text(
                'Overview',
                style: TextStyle(
                  fontSize: 13,
                  color: _SummaryColors.textMuted,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _statColumn(
                      icon: Icons.eco_outlined,
                      label: 'Total Net Weight',
                      value: '420.0',
                      unit: 'kg',
                    ),
                  ),
                  Expanded(
                    child: _statColumn(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Total Earnings',
                      value: 'LKR 48,650',
                      unit: '',
                    ),
                  ),
                  Expanded(
                    child: _statColumn(
                      icon: Icons.calendar_today_outlined,
                      label: 'Collection Days',
                      value: '18',
                      unit: 'Days',
                    ),
                  ),
                  Expanded(
                    child: _statColumn(
                      icon: Icons.sell_outlined,
                      label: 'Avg. Price / kg',
                      value: 'LKR 116',
                      unit: '',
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

  Widget _statColumn({
    required IconData icon,
    required String label,
    required String value,
    required String unit,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: _SummaryColors.primary),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: TextStyle(fontSize: 11.5, color: _SummaryColors.textMuted),
        ),
        const SizedBox(height: 4),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _SummaryColors.primaryDark,
              ),
            ),
            if (unit.isNotEmpty) ...[
              const SizedBox(width: 3),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  unit,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _SummaryColors.textMuted,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // This month vs last month comparison card
  // ---------------------------------------------------------------------
  Widget _buildComparisonCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This Month vs Last Month',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _comparisonTile(
                  icon: Icons.eco_outlined,
                  label: 'Net Weight',
                  value: '420.0 kg',
                  lastLabel: 'Last Month: 385.0 kg',
                  percent: '9.1%',
                ),
              ),
              Container(
                width: 1,
                height: 70,
                color: _SummaryColors.cardBorder,
                margin: const EdgeInsets.symmetric(horizontal: 12),
              ),
              Expanded(
                child: _comparisonTile(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Earnings',
                  value: 'LKR 48,650',
                  lastLabel: 'Last Month: LKR 43,250',
                  percent: '12.5%',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _comparisonTile({
    required IconData icon,
    required String label,
    required String value,
    required String lastLabel,
    required String percent,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: _SummaryColors.iconBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: _SummaryColors.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style:
                      TextStyle(fontSize: 12, color: _SummaryColors.textMuted)),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.arrow_upward_rounded,
                      size: 13, color: _SummaryColors.success),
                  const SizedBox(width: 2),
                  Text(
                    percent,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: _SummaryColors.success,
                    ),
                  ),
                ],
              ),
              Text(
                'Increase',
                style: TextStyle(
                    fontSize: 10.5, color: _SummaryColors.textMuted),
              ),
              const SizedBox(height: 2),
              Text(
                lastLabel,
                style: TextStyle(
                    fontSize: 10.5, color: _SummaryColors.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // Trend chart card
  // ---------------------------------------------------------------------
  Widget _buildTrendCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Monthly Net Weight Trend (kg)',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: _SummaryColors.cardBorder),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('This Month', style: TextStyle(fontSize: 12)),
                    SizedBox(width: 4),
                    Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: CustomPaint(
              size: Size.infinite,
              painter: _TrendChartPainter(
                data: _trendData,
                lineColor: _SummaryColors.primary,
                fillColor: _SummaryColors.primary.withOpacity(0.12),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('1 May', style: TextStyle(fontSize: 11, color: Colors.grey)),
              Text('6 May', style: TextStyle(fontSize: 11, color: Colors.grey)),
              Text('11 May', style: TextStyle(fontSize: 11, color: Colors.grey)),
              Text('16 May', style: TextStyle(fontSize: 11, color: Colors.grey)),
              Text('21 May', style: TextStyle(fontSize: 11, color: Colors.grey)),
              Text('26 May', style: TextStyle(fontSize: 11, color: Colors.grey)),
              Text('31 May', style: TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: _SummaryColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.eco_outlined,
                        size: 16, color: _SummaryColors.primary),
                    const SizedBox(width: 8),
                    const Text('Total Net Weight',
                        style: TextStyle(fontSize: 13)),
                  ],
                ),
                const Text(
                  '420.0 kg',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Collection insights card
  // ---------------------------------------------------------------------
  Widget _buildInsightsCard() {
    final insights = [
      (Icons.calendar_today_rounded, 'Highest Collection Day', '27 May 2025',
          '28.5 kg'),
      (Icons.calendar_today_rounded, 'Lowest Collection Day', '8 May 2025',
          '10.0 kg'),
      (Icons.scale_rounded, 'Average Daily Net Weight', '', '23.3 kg'),
      (Icons.shopping_bag_outlined, 'Total Bags Collected', '', '16 Bags'),
      (Icons.remove_circle_outline_rounded, 'Total Deductions', '', '18.0 kg'),
      (Icons.check_circle_outline_rounded, 'Verified Records', '', '18'),
      (Icons.access_time_rounded, 'Pending Records', '', '2'),
    ];

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Collection Insights',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: insights.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 18,
              crossAxisSpacing: 12,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (context, i) {
              final item = insights[i];
              return _insightTile(
                icon: item.$1,
                label: item.$2,
                sub: item.$3,
                value: item.$4,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _insightTile({
    required IconData icon,
    required String label,
    required String sub,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _SummaryColors.iconBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: _SummaryColors.primary),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          maxLines: 2,
          style: TextStyle(fontSize: 11, color: _SummaryColors.textMuted),
        ),
        if (sub.isNotEmpty)
          Text(
            sub,
            style: TextStyle(fontSize: 11, color: _SummaryColors.textMuted),
          ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // Yearly overview card
  // ---------------------------------------------------------------------
  Widget _buildYearlyOverviewCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Yearly Overview',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 6),
              Text(
                '(2025)',
                style: TextStyle(fontSize: 12, color: _SummaryColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _yearlyStat(
                  icon: Icons.eco_outlined,
                  label: 'Total Net Weight',
                  value: '2,450.0',
                  unit: 'kg',
                ),
              ),
              Expanded(
                child: _yearlyStat(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Total Earnings',
                  value: 'LKR 285,400',
                  unit: '',
                ),
              ),
              Expanded(
                child: _yearlyStat(
                  icon: Icons.calendar_today_outlined,
                  label: 'Total Collection Days',
                  value: '112',
                  unit: 'Days',
                ),
              ),
              Expanded(
                child: _yearlyStat(
                  icon: Icons.star_border_rounded,
                  label: 'Best Month',
                  value: 'April 2025',
                  unit: '',
                  extraValue: '520.0 kg',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _yearlyStat({
    required IconData icon,
    required String label,
    required String value,
    required String unit,
    String? extraValue,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _SummaryColors.iconBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: _SummaryColors.primary),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          maxLines: 2,
          style: TextStyle(fontSize: 11, color: _SummaryColors.textMuted),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
        ),
        if (extraValue != null)
          Text(
            extraValue,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // Shared card wrapper
  // ---------------------------------------------------------------------
  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _SummaryColors.cardBorder),
      ),
      child: child,
    );
  }

}

/// Simple line + area chart painter for the monthly trend, styled to match
/// the mockup (rounded points, soft fill gradient under the line).
class _TrendChartPainter extends CustomPainter {
  final List<double> data;
  final Color lineColor;
  final Color fillColor;

  _TrendChartPainter({
    required this.data,
    required this.lineColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    const double maxY = 50; // matches 0-50 axis in mockup
    final double stepX = size.width / (data.length - 1);

    final points = <Offset>[
      for (int i = 0; i < data.length; i++)
        Offset(i * stepX, size.height - (data[i] / maxY) * size.height),
    ];

    // Grid lines
    final gridPaint = Paint()
      ..color = Colors.grey.withOpacity(0.15)
      ..strokeWidth = 1;
    for (int i = 0; i <= 5; i++) {
      final y = size.height - (i / 5) * size.height;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Fill area under the line
    final fillPath = Path()..moveTo(points.first.dx, size.height);
    for (final p in points) {
      fillPath.lineTo(p.dx, p.dy);
    }
    fillPath.lineTo(points.last.dx, size.height);
    fillPath.close();
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [fillColor, fillColor.withOpacity(0.0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    // Line
    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      linePath.lineTo(p.dx, p.dy);
    }
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, linePaint);

    // Points
    final dotPaint = Paint()..color = lineColor;
    final dotBorderPaint = Paint()..color = Colors.white;
    for (final p in points) {
      canvas.drawCircle(p, 4, dotBorderPaint);
      canvas.drawCircle(p, 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendChartPainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.fillColor != fillColor;
  }
}