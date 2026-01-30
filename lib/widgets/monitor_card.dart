import 'package:flutter/material.dart';
import '../models/monitor.dart';
import '../models/check_result.dart';
import '../theme/app_theme.dart';

class MonitorCard extends StatelessWidget {
  const MonitorCard({
    super.key,
    required this.monitor,
    required this.lastResult,
    required this.onTap,
    required this.onPause,
    required this.onDelete,
  });

  final Monitor monitor;
  final CheckResult? lastResult;
  final VoidCallback onTap;
  final VoidCallback onPause;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final up = lastResult?.success ?? false;
    final slow = up && (lastResult!.responseTimeMs >= 1000);
    final statusColor = up ? (slow ? AppTheme.amberSlow : AppTheme.greenUp) : AppTheme.redDown;
    final statusCode = lastResult?.statusCode ?? 0;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  up ? Icons.check_circle : Icons.error,
                  color: statusColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      monitor.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      monitor.url,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        _badge('${monitor.intervalSeconds}s', context),
                        if (statusCode > 0) _badge('$statusCode', context),
                        if (lastResult?.message != null &&
                            (lastResult!.message ?? '').isNotEmpty)
                          _badge(lastResult!.message!, context),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.bar_chart),
                onPressed: onTap,
                tooltip: 'View details',
              ),
              IconButton(
                icon: Icon(monitor.enabled ? Icons.pause : Icons.play_arrow),
                onPressed: onPause,
                tooltip: monitor.enabled ? 'Pause' : 'Resume',
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: onDelete,
                tooltip: 'Delete',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge(String text, BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF475569)),
      ),
      child: Text(
        text.length > 20 ? '${text.substring(0, 20)}...' : text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppTheme.textSecondary,
            ),
      ),
    );
  }
}
