import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// تعريف نوع الرسم البياني
enum ChartType { weight, height }

class GrowthChart extends StatelessWidget {
  final bool isBoy;
  final double? currentAge;
  final double? currentValue; // القيمة الحالية (سواء وزن أو طول)
  final ChartType chartType; // نوع الرسم المطلوب

  const GrowthChart({
    super.key,
    required this.isBoy,
    this.currentAge,
    this.currentValue,
    required this.chartType, // مطلوب تحديد النوع
  });

  @override
  Widget build(BuildContext context) {
    final Color lineColor = isBoy ? Colors.blue : Colors.pink;
    final Color dotColor = isBoy ? Colors.blue[800]! : Colors.pink[800]!;

    // إعدادات متغيرة حسب نوع الرسم
    String title = "";
    String yAxisUnit = "";
    double maxY = 0;
    double minY = 0;
    List<FlSpot> whoStandardData = [];

    if (chartType == ChartType.weight) {
      // --- إعدادات الوزن ---
      title = isBoy ? "Weight for Age (Boys)" : "Weight for Age (Girls)";
      yAxisUnit = "kg";
      minY = 0;
      maxY = 14; // أقصى وزن للسنة الأولى تقريباً
      // بيانات تجريبية لمتوسط الوزن (WHO)
      whoStandardData = const [
        FlSpot(0, 3.3),
        FlSpot(2, 5.6),
        FlSpot(4, 7.0),
        FlSpot(6, 7.9),
        FlSpot(8, 8.6),
        FlSpot(10, 9.2),
        FlSpot(12, 9.6)
      ];
    } else {
      // --- إعدادات الطول ---
      title = isBoy ? "Height for Age (Boys)" : "Height for Age (Girls)";
      yAxisUnit = "cm";
      minY = 45; // نبدأ من 45 سم لأن الطول لا يبدأ من صفر
      maxY = 80; // أقصى طول للسنة الأولى تقريباً
      // بيانات تجريبية لمتوسط الطول (WHO)
      whoStandardData = const [
        FlSpot(0, 50.0),
        FlSpot(2, 58.0),
        FlSpot(4, 64.0),
        FlSpot(6, 68.0),
        FlSpot(8, 71.0),
        FlSpot(10, 73.5),
        FlSpot(12, 76.0)
      ];
    }

    // نقطة طفلنا الحالية
    List<FlSpot> childPoints = [];
    if (currentAge != null && currentValue != null) {
      childPoints = [FlSpot(currentAge!, currentValue!)];
    }

    return Container(
      height: 300,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // عنوان الرسم البياني
          Text(
            title,
            style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.teal[800]),
          ),
          const SizedBox(height: 25),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: chartType == ChartType.weight
                      ? 2
                      : 5, // فواصل مختلفة للطول عن الوزن
                  getDrawingHorizontalLine: (value) =>
                      FlLine(color: Colors.grey[100], strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                        showTitles: true,
                        interval: 2,
                        getTitlesWidget: (val, meta) => Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text('${val.toInt()}m',
                                  style: TextStyle(
                                      fontSize: 11, color: Colors.grey[600])),
                            )),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                        showTitles: true,
                        // فواصل المحور الصادي حسب النوع
                        interval: chartType == ChartType.weight ? 2 : 5,
                        reservedSize: 35,
                        getTitlesWidget: (val, meta) => Text(
                            '${val.toInt()}$yAxisUnit',
                            style: TextStyle(
                                fontSize: 11, color: Colors.grey[600]))),
                  ),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                minX: 0, maxX: 12,
                minY: minY, maxY: maxY, // استخدام الحدود الديناميكية
                lineBarsData: [
                  // 1. خط المتوسط العالمي (أخضر)
                  LineChartBarData(
                    spots: whoStandardData,
                    isCurved: true,
                    color: Colors.green.withOpacity(0.3),
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                  ),

                  // 2. نقطة طفلك الحالية
                  if (childPoints.isNotEmpty)
                    LineChartBarData(
                      spots: childPoints,
                      color: dotColor,
                      barWidth: 0,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 7,
                            color: dotColor,
                            strokeWidth: 3,
                            strokeColor: Colors.white,
                          );
                        },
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
