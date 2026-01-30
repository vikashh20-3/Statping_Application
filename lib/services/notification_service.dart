import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

/// Shows high-priority notifications when monitors go down. Uses default system sound
/// and can repeat until the user opens the app.
class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;

  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  Uri? _defaultSoundUri;

  static const String _channelId = 'statping_downtime_sound';
  static const String _channelName = 'Site Down Alerts';

  static const _defaultSoundChannel = MethodChannel('com.example.statping/notifications');

  Future<Uri?> _getDefaultNotificationSoundUri() async {
    if (_defaultSoundUri != null) return _defaultSoundUri;
    if (!Platform.isAndroid) return null;
    try {
      final String? uri = await _defaultSoundChannel.invokeMethod('getDefaultNotificationSoundUri');
      if (uri != null && uri.isNotEmpty) {
        _defaultSoundUri = Uri.parse(uri);
        return _defaultSoundUri;
      }
    } catch (_) {}
    return null;
  }

  Future<void> init() async {
    if (_initialized) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestSoundPermission: true,
      requestBadgePermission: true,
    );
    const initSettings = InitializationSettings(android: android, iOS: ios);
    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onSelect,
    );
    if (Platform.isAndroid) {
      final soundUri = await _getDefaultNotificationSoundUri();
      final channel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: 'Alerts when a monitored website is down',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        enableLights: true,
        showBadge: true,
        sound: soundUri != null ? UriAndroidNotificationSound(soundUri.toString()) : null,
      );
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }
    _initialized = true;
  }

  void _onSelect(NotificationResponse response) {
    // App opens when user taps notification.
  }

  Future<bool> requestPermissions() async {
    await init();
    if (Platform.isAndroid) {
      final status = await Permission.notification.request();
      return status.isGranted;
    }
    if (Platform.isIOS) {
      final granted = await _plugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, sound: true, badge: true);
      return granted ?? false;
    }
    return true;
  }

  /// Call when app becomes visible to clear "down" notifications and stop ongoing alerts.
  Future<void> clearDownNotifications() async {
    await init();
    await _plugin.cancel(0);
    await _plugin.cancel(1);
    for (int id = 100; id < 1000; id++) {
      await _plugin.cancel(id);
    }
  }

  /// Show a high-priority notification that site [name] is down.
  /// Use [repeatId] to show again (new ID so sound plays again); pass null for first alert.
  Future<void> notifyDown(
    String monitorId,
    String name,
    String? message, {
    int? repeatId,
  }) async {
    await init();
    // Use a unique ID for repeats so each notification plays sound again
    final notificationId = repeatId ?? 0;
    final soundUri = Platform.isAndroid ? await _getDefaultNotificationSoundUri() : null;
    final android = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Alerts when a monitored website is down',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      enableVibration: true,
      fullScreenIntent: true,
      visibility: NotificationVisibility.public,
      ongoing: false,
      autoCancel: true,
      sound: soundUri != null ? UriAndroidNotificationSound(soundUri.toString()) : null,
      styleInformation: const BigTextStyleInformation(''),
    );
    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
      presentBadge: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    );
    final details = NotificationDetails(android: android, iOS: ios);
    final body = message != null && message.isNotEmpty
        ? '$name is down: $message'
        : '$name is down or unreachable. Open Statping to check.';
    await _plugin.show(
      notificationId,
      'Statping: $name is DOWN',
      body,
      details,
      payload: monitorId,
    );
  }

  /// Show recovery notification (lower priority).
  Future<void> notifyRecovered(String name) async {
    await init();
    const android = AndroidNotificationDetails(
      _channelId,
      _channelName,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.active,
    );
    const details = NotificationDetails(android: android, iOS: ios);
    await _plugin.show(
      1,
      'Statping: $name is back up',
      '$name is responding again.',
      details,
    );
  }
}
