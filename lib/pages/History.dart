import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/Health_provider.dart';
import 'package:babycare/core/colors.dart';
// تأكدي أن مسار الموديل صحيح لديكِ
import 'package:babycare/models/health_recod.dart';

// ─────────────────────────────────────────────
// Model للملخص اليومي لنبض القلب
// ─────────────────────────────────────────────
class DayHeartRateSummary {
  final String dayLabel;
  final double average;
  final double max;
  final double min;
  final List<Reading> readings;

  DayHeartRateSummary({
    required this.dayLabel,
    required this.average,
    required this.max,
    required this.min,
    required this.readings,
  });
}

// دالة معالجة القراءات لتحويلها لملخصات يومية
List<DayHeartRateSummary> processHeartRateReadings(List<Reading> allReadings) {
  if (allReadings.isEmpty) return [];

  final Map<String, List<Reading>> grouped = {};
  for (final r in allReadings) {
    final key = "${r.time.year}-${r.time.month}-${r.time.day}";
    grouped.putIfAbsent(key, () => []).add(r);
  }

  final List<DayHeartRateSummary> result = [];
  grouped.forEach((_, readings) {
    final values = readings.map((r) => r.value).toList();
    final double avg = values.reduce((a, b) => a + b) / values.length;
    final double max = values.reduce((a, b) => a > b ? a : b);
    final double min = values.reduce((a, b) => a < b ? a : b);
    final d = readings.first.time;
    result.add(DayHeartRateSummary(
      dayLabel: "${d.day}/${d.month}",
      average: avg,
      max: max,
      min: min,
      readings: readings,
    ));
  });

  return result;
}

class History extends StatelessWidget {
  const History({super.key});

  @override
  Widget build(BuildContext context) {
    final health = Provider.of<Health>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: const Text("Health History", style: TextStyle(color: BabyCareColors.secondGreen, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTemperatureChart(health),
            const SizedBox(height: 24),
            _buildHeartChart(context, health),
            const SizedBox(height: 24),
            _buildO2Chart(health),
            const SizedBox(height: 40), // مسافة إضافية في الأسفل
          ],
        ),
      ),
    );
  }

  static Widget _rotatedLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: RotatedBox(
        quarterTurns: 1,
        child: Text(text, style: const TextStyle(fontSize: 9, color: Colors.grey)),
      ),
    );
  }

  // 🌡 رسوم بيانية للحرارة
  Widget _buildTemperatureChart(Health health) {
    final readings = health.tempFull;
    return _chartContainer(
      title: "Temperature History",
      subtitle: "Last 7 days (Daily checkups)",
      color: const Color(0xFFE57373),
      gradientColor: const Color(0xFFFFCDD2),
      minY: 34,
      maxY: 42,
      spots: readings.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.value)).toList(),
      bottomTitlesWidget: (value, _) {
        final i = value.toInt();
        if (i >= readings.length || i % 4 != 0) return const SizedBox.shrink();
        final t = readings[i].time;
        return _rotatedLabel("${t.day}/${t.month}");
      },
    );
  }

  // ❤️ رسوم بيانية لنبض القلب (مع إمكانية النقر للتفاصيل)
  Widget _buildHeartChart(BuildContext context, Health health) {
    final List<DayHeartRateSummary> summaries = processHeartRateReadings(health.heartRateFull);

    return _chartContainer(
      title: "Heart Rate",
      subtitle: "Daily Average (Tap for 24h details)",
      color: BabyCareColors.blueColors,
      gradientColor: BabyCareColors.containersColors,
      minY: 40,
      maxY: 180,
      spots: summaries.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.average)).toList(),
      bottomTitlesWidget: (value, _) {
        final i = value.toInt();
        if (i >= summaries.length || i % 2 != 0) return const SizedBox.shrink();
        return _rotatedLabel(summaries[i].dayLabel);
      },
      onTap: (index) {
        if (index >= summaries.length) return;
        final s = summaries[index];
        _showDayDetail(context, s.dayLabel, s.average, s.max, s.min, s.readings);
      },
    );
  }

  // 🫁 رسوم بيانية للتنفس
  Widget _buildO2Chart(Health health) {
    final readings = health.o2Full;
    return _chartContainer(
      title: "Breathing Rate",
      subtitle: "Daily monitoring",
      color: BabyCareColors.normalGreen,
      gradientColor: BabyCareColors.reminderColors,
      minY: 10,
      maxY: 60,
      spots: readings.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.value)).toList(),
      bottomTitlesWidget: (value, _) {
        final i = value.toInt();
        if (i >= readings.length || i % 2 != 0) return const SizedBox.shrink();
        final t = readings[i].time;
        return _rotatedLabel("${t.day}/${t.month}");
      },
    );
  }

  void _showDayDetail(BuildContext context, String dayLabel, double avg, double max, double min, List<Reading> readings) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DayDetailSheet(dayLabel: dayLabel, avg: avg, max: max, min: min, readings: readings),
    );
  }

  Widget _chartContainer({
    required String title,
    required String subtitle,
    required Color color,
    required Color gradientColor,
    required double minY,
    required double maxY,
    required List<FlSpot> spots,
    required Widget Function(double, TitleMeta) bottomTitlesWidget,
    void Function(int)? onTap,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                ],
              ),
              if (onTap != null) Icon(Icons.touch_app, size: 18, color: color.withOpacity(0.6)),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                minY: minY,
                maxY: maxY,
                gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.withOpacity(0.1), strokeWidth: 1)),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40, getTitlesWidget: bottomTitlesWidget)),
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30, getTitlesWidget: (v, _) => Text(v.toInt().toString(), style: const TextStyle(fontSize: 10, color: Colors.grey)))),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: color,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [color.withOpacity(0.2), color.withOpacity(0)]),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchCallback: (event, response) {
                    if (onTap != null && event is FlTapUpEvent && response?.lineBarSpots != null) {
                      onTap(response!.lineBarSpots!.first.x.toInt());
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// الـ Bottom Sheet لعرض تفاصيل اليوم (نبض القلب)
// ─────────────────────────────────────────────
class _DayDetailSheet extends StatelessWidget {
  final String dayLabel;
  final double avg;
  final double max;
  final double min;
  final List<Reading> readings;

  const _DayDetailSheet({required this.dayLabel, required this.avg, required this.max, required this.min, required this.readings});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
          const SizedBox(height: 20),
          Text("Details for $dayLabel", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _statTile("Avg", avg.toInt().toString(), Colors.blue),
              _statTile("Max", max.toInt().toString(), Colors.red),
              _statTile("Min", min.toInt().toString(), Colors.orange),
            ],
          ),
          const SizedBox(height: 20),
          // عرض القراءات كقائمة بسيطة
          SizedBox(
            height: 200,
            child: ListView.builder(
              itemCount: readings.length,
              itemBuilder: (context, index) {
                final r = readings[index];
                return ListTile(
                  leading: const Icon(Icons.favorite, color: Colors.redAccent, size: 20),
                  title: Text("${r.value.toInt()} bpm"),
                  trailing: Text("${r.time.hour}:${r.time.minute.toString().padLeft(2, '0')}", style: const TextStyle(color: Colors.grey)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _statTile(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}