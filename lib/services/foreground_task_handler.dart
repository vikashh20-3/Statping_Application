import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:http/http.dart' as http;
import '../models/monitor.dart';

/// Top-level entry for foreground task. Runs in a separate isolate.
@pragma('vm:entry-point')
void startStatpingTask() {
  FlutterForegroundTask.setTaskHandler(StatpingTaskHandler());
}

/// Runs HTTP checks in background and sends "down" events to main isolate.
class StatpingTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    debugPrint('StatpingTaskHandler onStart');
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    _runChecks(timestamp);
  }

  Future<void> _runChecks(DateTime timestamp) async {
    try {
      final monitorsJson = await FlutterForegroundTask.getData(key: 'monitors');
      if (monitorsJson == null || monitorsJson.toString().isEmpty) return;
      final list = jsonDecode(monitorsJson.toString()) as List<dynamic>?;
      if (list == null || list.isEmpty) return;
      final monitors = list
          .map((e) => Monitor.fromJson(Map<String, dynamic>.from(e as Map)))
          .where((m) => m.enabled)
          .toList();
      if (monitors.isEmpty) return;

      final downList = <Map<String, String>>[];
      for (final m in monitors) {
        try {
          final uri = Uri.tryParse(m.url);
          if (uri == null || !uri.isAbsolute) {
            downList.add({'id': m.id, 'name': m.name, 'message': 'Invalid URL'});
            continue;
          }
          final response = await http
              .get(uri)
              .timeout(Duration(seconds: m.timeoutSeconds));
          final expectedCodes = m.expectedCodesList;
          final codeOk = expectedCodes.isEmpty ||
              expectedCodes.contains(response.statusCode);
          bool keywordsOk = true;
          if (m.keywordsList.isNotEmpty) {
            keywordsOk = m.keywordsList
                .every((k) => response.body.toLowerCase().contains(k.toLowerCase()));
          }
          if (!codeOk || !keywordsOk) {
            downList.add({
              'id': m.id,
              'name': m.name,
              'message': 'Status ${response.statusCode}',
            });
          }
        } on TimeoutException {
          downList.add({
            'id': m.id,
            'name': m.name,
            'message': 'Timeout',
          });
        } catch (e) {
          downList.add({
            'id': m.id,
            'name': m.name,
            'message': e.toString().length > 100
                ? '${e.toString().substring(0, 100)}...'
                : e.toString(),
          });
        }
      }
      if (downList.isNotEmpty) {
        FlutterForegroundTask.sendDataToMain({
          'down': downList,
          'timestamp': timestamp.millisecondsSinceEpoch,
        });
      }
    } catch (e, st) {
      debugPrint('StatpingTaskHandler error: $e $st');
    }
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    debugPrint('StatpingTaskHandler onDestroy');
  }

  @override
  void onReceiveData(Object data) {}

  @override
  void onNotificationButtonPressed(String id) {}

  @override
  void onNotificationPressed() {}

  @override
  void onNotificationDismissed() {}
}
