import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class AttendanceChart extends StatelessWidget {
  final int presentCount;
  final int absentCount;

  const AttendanceChart({super.key, required this.presentCount, required this.absentCount});

  @override
  Widget build(BuildContext context) {
    int total = presentCount + absentCount;
    if (total == 0) {
      return const Center(child: Text("No attendance data available."));
    }

    double presentPct = (presentCount / total) * 100;
    double absentPct = (absentCount / total) * 100;

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        sections: [
          PieChartSectionData(
            color: Colors.teal,
            value: presentPct,
            title: '${presentPct.toStringAsFixed(1)}%',
            radius: 50,
            titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          PieChartSectionData(
            color: Colors.redAccent,
            value: absentPct,
            title: '${absentPct.toStringAsFixed(1)}%',
            radius: 50,
            titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
