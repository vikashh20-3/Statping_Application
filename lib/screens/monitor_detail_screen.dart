import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/monitors_provider.dart';
import '../models/monitor.dart';
import '../models/check_result.dart';
import '../theme/app_theme.dart';
import '../widgets/uptime_timeline.dart';
import '../widgets/response_time_chart.dart';
import '../widgets/status_codes_chart.dart';

class MonitorDetailScreen extends StatefulWidget {
  const MonitorDetailScreen({super.key, required this.monitor});

  final Monitor monitor;

  @override
  State<MonitorDetailScreen> createState() => _MonitorDetailScreenState();
}

class _MonitorDetailScreenState extends State<MonitorDetailScreen> {
  bool _last24h = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MonitorsProvider>().loadHistory(widget.monitor.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: null,
      ),
      body: Consumer<MonitorsProvider>(
        builder: (context, provider, _) {
          final result = provider.lastResult(widget.monitor.id);
          final history = provider.history(widget.monitor.id);
          final m = widget.monitor;
          final up = result?.success ?? false;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: up ? AppTheme.greenUp : AppTheme.redDown,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.name,
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.textPrimary,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                m.url,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.textSecondary,
                                    ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        FilterChip(
                          label: const Text('Last 24 Hours'),
                          selected: _last24h,
                          onSelected: (v) => setState(() => _last24h = true),
                        ),
                        FilterChip(
                          label: const Text('Last 7 Days'),
                          selected: !_last24h,
                          onSelected: (v) => setState(() => _last24h = false),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _statsGrid(history, m.id),
                const SizedBox(height: 24),
                UptimeTimeline(history: history, last24h: _last24h),
                const SizedBox(height: 24),
                ResponseTimeChart(history: history, last24h: _last24h),
                const SizedBox(height: 24),
                StatusCodesChart(history: history),
                const SizedBox(height: 24),
                _incidentSection(history),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statsGrid(List<CheckResult> history, String monitorId) {
    final now = DateTime.now();
    final duration = _last24h ? const Duration(hours: 24) : const Duration(days: 7);
    final from = now.subtract(duration);
    final inRange = history.where((r) => r.timestamp.isAfter(from)).toList();
    final total = inRange.length;
    final success = inRange.where((r) => r.success).length;
    final uptime = total > 0 ? (success / total * 100) : 0.0;
    final avgMs = total > 0
        ? inRange.map((r) => r.responseTimeMs).reduce((a, b) => a + b) / total
        : 0.0;
    final downtimeCount = inRange.where((r) => !r.success).length;

    final cards = [
      _statCard('Uptime', '${uptime.toStringAsFixed(1)}%', uptime >= 99 ? AppTheme.greenUp : AppTheme.redDown),
      _statCard('Average Response', '${avgMs.toStringAsFixed(0)}ms', AppTheme.textPrimary),
      _statCard('Total Checks', '$total', AppTheme.textPrimary),
      _statCard('Incidents', '$downtimeCount', downtimeCount == 0 ? AppTheme.greenUp : AppTheme.redDown),
      _statCard('Downtime', '$downtimeCount checks', AppTheme.textPrimary),
      _statCard('Success Rate', '${uptime.toStringAsFixed(1)}%', uptime >= 99 ? AppTheme.greenUp : AppTheme.redDown),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.8,
      children: cards,
    );
  }

  Widget _statCard(String label, String value, Color valueColor) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: valueColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _incidentSection(List<CheckResult> history) {
    final failures = history.where((r) => !r.success).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.history, size: 20, color: AppTheme.textSecondary),
            const SizedBox(width: 8),
            Text(
              'Incident History',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.textPrimary,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: failures.isEmpty
                ? Column(
                    children: [
                      Icon(Icons.check_circle, size: 48, color: AppTheme.greenUp),
                      const SizedBox(height: 12),
                      Text(
                        'No incidents recorded',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                    ],
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: failures.length > 20 ? 20 : failures.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (context, i) {
                      final r = failures[i];
                      return ListTile(
                        leading: Icon(Icons.error, color: AppTheme.redDown, size: 20),
                        title: Text(
                          r.message ?? 'HTTP ${r.statusCode}',
                          style: const TextStyle(fontSize: 14),
                        ),
                        subtitle: Text(
                          DateFormat.yMd().add_Hm().format(r.timestamp),
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
