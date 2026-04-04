import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/Health_provider.dart';
import 'package:babycare/core/colors.dart';


enum DateRangeType { today, last7, last30 }

class History extends StatefulWidget {
  const History({super.key});

  @override
  State<History> createState() => _HistoryState();
}

class _HistoryState extends State<History> {
  // المتغير الذي يخزن النطاق الزمني المختار حاليا
  DateRangeType _selectedRange = DateRangeType.today;
 @override
 // جلب البيانات عند تحميل الصفحة بناءً على النطاق الزمني الافتراضي
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _fetchData();
  });
}

void _fetchData() {
  final health = context.read<Health>();
  final now = DateTime.now();

  switch (_selectedRange) {
    case DateRangeType.today:
      health.fetchByDateRange(
        startDate: now.toIso8601String().split('T')[0],
        endDate: now.toIso8601String().split('T')[0],
      );
      break;
    case DateRangeType.last7:
      health.fetchByDateRange(
        startDate: now.subtract(const Duration(days: 7))
            .toIso8601String().split('T')[0],
        endDate: now.toIso8601String().split('T')[0],
      );
      break;
    case DateRangeType.last30:
      health.fetchByDateRange(
        startDate: now.subtract(const Duration(days: 30))
            .toIso8601String().split('T')[0],
        endDate: now.toIso8601String().split('T')[0],
      );
      break;
  }
}
  // ─── Filter list based on selected range ─────────────────────────────────
  List<double> _filterValues(List<double> values) {
    if (values.isEmpty) return []; // إذا لم توجد بيانات يتم إرجاع قائمة فارغة
    switch (_selectedRange) {
      case DateRangeType.today:
        return values.length > 24 ? values.sublist(values.length - 24) : values;
      case DateRangeType.last7:
        return values.length > 7 ? values.sublist(values.length - 7) : values;
      case DateRangeType.last30:
        return values;
    }
  }

  // ─── X-axis labels based on range ────────────────────────────────────────
  List<String> _getXLabels(int count) {
    final now = DateTime.now();
    switch (_selectedRange) {
      case DateRangeType.today:// في حالة اليوم يتم عرض الساعات
        return List.generate(count, (i) {
          final hour = (i * (24 / count.clamp(1, 24))).round() % 24;
          return '${hour.toString().padLeft(2, '0')}:00';
        });
      case DateRangeType.last7:// في حالة آخر 7 أيام يتم عرض أسماء الأيام
        return List.generate(count, (i) {
          final day = now.subtract(Duration(days: count - 1 - i));
          const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
          return names[day.weekday - 1];
        });
      case DateRangeType.last30:// في حالة آخر 30 يوم يتم عرض الشهر واليوم
        return List.generate(count, (i) {
          final day = now.subtract(Duration(days: count - 1 - i));
          const months = [
            'Jan','Feb','Mar','Apr','May','Jun',
            'Jul','Aug','Sep','Oct','Nov','Dec'
          ];
          return '${months[day.month - 1]} ${day.day}';
        });
    }
  }

  // ─── Convert values to FlSpot list ───────────────────────────────────────
  List<FlSpot> _buildSpots(List<double> values) {
    if (values.isEmpty) return [const FlSpot(0, 0)];
    return values.asMap().entries
        .map((e) => FlSpot(e.key.toDouble(), e.value))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    // جلب بيانات الصحة من Provider
    final health = Provider.of<Health>(context);

    // تصفية البيانات حسب النطاق الزمني المختار
    final tempValues   = _filterValues(health.tempHistory);
    final heartValues  = _filterValues(health.heartRateHistory);
    final breathValues = _filterValues(health.breathingHistory);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),// لون خلفية الصفحة

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Date Range Selector ──────────────────────────────────────
            _buildDateRangeSection(),

            const SizedBox(height: 24),

            // ── Temperature Chart ────────────────────────────────────────
            _buildChartSection(
              title: 'Temperature (°C)',
              values: tempValues,
              color: Color(0xFFE57373),
              gradientColor: const Color(0xFFFFCDD2),
              minY: 35.0,
              maxY: 42.0,
              interval: 1.0,
            ),

            const SizedBox(height: 24),

            // ── Heart Rate Chart ─────────────────────────────────────────
            _buildChartSection(
              title: 'Heart Rate (bpm)',
              values: heartValues,
              color: BabyCareColors.blueColors,
              gradientColor: const Color(0xFFBBDEFB),
              minY: 50.0,
              maxY: 140.0,
              interval: 10,
            ),

            const SizedBox(height: 24),

            // ── O2 Chart ─────────────────────────────────────────────────
            _buildChartSection(
              title: 'O2 Rate (%)',
              values: breathValues,
              color: BabyCareColors.normalGreen,
              gradientColor: const Color(0xFFC8E6C9),
              minY: 85.0,
              maxY: 100.0,
              interval: 5,
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ─── Date Range Section ───────────────────────────────────────────────────
  Widget _buildDateRangeSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Date Range',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: BabyCareColors.secondGreen,
            ),
          ),
          const SizedBox(height: 8),
          // أزرار اختيار النطاق
          Row(
            children: [
              _rangeChip('Today',        DateRangeType.today),
              const SizedBox(width: 6),
              _rangeChip('Last 7 Days',  DateRangeType.last7),
              const SizedBox(width: 6),
              _rangeChip('Last 30 Days', DateRangeType.last30),
            ],
          ),
        ],
      ),
    );
  }
  // إنشاء زر لاختيار النطاق الزمني
  Widget _rangeChip(String label, DateRangeType type) {
    final bool isSelected = _selectedRange == type;
    return GestureDetector(
     onTap: () {
       setState(() => _selectedRange = type);
       _fetchData();
     },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFD6E8FF)
              : const Color(0xFFF0F2F5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF4A90D9)
                : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected
                ? const Color(0xFF1565C0)
                : const Color(0xFF5C6070),
          ),
        ),
      ),
    );
  }

  // ─── Chart Section ────────────────────────────────────────────────────────
  Widget _buildChartSection({
    required String title,
    required List<double> values,
    required Color color,
    required Color gradientColor,
    required double minY,
    required double maxY,
    required double interval,
  }) {
    final spots    = _buildSpots(values);
    final xLabels  = _getXLabels(values.length);
    final bool isEmpty = values.isEmpty;

    // Show max 5 x-axis labels to avoid crowding
    final int labelStep = (values.length / 5).ceil().clamp(1, 999);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 12),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A2E),
              ),
            ),
          ),

          isEmpty
              ? SizedBox(
            height: 200,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.show_chart,
                      color: Colors.grey.shade300, size: 48),
                  const SizedBox(height: 8),
                  Text(
                    'No data yet',
                    style: TextStyle(
                        color: Colors.grey.shade400, fontSize: 13),
                  ),
                ],
              ),
            ),
          )
              : SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                minY: minY,
                maxY: maxY,
                clipData: FlClipData.all(),

                // ── Grid ──────────────────────────────────────
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: true,
                  horizontalInterval: interval,
                  verticalInterval: labelStep.toDouble(),
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: const Color(0xFFE8ECF0),
                    strokeWidth: 1,
                  ),
                  getDrawingVerticalLine: (_) => FlLine(
                    color: const Color(0xFFE8ECF0),
                    strokeWidth: 1,
                  ),
                ),

                // ── Border ────────────────────────────────────
                borderData: FlBorderData(
                  show: true,
                  border: Border(
                    bottom: BorderSide(
                        color: Colors.grey.shade300, width: 1),
                    left: BorderSide(
                        color: Colors.grey.shade300, width: 1),
                    right: const BorderSide(color: Colors.transparent),
                    top: const BorderSide(color: Colors.transparent),
                  ),
                ),

                // ── Axis Titles ───────────────────────────────
                titlesData: FlTitlesData(
                  // Y-axis — show values on the left
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 44,
                      interval: interval,
                      getTitlesWidget: (value, _) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Text(
                          value.toStringAsFixed(
                              value % 1 == 0 ? 0 : 1),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF8A94A6),
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ),
                  ),
                  // X-axis — show date/time labels on the bottom
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: 1,
                      getTitlesWidget: (value, _) {
                        final index = value.toInt();
                        if (index < 0 || index >= xLabels.length) {
                          return const SizedBox.shrink();
                        }
                        if (index % labelStep != 0) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            xLabels[index],
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF8A94A6),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),

                // ── Line ──────────────────────────────────────
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.35,
                    color: color,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, _, __, ___) =>
                          FlDotCirclePainter(
                            radius: 3,
                            color: Colors.white,
                            strokeWidth: 2,
                            strokeColor: color,
                          ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          gradientColor.withOpacity(0.5),
                          gradientColor.withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],

                // ── Touch Tooltip ─────────────────────────────
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (touchedSpot) => const Color(0xFF1A1A2E),
                    getTooltipItems: (spots) => spots
                        .map((s) => LineTooltipItem(
                      s.y.toStringAsFixed(1),
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ))
                        .toList(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}