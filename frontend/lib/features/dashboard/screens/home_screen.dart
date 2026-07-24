import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF0C5E33);
    const cardBgColor = Color(0xFFF2F7F4);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header Stack
              Stack(
                clipBehavior: Clip.none,
                children: [
                  // Green Header Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 80), 
                    decoration: const BoxDecoration(
                      color: primaryGreen,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(24),
                        bottomRight: Radius.circular(24),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTopBar(context),
                        const SizedBox(height: 12),
                        _buildHeaderGreeting(),
                      ],
                    ),
                  ),

                  // Overlapping Weather Card
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: -55,
                    child: _buildWeatherCard(),
                  ),
                ],
              ),

              const SizedBox(height: 65),

              // Dashboard Content
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatsRow(cardBgColor, primaryGreen),
                    const SizedBox(height: 20),
                    _buildOverviewHeader(primaryGreen),
                    const SizedBox(height: 10),
                    _buildCollectionChartCard(primaryGreen),
                    const SizedBox(height: 20),
                    _buildRecentCollectionsTitle(primaryGreen),
                    const SizedBox(height: 10),
                    _buildRecentCollectionItem(
                      date: 'May 12, 2024',
                      weight: '120 kg',
                      amount: 'LKR 48,600',
                      status: 'Paid',
                      statusColor: const Color(0xFF2E7D32),
                    ),
                    _buildRecentCollectionItem(
                      date: 'May 10, 2024',
                      weight: '95 kg',
                      amount: 'LKR 38,475',
                      status: 'Paid',
                      statusColor: const Color(0xFF2E7D32),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Top Bar (Only Back Arrow) ----------
  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        IconButton(
          constraints: const BoxConstraints(),
          padding: EdgeInsets.zero,
          onPressed: () {
            // Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
        ),
      ],
    );
  }

  // ---------- Greeting Row ----------
  Widget _buildHeaderGreeting() {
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
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text('🍃', style: TextStyle(fontSize: 12)),
                ],
              ),
              const SizedBox(height: 2),
              const Text(
                'Kamal Perera',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        Stack(
          children: [
            const Icon(Icons.notifications_none, color: Colors.white, size: 28),
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: const Text(
                  '3',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 12),
        const CircleAvatar(
          radius: 20,
          backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=12'),
        ),
      ],
    );
  }

  // ---------- Weather Card ----------
  Widget _buildWeatherCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const _WeatherIcon(size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      '24',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B1B1B),
                      ),
                    ),
                    Text(
                      '°C',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B1B1B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                const Text(
                  'Partly Cloudy',
                  style: TextStyle(fontSize: 12, color: Colors.black87),
                ),
                const SizedBox(height: 2),
                Text(
                  'Nuwara Eliya',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _weatherStatTile('Humidity', '78%'),
              const SizedBox(height: 6),
              _weatherStatTile('Rain Chance', '10%'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _weatherStatTile(String title, String val) {
    return Container(
      width: 95,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 2),
          Text(
            val,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Highlighted 3 Stat Cards Row ----------
  Widget _buildStatsRow(Color cardBg, Color primaryGreen) {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            title: "Today's Collection",
            value: '120',
            unit: 'kg',
            tag: 'Green Leaf',
            cardBg: cardBg,
            primaryGreen: primaryGreen,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _statCard(
            title: 'Monthly Income',
            value: '48,650',
            unit: 'LKR',
            cardBg: cardBg,
            primaryGreen: primaryGreen,
            unitAbove: true,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _statCard(
            title: 'Avg. Price / kg',
            value: '405',
            unit: 'LKR',
            cardBg: cardBg,
            primaryGreen: primaryGreen,
            unitAbove: true,
            hasTagIcon: true,
          ),
        ),
      ],
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required String unit,
    required Color cardBg,
    required Color primaryGreen,
    String? tag,
    bool unitAbove = false,
    bool hasTagIcon = false,
  }) {
    return Container(
      height: 108,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryGreen.withOpacity(0.18), width: 1),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                  height: 1.1,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (unitAbove)
                    Text(
                      unit,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        value,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: primaryGreen,
                        ),
                      ),
                      if (!unitAbove) ...[
                        const SizedBox(width: 3),
                        Text(
                          unit,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              if (tag != null)
                Text(
                  tag,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: primaryGreen,
                  ),
                )
              else
                const SizedBox(height: 12),
            ],
          ),
          if (tag != null || hasTagIcon)
            Positioned(
              right: 0,
              bottom: 0,
              child: Icon(
                Icons.local_offer_outlined,
                size: 14,
                color: primaryGreen.withOpacity(0.7),
              ),
            ),
        ],
      ),
    );
  }

  // ---------- Overview Header ----------
  Widget _buildOverviewHeader(Color primaryGreen) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'This Month Collection',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        Row(
          children: [
            Text(
              '+22.5%',
              style: TextStyle(
                color: primaryGreen,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            Text(
              ' vs last month',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }

  // ---------- Line Chart Card ----------
  Widget _buildCollectionChartCard(Color primaryGreen) {
    const values = [20.0, 38.0, 75.0, 50.0, 82.0, 58.0, 85.0, 68.0, 140.0];
    const yLabels = ['150', '100', '50', '0'];
    const xLabels = ['1 Week', '2 Weeks', '3 Weeks', '4 Weeks'];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 120,
            child: Row(
              children: [
                SizedBox(
                  width: 22,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: yLabels
                        .map((l) => Text(
                              l,
                              style: TextStyle(
                                  fontSize: 9, color: Colors.grey.shade500),
                            ))
                        .toList(),
                  ),
                ),
                Expanded(
                  child: CustomPaint(
                    size: const Size(double.infinity, 120),
                    painter: _LineChartPainter(
                      values: values,
                      lineColor: primaryGreen,
                      maxValue: 150,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 22),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: xLabels
                  .map((l) => Text(
                        l,
                        style: TextStyle(
                            fontSize: 10, color: Colors.grey.shade600),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Recent Collections ----------
  Widget _buildRecentCollectionsTitle(Color primaryGreen) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Recent Collections',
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

  Widget _buildRecentCollectionItem({
    required String date,
    required String weight,
    required String amount,
    required String status,
    required Color statusColor,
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 4),
              Text(
                'Green Leaf',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
          Text(
            weight,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Weather Illustration Widget
class _WeatherIcon extends StatelessWidget {
  final double size;
  const _WeatherIcon({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned(
            top: 2,
            left: 2,
            child: Icon(
              Icons.wb_sunny_rounded,
              color: Colors.orangeAccent,
              size: size * 0.55,
            ),
          ),
          Positioned(
            bottom: 2,
            right: 2,
            child: Icon(
              Icons.cloud,
              color: Colors.blue.shade200,
              size: size * 0.75,
            ),
          ),
        ],
      ),
    );
  }
}

// Line Chart Custom Painter
class _LineChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final double maxValue;

  _LineChartPainter({
    required this.values,
    required this.lineColor,
    required this.maxValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1.0;

    for (int i = 0; i <= 3; i++) {
      final y = size.height * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final dx = size.width / (values.length - 1);
    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final y = size.height - ((values[i] / maxValue) * size.height);
      points.add(Offset(dx * i, y));
    }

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
        colors: [lineColor.withOpacity(0.2), lineColor.withOpacity(0.0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      linePath.lineTo(p.dx, p.dy);
    }

    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawPath(linePath, linePaint);

    final dotPaint = Paint()..color = lineColor;
    final dotBorderPaint = Paint()..color = Colors.white;

    for (final p in points) {
      canvas.drawCircle(p, 4.5, dotPaint);
      canvas.drawCircle(p, 2.5, dotBorderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) => true;
}