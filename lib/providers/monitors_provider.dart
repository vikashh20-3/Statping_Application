import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import '../models/monitor.dart';
import '../models/check_result.dart';
import '../services/storage_service.dart';
import '../services/monitor_service.dart';
import '../services/notification_service.dart';
import '../services/foreground_task_handler.dart';
import '../services/android_monitor_service.dart';

/// App state: monitors, last results, history, background timer, and re-notify loop.
class MonitorsProvider with ChangeNotifier {
  MonitorsProvider() {
    _storage = StorageService();
    _monitorService = MonitorService(storage: _storage);
    _loadAndStart();
  }

  late final StorageService _storage;
  late final MonitorService _monitorService;
  final NotificationService _notifications = NotificationService();

  List<Monitor> _monitors = [];
  final Map<String, CheckResult?> _lastResult = {};
  final Map<String, List<CheckResult>> _history = {};
  Timer? _timer;
  Timer? _reNotifyTimer;
  int _reNotifyCount = 0;
  bool _loading = true;
  String? _error;

  List<Monitor> get monitors => List.unmodifiable(_monitors);
  bool get loading => _loading;
  String? get error => _error;

  CheckResult? lastResult(String monitorId) => _lastResult[monitorId];
  List<CheckResult> history(String monitorId) =>
      List.unmodifiable(_history[monitorId] ?? []);

  int get upCount =>
      _monitors.where((m) => _lastResult[m.id]?.success == true).length;
  int get downCount =>
      _monitors.where((m) => _lastResult[m.id]?.success == false).length;
  int get slowCount => _monitors
      .where((m) {
        final r = _lastResult[m.id];
        return r != null && r.success && r.responseTimeMs >= 1000;
      })
      .length;

  Future<void> _loadAndStart() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _monitors = await _storage.loadMonitors();
      for (final m in _monitors) {
        final list = await _monitorService.getHistory(m.id, limit: 1);
        if (list.isNotEmpty) _lastResult[m.id] = list.first;
        _history[m.id] = await _monitorService.getHistory(m.id);
      }
      _startTimer();
      _syncForegroundTask();
    } catch (e, st) {
      _error = e.toString();
      debugPrint('MonitorsProvider load error: $e $st');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _reNotifyTimer?.cancel();
    final enabled = _monitors.where((m) => m.enabled).toList();
    if (enabled.isEmpty) {
      _syncForegroundTask();
      return;
    }
    int intervalSeconds = enabled
        .map((m) => m.intervalSeconds)
        .reduce((a, b) => a < b ? a : b);
    if (intervalSeconds < 15) intervalSeconds = 15;
    _timer = Timer.periodic(Duration(seconds: intervalSeconds), (_) {
      _runChecks();
    });
    _runChecks();
    _reNotifyTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      _reNotifyIfDown();
    });
    _syncForegroundTask();
  }

  void _reNotifyIfDown() {
    final down = _monitors
        .where((m) =>
            m.enabled &&
            _lastResult[m.id] != null &&
            !_lastResult[m.id]!.success)
        .toList();
    if (down.isEmpty) return;
    _reNotifyCount++;
    for (var i = 0; i < down.length; i++) {
      final m = down[i];
      final r = _lastResult[m.id]!;
      _notifications.notifyDown(
        m.id,
        m.name,
        r.message,
        repeatId: 100 + (_reNotifyCount % 100) * 10 + i,
      );
    }
  }

  Future<void> _syncForegroundTask() async {
    final enabled = _monitors.where((m) => m.enabled).toList();
    if (Platform.isAndroid) {
      if (enabled.isEmpty) {
        await AndroidMonitorService.stop();
      } else {
        await AndroidMonitorService.start();
      }
      return;
    }
    try {
      final monitorsJson = jsonEncode(_monitors.map((m) => m.toJson()).toList());
      await FlutterForegroundTask.saveData(key: 'monitors', value: monitorsJson);
      if (enabled.isEmpty) {
        await FlutterForegroundTask.stopService();
      } else {
        if (await FlutterForegroundTask.isRunningService) {
          await FlutterForegroundTask.restartService();
        } else {
          await FlutterForegroundTask.startService(
            serviceId: 256,
            notificationTitle: 'Statping',
            notificationText: 'Monitoring ${enabled.length} site(s)',
            callback: startStatpingTask,
          );
        }
      }
    } catch (e) {
      debugPrint('Foreground task sync error: $e');
    }
  }

  Future<void> _runChecks() async {
    final enabled = _monitors.where((m) => m.enabled).toList();
    for (final m in enabled) {
      try {
        final result = await _monitorService.check(m);
        final wasDown = _lastResult[m.id]?.success == false;
        _lastResult[m.id] = result;
        final list = await _monitorService.getHistory(m.id);
        _history[m.id] = list;
        if (result.success) {
          if (wasDown) await _notifications.notifyRecovered(m.name);
        } else {
          await _notifications.notifyDown(m.id, m.name, result.message);
        }
      } catch (e) {
        _lastResult[m.id] = CheckResult(
          monitorId: m.id,
          timestamp: DateTime.now(),
          responseTimeMs: 0,
          statusCode: 0,
          success: false,
          message: e.toString(),
        );
        await _notifications.notifyDown(m.id, m.name, e.toString());
      }
      notifyListeners();
    }
  }

  Future<void> refreshNow() async {
    await _runChecks();
  }

  Future<void> addMonitor(Monitor monitor) async {
    _monitors = [..._monitors, monitor];
    await _storage.saveMonitors(_monitors);
    _startTimer();
    _syncForegroundTask();
    notifyListeners();
  }

  Future<void> updateMonitor(Monitor monitor) async {
    final i = _monitors.indexWhere((m) => m.id == monitor.id);
    if (i < 0) return;
    _monitors = [..._monitors];
    _monitors[i] = monitor;
    await _storage.saveMonitors(_monitors);
    _startTimer();
    _syncForegroundTask();
    notifyListeners();
  }

  Future<void> deleteMonitor(String id) async {
    _monitors = _monitors.where((m) => m.id != id).toList();
    _lastResult.remove(id);
    _history.remove(id);
    await _storage.saveMonitors(_monitors);
    await _storage.clearHistory(id);
    _startTimer();
    _syncForegroundTask();
    notifyListeners();
  }

  Future<void> setMonitorEnabled(String id, bool enabled) async {
    final i = _monitors.indexWhere((m) => m.id == id);
    if (i < 0) return;
    _monitors = [..._monitors];
    _monitors[i] = _monitors[i].copyWith(enabled: enabled);
    await _storage.saveMonitors(_monitors);
    _startTimer();
    _syncForegroundTask();
    notifyListeners();
  }

  Future<void> loadHistory(String monitorId) async {
    _history[monitorId] = await _monitorService.getHistory(monitorId);
    notifyListeners();
  }

  void clearDownNotifications() {
    _notifications.clearDownNotifications();
    if (Platform.isAndroid) {
      AndroidMonitorService.clearDownNotifications();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _reNotifyTimer?.cancel();
    super.dispose();
  }
}
