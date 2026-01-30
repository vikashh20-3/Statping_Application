import 'dart:io';
import 'package:flutter/services.dart';

/// Starts/stops the native Android foreground service that runs HTTP checks
/// and shows notifications when sites are down. Used only on Android so
/// monitoring continues after the app is removed from recents.
class AndroidMonitorService {
  static const _channel = MethodChannel('com.example.statping/service');

  static Future<void> start() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('startMonitorService');
    } on PlatformException catch (_) {
      // Service may already be running or channel not available
    }
  }

  static Future<void> stop() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('stopMonitorService');
    } on PlatformException catch (_) {}
  }

  static Future<void> clearDownNotifications() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('clearDownNotifications');
    } on PlatformException catch (_) {}
  }
}
