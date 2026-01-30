import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/monitor.dart';
import '../models/check_result.dart';

/// Persists monitors and check history. Uses SharedPreferences for reliability.
class StorageService {
  static const _monitorsKey = 'statping_monitors';
  static const _historyKeyPrefix = 'statping_history_';
  static const _maxHistoryPerMonitor = 500;

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<List<Monitor>> loadMonitors() async {
    await init();
    final raw = _prefs!.getString(_monitorsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>?;
      if (list == null) return [];
      return list
          .map((e) => Monitor.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveMonitors(List<Monitor> monitors) async {
    await init();
    final list = monitors.map((m) => m.toJson()).toList();
    await _prefs!.setString(_monitorsKey, jsonEncode(list));
  }

  Future<List<CheckResult>> loadHistory(String monitorId) async {
    await init();
    final raw = _prefs!.getString(_historyKeyPrefix + monitorId);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>?;
      if (list == null) return [];
      return list
          .map((e) => CheckResult.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> appendResult(String monitorId, CheckResult result) async {
    await init();
    final history = await loadHistory(monitorId);
    history.insert(0, result);
    if (history.length > _maxHistoryPerMonitor) {
      history.removeRange(_maxHistoryPerMonitor, history.length);
    }
    final list = history.map((e) => e.toJson()).toList();
    await _prefs!.setString(_historyKeyPrefix + monitorId, jsonEncode(list));
  }

  Future<void> clearHistory(String monitorId) async {
    await init();
    await _prefs!.remove(_historyKeyPrefix + monitorId);
  }
}
