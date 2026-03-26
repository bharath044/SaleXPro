import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/dashboard_model.dart';

class TicketPieChart extends StatefulWidget {
  final List<TicketStatusModel> data;
  const TicketPieChart({super.key, required this.data});

  @override
  State<TicketPieChart> createState() => _TicketPieChartState();
}

class _TicketPieChartState extends State<TicketPieChart> {
  int touchedIndex = -1;

  static const colors = [
    AppColors.warning,
    AppColors.primary,
    AppColors.info,
    AppColors.success,
    AppColors.error,
  ];

  static const statusLabels = {
    'open': 'Open',
    'assigned': 'Assigned',
    'in_progress': 'In Progress',
    'resolved': 'Resolved',
    'closed': 'Closed',
  };

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) return const SizedBox.shrink();
    final total = widget.data.fold<int>(0, (a, b) => a + b.count);

    return Row(
      children: [
        Expanded(
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        response?.touchedSection == null) {
                      touchedIndex = -1;
                    } else {
                      touchedIndex = response!.touchedSection!.touchedSectionIndex;
                    }
                  });
                },
              ),
              sections: List.generate(widget.data.length, (i) {
                final isTouched = i == touchedIndex;
                final d = widget.data[i];
                final pct = total > 0 ? (d.count / total * 100) : 0;
                return PieChartSectionData(
                  color: colors[i % colors.length],
                  value: d.count.toDouble(),
                  title: '${pct.toStringAsFixed(0)}%',
                  radius: isTouched ? 70 : 58,
                  titleStyle: const TextStyle(
                    fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                );
              }),
              centerSpaceRadius: 36,
              sectionsSpace: 3,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(widget.data.length, (i) {
            final d = widget.data[i];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Container(
                  width: 10, height: 10,
                  decoration: BoxDecoration(
                    color: colors[i % colors.length],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${statusLabels[d.status] ?? d.status} (${d.count})',
                  style: const TextStyle(fontSize: 11, color: AppColors.textPrimary),
                ),
              ]),
            );
          }),
        ),
      ],
    );
  }
}
