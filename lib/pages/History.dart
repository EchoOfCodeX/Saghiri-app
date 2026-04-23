import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/Health_provider.dart';
import '../providers/auth_provider.dart'; // أضفنا هذا لجلب الـ UID
import 'package:babycare/core/colors.dart';

enum DateRangeType { today, last7, last30 }

class History extends StatefulWidget {
  const History({super.key});

  @override
  State<History> createState() => _HistoryState();
}

class _HistoryState extends State<History> {
  DateRangeType _selectedRange = DateRangeType.today;

  @override
  void initState() {
    super.initState();
    // جلب البيانات من Firebase فور فتح الصفحة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.user != null) {
        Provider.of<Health>(context, listen: false).fetchVitalsHistory(auth.user!.uid);
      }
    });
  }

  // ─── منطق معالجة البيانات (تقسيم الفترات) ──────────────────────────────
  List<double> _processData(List<double> rawValues) {
    if (rawValues.isEmpty) return [];

    if (_selectedRange == DateRangeType.today) {
      if (rawValues.length >= 4) {
        int step = rawValues.length ~/ 4;
        return [
          rawValues[0 * step],
          rawValues[1 * step],
          rawValues[2 * step],
          rawValues[3 * step],
        ];
      }
      return rawValues;
    }

    int limit = _selectedRange == DateRangeType.last7 ? 7 : 30;
    return rawValues.length > limit
        ? rawValues.sublist(rawValues.length - limit)
        : rawValues;
  }

  List<String> _getXLabels(int count) {
    if (_selectedRange == DateRangeType.today) {
      return ['Night', 'Morning', 'Afternoon', 'Evening'];
    }
    final now = DateTime.now();
    return List.generate(count, (i) {
      if (_selectedRange == DateRangeType.last7) {
        final day = now.subtract(Duration(days: count - 1 - i));
        return ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][day.weekday - 1];
      } else {
        return '${i + 1}';
      }
    });
  }

  List<FlSpot> _buildSpots(List<double> values) {
    return values.asMap().entries
        .map((e) => FlSpot(e.key.toDouble(), e.value))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    // نستخدم watch لكي يتم تحديث الصفحة تلقائياً عند جلب البيانات
    final health = context.watch<Health>();

    final tempValues = _processData(health.tempHistory);
    final heartValues = _processData(health.heartRateHistory);
    final breathValues = _processData(health.breathingHistory);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: const Text("Medical History", style: TextStyle(color: BabyCareColors.secondGreen)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDateRangeSection(),
            const SizedBox(height: 24),

            _buildChartSection(
              title: 'Temperature (°C)',
              values: tempValues,
              color: const Color(0xFFE57373),
              minY: 34.0,
              maxY: 42.0,
              interval: 1.0,
            ),

            const SizedBox(height: 24),

            _buildChartSection(
              title: 'Heart Rate (BPM)',
              values: heartValues,
              color: BabyCareColors.blueColors,
              minY: 40.0,
              maxY: 200.0,
              interval: 40,
            ),

            const SizedBox(height: 24),

            _buildChartSection(
              title: 'Breathing Rate (RPM)', // تم تغيير المسمى من O2 ليطابق الـ Provider
              values: breathValues,
              color: BabyCareColors.normalGreen,
              minY: 10.0,
              maxY: 80.0,
              interval: 10,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangeSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Select Statistics Period', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: BabyCareColors.secondGreen)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _rangeChip('Today', DateRangeType.today),
              _rangeChip('7 Days', DateRangeType.last7),
              _rangeChip('30 Days', DateRangeType.last30),
            ],
          ),
        ],
      ),
    );
  }

  Widget _rangeChip(String label, DateRangeType type) {
    final isSelected = _selectedRange == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedRange = type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? BabyCareColors.primaryGreen : const Color(0xFFF0F2F5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.black54, fontSize: 12, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildChartSection({required String title, required List<double> values, required Color color, required double minY, required double maxY, required double interval}) {
    final spots = _buildSpots(values);
    final xLabels = _getXLabels(values.length);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              Icon(Icons.trending_up, color: color.withOpacity(0.5), size: 20),
            ],
          ),
          const SizedBox(height: 25),
          values.isEmpty
              ? const SizedBox(height: 200, child: Center(child: Text("Waiting for sensor data...", style: TextStyle(color: Colors.grey))))
              : SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                minY: minY, maxY: maxY,
                gridData: FlGridData(show: true, horizontalInterval: interval, drawVerticalLine: false, getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.withOpacity(0.1), strokeWidth: 1)),
                titlesData: FlTitlesData(
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 35, interval: interval)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        int index = value.toInt();
                        if (index < 0 || index >= xLabels.length) return const SizedBox();
                        return Text(xLabels[index], style: const TextStyle(color: Colors.grey, fontSize: 9));
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: color,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(show: values.length < 10), // إظهار النقاط فقط إذا كانت البيانات قليلة
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [color.withOpacity(0.2), color.withOpacity(0.0)],
                        begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}