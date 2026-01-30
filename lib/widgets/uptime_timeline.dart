import 'package:flutter/material.dart';
import '../models/check_result.dart';
import '../theme/app_theme.dart';

/// Horizontal bar: segments for each check (green = up, red = down, amber = slow).
class UptimeTimeline extends StatelessWidget {
  const UptimeTimeline({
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
                  Icon(Icons.bar_chart, size: 20, color: AppTheme.textSecondary),
                  const SizedBox(width: 8),
                  Text(
                    'Uptime Timeline',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.textPrimary,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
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
    inRange.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final segmentWidth = 4.0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bar_chart, size: 20, color: AppTheme.textSecondary),
                const SizedBox(width: 8),
                Text(
                  'Uptime Timeline',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.textPrimary,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 24,
              child: Row(
                children: [
                  Text(
                    last24h ? '24 hours ago' : '7 days ago',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final count = (constraints.maxWidth / segmentWidth).floor().clamp(1, inRange.length);
                        final step = (inRange.length / count).floor().clamp(1, inRange.length);
                        final segments = <Widget>[];
                        for (int i = 0; i < count && (i * step) < inRange.length; i++) {
                          final r = inRange[i * step];
                          Color c = r.success
                              ? (r.responseTimeMs >= 1000 ? AppTheme.amberSlow : AppTheme.greenUp)
                              : AppTheme.redDown;
                          segments.add(Container(
                            width: segmentWidth - 1,
                            margin: const EdgeInsets.only(right: 1),
                            decoration: BoxDecoration(
                              color: c,
                              borderRadius: BorderRadius.circular(1),
                            ),
                          ));
                        }
                        return Row(children: segments);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Now',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
