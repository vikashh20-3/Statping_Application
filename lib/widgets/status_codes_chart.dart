import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/check_result.dart';
import '../theme/app_theme.dart';

/// Donut chart: success (e.g. 200) vs error status codes.
class StatusCodesChart extends StatelessWidget {
  const StatusCodesChart({super.key, required this.history});

  final List<CheckResult> history;

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.pie_chart_outline, size: 20, color: AppTheme.textSecondary),
                  const SizedBox(width: 8),
                  Text(
                    'Status Codes',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.textPrimary,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'No data yet',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
            ],
          ),
        ),
      );
    }
    final success = history.where((r) => r.success).length;
    final error = history.length - success;
    final sections = <PieChartSectionData>[];
    if (success > 0) {
      sections.add(
        PieChartSectionData(
          value: success.toDouble(),
          color: AppTheme.greenUp,
          title: '$success',
          radius: 32,
          titleStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      );
    }
    if (error > 0) {
      sections.add(
        PieChartSectionData(
          value: error.toDouble(),
          color: AppTheme.redDown,
          title: '$error',
          radius: 32,
          titleStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      );
    }
    if (sections.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.pie_chart_outline, size: 20, color: AppTheme.textSecondary),
                const SizedBox(width: 8),
                Text(
                  'Status Codes',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.textPrimary,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 100,
                  height: 100,
                  child: PieChart(
                    PieChartData(
                      sections: sections,
                      sectionsSpace: 2,
                      centerSpaceRadius: 28,
                    ),
                    duration: const Duration(milliseconds: 200),
                  ),
                ),
                const SizedBox(width: 24),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(
                            color: AppTheme.greenUp,
                            shape: BoxShape.rectangle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('200', style: TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(
                            color: AppTheme.redDown,
                            shape: BoxShape.rectangle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('Error', style: TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
