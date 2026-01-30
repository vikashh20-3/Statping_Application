import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/monitors_provider.dart';
import '../models/monitor.dart';
import '../theme/app_theme.dart';
import 'add_monitor_screen.dart';
import 'monitor_detail_screen.dart';
import 'settings_screen.dart';
import 'about_screen.dart';
import '../widgets/monitor_card.dart';

class MonitorsScreen extends StatelessWidget {
  const MonitorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            _logo(),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Statping',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                ),
                Text(
                  'Website Monitor',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
            child: const Text('Monitors'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AddMonitorScreen()),
            ),
            child: const Text('Add New'),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'settings') {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              } else if (value == 'about') {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AboutScreen()),
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'settings', child: Text('Settings')),
              const PopupMenuItem(value: 'about', child: Text('About')),
            ],
          ),
        ],
      ),
      body: Consumer<MonitorsProvider>(
        builder: (context, provider, _) {
          if (provider.loading && provider.monitors.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.error != null && provider.monitors.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(provider.error!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => provider.refreshNow(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          final list = provider.monitors;
          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.monitor_heart_outlined,
                      size: 64, color: AppTheme.textSecondary),
                  const SizedBox(height: 16),
                  Text(
                    'No monitors yet',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.textPrimary,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap Add New to monitor your first website',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AddMonitorScreen()),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Add New Monitor'),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => provider.refreshNow(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final m = list[index];
                final result = provider.lastResult(m.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: MonitorCard(
                    monitor: m,
                    lastResult: result,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MonitorDetailScreen(monitor: m),
                      ),
                    ),
                    onPause: () => provider.setMonitorEnabled(
                      m.id,
                      !m.enabled,
                    ),
                    onDelete: () => _confirmDelete(context, provider, m),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _logo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 4, height: 20, decoration: const BoxDecoration(color: AppTheme.redDown, borderRadius: BorderRadius.all(Radius.circular(2)))),
        const SizedBox(width: 2),
        Container(width: 4, height: 20, decoration: const BoxDecoration(color: AppTheme.greenUp, borderRadius: BorderRadius.all(Radius.circular(2)))),
        const SizedBox(width: 2),
        Container(width: 4, height: 20, decoration: const BoxDecoration(color: AppTheme.blueAccent, borderRadius: BorderRadius.all(Radius.circular(2)))),
      ],
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    MonitorsProvider provider,
    Monitor m,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete monitor?'),
        content: Text('Remove "${m.name}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete', style: TextStyle(color: AppTheme.redDown)),
          ),
        ],
      ),
    );
    if (ok == true) await provider.deleteMonitor(m.id);
  }
}
