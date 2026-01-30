import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'providers/monitors_provider.dart';
import 'theme/app_theme.dart';
import 'screens/monitors_screen.dart';
import 'services/notification_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterForegroundTask.initCommunicationPort();
  FlutterForegroundTask.init(
    androidNotificationOptions: AndroidNotificationOptions(
      channelId: 'statping_foreground',
      channelName: 'Statping Monitor',
      channelDescription:
          'Statping is monitoring your sites in the background.',
      onlyAlertOnce: true,
    ),
    iosNotificationOptions: const IOSNotificationOptions(
      showNotification: false,
      playSound: false,
    ),
    foregroundTaskOptions: ForegroundTaskOptions(
      eventAction: ForegroundTaskEventAction.repeat(30000),
      autoRunOnBoot: true,
      autoRunOnMyPackageReplaced: true,
      allowWakeLock: true,
      allowWifiLock: true,
    ),
  );
  runApp(const StatpingApp());
}

class StatpingApp extends StatelessWidget {
  const StatpingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MonitorsProvider(),
      child: MaterialApp(
        title: 'Statping',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const _StatpingHome(),
      ),
    );
  }
}

class _StatpingHome extends StatefulWidget {
  const _StatpingHome();

  @override
  State<_StatpingHome> createState() => _StatpingHomeState();
}

class _StatpingHomeState extends State<_StatpingHome>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _requestPermissionsAndInit();
      _addTaskDataCallback();
    });
  }

  @override
  void dispose() {
    FlutterForegroundTask.removeTaskDataCallback(_onReceiveTaskData);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _requestPermissionsAndInit() async {
    final notificationPermission =
        await FlutterForegroundTask.checkNotificationPermission();
    if (notificationPermission != NotificationPermission.granted) {
      await FlutterForegroundTask.requestNotificationPermission();
    }
    await NotificationService().requestPermissions();
    if (Platform.isAndroid) {
      if (!await FlutterForegroundTask.isIgnoringBatteryOptimizations) {
        await FlutterForegroundTask.requestIgnoreBatteryOptimization();
      }
    }
  }

  void _onReceiveTaskData(Object data) {
    if (data is! Map<String, dynamic>) return;
    final down = data['down'] as List<dynamic>?;
    if (down == null || down.isEmpty) return;
    final notifications = NotificationService();
    for (final e in down) {
      if (e is Map<String, dynamic>) {
        final id = e['id'] as String? ?? '';
        final name = e['name'] as String? ?? 'Site';
        final message = e['message'] as String?;
        notifications.notifyDown(id, name, message);
      }
    }
  }

  void _addTaskDataCallback() {
    FlutterForegroundTask.addTaskDataCallback(_onReceiveTaskData);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<MonitorsProvider>().clearDownNotifications();
    }
  }

  @override
  Widget build(BuildContext context) {
    return const MonitorsScreen();
  }
}
