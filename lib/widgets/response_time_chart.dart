import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/check_result.dart';
import '../theme/app_theme.dart';

/// Line chart of response time (ms) over time.
class ResponseTimeChart extends StatelessWidget {
  const ResponseTimeChart({
    super.key,
    required this.history,
    required this.last24h,
  });

  final List<CheckResult> history;
  final bool last24h;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final duration = last24h ? const Duration(hours: 24) : const Duration(days: 7);
    final from = now.subtract(duration);
    final inRange = history.where((r) => r.timestamp.isAfter(from)).toList();
    if (inRange.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.show_chart, size: 20, color: AppTheme.textSecondary),
                  const SizedBox(width: 8),
                  Text(
                    'Response Time',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.textPrimary,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const SizedBox(height: 120),
              Text(
                'No data for this period',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
            ],
          ),
        ),
      );
    }
    inRange.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    final spots = inRange.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.responseTimeMs.toDouble());
    }).toList();
    final maxY = (inRange.map((r) => r.responseTimeMs).reduce((a, b) => a > b ? a : b) * 1.2).ceil().clamp(100, 10000).toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.show_chart, size: 20, color: AppTheme.textSecondary),
                const SizedBox(width: 8),
                Text(
                  'Response Time',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.textPrimary,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 180,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: maxY / 5,
                    getDrawingHorizontalLine: (v) => FlLine(
                      color: const Color(0xFF475569),
                      strokeWidth: 0.5,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 36,
                        interval: maxY / 5,
                        getTitlesWidget: (v, meta) => Text(
                          '${v.toInt()}',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        interval: inRange.length / 6,
                        getTitlesWidget: (v, meta) {
                          final i = v.toInt().clamp(0, inRange.length - 1);
                          if (i >= inRange.length) return const SizedBox();
                          final t = inRange[i].timestamp;
                          final str = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
                          return Text(
                            str,
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: (inRange.length - 1).toDouble(),
                  minY: 0,
                  maxY: maxY,
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: AppTheme.blueAccent,
                      barWidth: 2,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppTheme.blueAccent.withValues(alpha: 0.15),
                      ),
                    ),
                  ],
                ),
                duration: const Duration(milliseconds: 200),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ms',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
