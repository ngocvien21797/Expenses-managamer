import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../models/report_summary.dart';

class ExpensePie extends StatelessWidget {
  final List<ExpenseByCategory> items;

  const ExpensePie({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final total = items.fold<double>(0, (s, e) => s + e.amount);

    if (items.isEmpty || total <= 0) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text("Chưa có dữ liệu để vẽ biểu đồ"),
        ),
      );
    }

    // top 6 + Khác
    final sorted = [...items]..sort((a, b) => b.amount.compareTo(a.amount));
    final top = sorted.take(6).toList();
    final rest = sorted.skip(6).toList();
    final restSum = rest.fold<double>(0, (s, e) => s + e.amount);

    final chartItems = <ExpenseByCategory>[
      ...top,
      if (restSum > 0)
        ExpenseByCategory(
          categoryId: -1,
          categoryName: "Khác",
          icon: "🧩",
          color: "#9CA3AF",
          amount: restSum,
        ),
    ];

    final sections = chartItems.map((e) {
      final percent = (e.amount / total) * 100;
      return PieChartSectionData(
        value: e.amount,
        title: percent >= 8 ? "${percent.toStringAsFixed(0)}%" : "",
        radius: 56,
        color: _hexToColor(e.color) ?? Colors.grey,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      );
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TITLE
            Row(
              children: const [
                Icon(Icons.pie_chart_outline, size: 20),
                SizedBox(width: 8),
                Text(
                  "Chi tiêu theo danh mục",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // CHART
            SizedBox(
              height: 220,
              child: PieChart(
                PieChartData(
                  centerSpaceRadius: 40,
                  sectionsSpace: 2,
                  sections: sections,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // LEGEND
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: chartItems.map((e) {
                final c = _hexToColor(e.color) ?? Colors.grey;
                return _LegendItem(
                  color: c,
                  text:
                      "${e.icon ?? ""} ${e.categoryName} • ${_fmtMoney(e.amount)}",
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  String _fmtMoney(double v) {
    if (v.abs() >= 1000000) return "${(v / 1000000).toStringAsFixed(1)}M";
    if (v.abs() >= 1000) return "${(v / 1000).toStringAsFixed(0)}K";
    return v.toStringAsFixed(0);
  }

  Color? _hexToColor(String? hex) {
    if (hex == null) return null;
    var h = hex.trim();
    if (h.isEmpty) return null;
    if (h.startsWith("#")) h = h.substring(1);
    if (h.length == 6) h = "FF$h";
    if (h.length != 8) return null;
    final val = int.tryParse(h, radix: 16);
    if (val == null) return null;
    return Color(val);
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String text;

  const _LegendItem({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
