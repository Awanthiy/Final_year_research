import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF1E7A3F);
    const darkGreen = Color(0xFF0C5E33);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F8),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with greeting + earnings card
              _buildHeader(darkGreen, primaryGreen),

              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatsGrid(primaryGreen),
                    const SizedBox(height: 20),
                    _buildMonthlyEarningsCard(primaryGreen),
                    const SizedBox(height: 20),
                    _buildEarningsHistoryHeader(primaryGreen),
                    const SizedBox(height: 10),
                    _buildHistoryItem(
                      icon: Icons.eco,
                      date: 'May 16, 2024',
                      subtitle: 'Green Leaf Collection',
                      weight: '120 kg',
                      amount: '+ LKR 48,600',
                      primaryGreen: primaryGreen,
                    ),
                    _buildHistoryItem(
                      icon: Icons.eco,
                      date: 'May 15, 2024',
                      subtitle: 'Green Leaf Collection',
                      weight: '95 kg',
                      amount: '+ LKR 38,475',
                      primaryGreen: primaryGreen,
                    ),
                    _buildHistoryItem(
                      icon: Icons.eco,
                      date: 'May 10, 2024',
                      subtitle: 'Green Leaf Collection',
                      weight: '80 kg',
                      amount: '+ LKR 32,400',
                      primaryGreen: primaryGreen,
                    ),
                    const SizedBox(height: 16),
                    _buildSummaryStrip(primaryGreen),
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
  Widget _buildHeader(Color darkGreen, Color primaryGreen) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [darkGreen, primaryGreen],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Full-width background image
          Positioned.fill(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
              child: Image.asset(
                'assets/images/home.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(color: darkGreen),
              ),
            ),
          ),
          // Smooth scrim so the text stays readable, fading out towards the right
          Positioned.fill(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      darkGreen,
                      darkGreen,
                      darkGreen.withOpacity(0.35),
                    ],
                    stops: const [0.0, 0.42, 1.0],
                  ),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(),
              const SizedBox(height: 18),
              _buildEarningsCard(),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- Top Bar (Greeting + Notification + Avatar) ----------
  Widget _buildTopBar() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Good Morning,',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text('🍃', style: TextStyle(fontSize: 13)),
                ],
              ),
              const SizedBox(height: 2),
              const Text(
                'Kamal Perera',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(Icons.notifications_none, color: Colors.white, size: 26),
            Positioned(
              right: -1,
              top: -1,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                ),
                child: const Text(
                  '3',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 14),
        const CircleAvatar(
          radius: 19,
          backgroundColor: Colors.white,
          backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=12'),
        ),
      ],
    );
  }

  // ---------- Total Earnings Card ----------
  Widget _buildEarningsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Earnings',
            style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.9)),
          ),
          const SizedBox(height: 4),
          const Text(
            'LKR 48,600',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Great work! You're making a difference 🌱",
            style: TextStyle(fontSize: 11.5, color: Colors.white.withOpacity(0.9)),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _earningsChip(
                  icon: Icons.eco_outlined,
                  label: 'Green Leaf Collected',
                  value: '120 kg',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _earningsChip(
                  icon: Icons.sell_outlined,
                  label: 'Avg. Price / kg',
                  value: 'LKR 405',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _earningsChip({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 14, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 9.5, color: Colors.white.withOpacity(0.85)),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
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

  // ---------------- Stats Grid (2x2) ----------------
  Widget _buildStatsGrid(Color primaryGreen) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _statCard(
                icon: Icons.calendar_month,
                iconBg: const Color(0xFFE7F5EC),
                iconColor: primaryGreen,
                title: 'This Month Earnings',
                value: 'LKR 48,600',
                subtitle: 'May 2024',
                trendUp: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statCard(
                icon: Icons.receipt_long,
                iconBg: const Color(0xFFE7F5EC),
                iconColor: primaryGreen,
                title: 'Total Earnings',
                value: 'LKR 256,300',
                subtitle: 'All Time',
                trendUp: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _statCard(
                icon: Icons.eco,
                iconBg: const Color(0xFFE7F5EC),
                iconColor: primaryGreen,
                title: 'Total Collections',
                value: '18',
                subtitle: 'All Time',
                trendUp: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statCard(
                icon: Icons.sell_outlined,
                iconBg: const Color(0xFFE7F5EC),
                iconColor: primaryGreen,
                title: 'Average Price / kg',
                value: 'LKR 405',
                subtitle: 'All Time',
                trendUp: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String value,
    required String subtitle,
    required bool trendUp,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
                child: Icon(icon, size: 16, color: iconColor),
              ),
              Icon(
                trendUp ? Icons.trending_up : Icons.trending_down,
                size: 16,
                color: iconColor,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 1),
          Text(
            subtitle,
            style: TextStyle(fontSize: 9.5, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  // ---------------- Monthly Earnings Chart ----------------
  Widget _buildMonthlyEarningsCard(Color primaryGreen) {
    const values = [12.0, 22.0, 42.0, 30.0, 48.6];
    const xLabels = ['Jan', 'Feb', 'Mar', 'Apr', 'May'];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Monthly Earnings',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('LKR', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                    Icon(Icons.keyboard_arrow_down, size: 14, color: Colors.grey.shade700),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 130,
            child: CustomPaint(
              size: const Size(double.infinity, 130),
              painter: _LineChartPainter(
                values: values,
                lineColor: primaryGreen,
                maxValue: 60,
                highlightLabel: '48,600',
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: xLabels
                .map((l) => Text(
                      l,
                      style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  // ---------------- Earnings History ----------------
  Widget _buildEarningsHistoryHeader(Color primaryGreen) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Earnings History',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        Text(
          'View All',
          style: TextStyle(
            color: primaryGreen,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryItem({
    required IconData icon,
    required String date,
    required String subtitle,
    required String weight,
    required String amount,
    required Color primaryGreen,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFE7F5EC),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 16, color: primaryGreen),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 10.5, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: primaryGreen,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                weight,
                style: TextStyle(fontSize: 10.5, color: Colors.grey.shade600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------- Bottom Summary Strip ----------------
  Widget _buildSummaryStrip(Color primaryGreen) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE7F5EC),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: _summaryItem(
              icon: Icons.inventory_2_outlined,
              label: 'Total Collections',
              value: '18',
              primaryGreen: primaryGreen,
            ),
          ),
          _summaryDivider(),
          Expanded(
            child: _summaryItem(
              icon: Icons.scale_outlined,
              label: 'Total Weight',
              value: '620 kg',
              primaryGreen: primaryGreen,
            ),
          ),
          _summaryDivider(),
          Expanded(
            child: _summaryItem(
              icon: Icons.sell_outlined,
              label: 'Average Price',
              value: 'LKR 405/kg',
              primaryGreen: primaryGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryDivider() {
    return Container(
      width: 1,
      height: 34,
      color: Colors.grey.shade300,
    );
  }

  Widget _summaryItem({
    required IconData icon,
    required String label,
    required String value,
    required Color primaryGreen,
  }) {
    return Column(
      children: [
        Icon(icon, size: 16, color: primaryGreen),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 9, color: Colors.grey.shade600),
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
  final String highlightLabel;

  _LineChartPainter({
    required this.values,
    required this.lineColor,
    required this.maxValue,
    required this.highlightLabel,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final chartHeight = size.height - 20; // reserve top space for tooltip

    final gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1.0;

    for (int i = 0; i <= 3; i++) {
      final y = 20 + chartHeight * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final dx = size.width / (values.length - 1);
    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final y = 20 + chartHeight - ((values[i] / maxValue) * chartHeight);
      points.add(Offset(dx * i, y));
    }

    // Fill gradient under line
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
        colors: [lineColor.withOpacity(0.22), lineColor.withOpacity(0.0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    // Line
    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      linePath.lineTo(p.dx, p.dy);
    }

    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    canvas.drawPath(linePath, linePaint);

    // Dots
    final dotPaint = Paint()..color = lineColor;
    final dotBorderPaint = Paint()..color = Colors.white;

    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      canvas.drawCircle(p, 4.5, dotPaint);
      canvas.drawCircle(p, 2.5, dotBorderPaint);
    }

    // Highlight tooltip on last point
    final lastPoint = points.last;
    final textSpan = TextSpan(
      text: highlightLabel,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 10,
        fontWeight: FontWeight.bold,
      ),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    )..layout();

    final badgeWidth = textPainter.width + 14;
    const badgeHeight = 20.0;
    final badgeLeft = (lastPoint.dx - badgeWidth).clamp(0.0, size.width - badgeWidth);
    final badgeRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(badgeLeft, 0, badgeWidth, badgeHeight),
      const Radius.circular(6),
    );

    final badgePaint = Paint()..color = lineColor;
    canvas.drawRRect(badgeRect, badgePaint);
    textPainter.paint(
      canvas,
      Offset(badgeLeft + 7, (badgeHeight - textPainter.height) / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) => true;
}