import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 6, height: 28, decoration: const BoxDecoration(color: AppTheme.redDown, borderRadius: BorderRadius.all(Radius.circular(2)))),
                  const SizedBox(width: 4),
                  Container(width: 6, height: 28, decoration: const BoxDecoration(color: AppTheme.greenUp, borderRadius: BorderRadius.all(Radius.circular(2)))),
                  const SizedBox(width: 4),
                  Container(width: 6, height: 28, decoration: const BoxDecoration(color: AppTheme.blueAccent, borderRadius: BorderRadius.all(Radius.circular(2)))),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Statping',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Website Monitor',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
              const SizedBox(height: 24),
              Text(
                'Monitor your websites and get notified when they go down. '
                'Add URLs, set expected status codes and keywords, choose ping intervals, '
                'and view uptime, response times, and incident history.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                'Version 1.0.0',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
