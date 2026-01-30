import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/monitors_provider.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Refresh Now'),
              subtitle: const Text('Run checks for all monitors immediately'),
              onTap: () async {
                await context.read<MonitorsProvider>().refreshNow();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Refresh started')),
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.notifications_active),
              title: const Text('Notification permissions'),
              subtitle: const Text('Allow alerts when a site goes down'),
              onTap: () async {
                final granted = await NotificationService().requestPermissions();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        granted
                            ? 'Notifications allowed'
                            : 'Please enable notifications in system settings',
                      ),
                    ),
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Statping runs checks at the interval you set for each monitor. '
            'When a website goes down, you\'ll get a high-priority notification '
            'with sound and vibration. Open the app to clear the alert. '
            'For best reliability, keep the app in the background (don\'t force-close).',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}
