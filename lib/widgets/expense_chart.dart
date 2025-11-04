import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../services/hive_service.dart';

class ExpenseChart extends StatelessWidget {
  final DateTime month;
  const ExpenseChart({super.key, required this.month});

  @override
  Widget build(BuildContext context) {
    final categoryTotals = HiveService.getCategoryTotals(month);
    final total = HiveService.getTotalByMonth(month);

    if (categoryTotals.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: Text('No data for this month')),
        ),
      );
    }

    final entries = categoryTotals.entries.toList();
    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
    ];

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Category Breakdown', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: entries.asMap().entries.map((e) {
                    final index = e.key;
                    final entry = e.value;
                    return PieChartSectionData(
                      color: colors[index % colors.length],
                      value: entry.value,
                      title: '${entry.key}\n\$${entry.value.toStringAsFixed(1)}',
                      radius: 60,
                      titleStyle: const TextStyle(fontSize: 12, color: Colors.white),
                    );
                  }).toList(),
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Total: \$${total.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}