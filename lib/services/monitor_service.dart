import 'dart:async';
import 'package:http/http.dart' as http;
import '../models/monitor.dart';
import '../models/check_result.dart';
import 'storage_service.dart';

/// Performs HTTP checks for monitors: status code, response time, optional keywords.
class MonitorService {
  MonitorService({StorageService? storage})
      : _storage = storage ?? StorageService();

  final StorageService _storage;

  /// Runs a single check for [monitor]. Returns result and persists it.
  Future<CheckResult> check(Monitor monitor) async {
    final stopwatch = Stopwatch()..start();
    int statusCode = 0;
    bool success = false;
    String? message;

    try {
      final uri = Uri.tryParse(monitor.url);
      if (uri == null || !uri.isAbsolute) {
        stopwatch.stop();
        return _saveResult(
          monitor.id,
          stopwatch.elapsedMilliseconds,
          0,
          false,
          'Invalid URL',
        );
      }

      final response = await http
          .get(uri)
          .timeout(Duration(seconds: monitor.timeoutSeconds));

      statusCode = response.statusCode;
      final responseBody = response.body;
      stopwatch.stop();
      final ms = stopwatch.elapsedMilliseconds;

      final expectedCodes = monitor.expectedCodesList;
      final codeOk =
          expectedCodes.isEmpty || expectedCodes.contains(statusCode);

      bool keywordsOk = true;
      if (monitor.keywordsList.isNotEmpty) {
        keywordsOk = monitor.keywordsList
            .every((k) => responseBody.toLowerCase().contains(k.toLowerCase()));
      }

      success = codeOk && keywordsOk;
      if (!codeOk) message = 'Expected status ${monitor.expectedStatusCodes}, got $statusCode';
      if (!keywordsOk) message = 'Expected keywords not found in response';

      return _saveResult(monitor.id, ms, statusCode, success, message);
    } on TimeoutException {
      stopwatch.stop();
      return _saveResult(
        monitor.id,
        monitor.timeoutSeconds * 1000,
        0,
        false,
        'Timeout after ${monitor.timeoutSeconds}s',
      );
    } catch (e) {
      stopwatch.stop();
      final ms = stopwatch.elapsedMilliseconds;
      message = e.toString();
      if (message.length > 200) message = '${message.substring(0, 200)}...';
      return _saveResult(monitor.id, ms, statusCode, false, message);
    }
  }

  Future<CheckResult> _saveResult(
    String monitorId,
    int responseTimeMs,
    int statusCode,
    bool success,
    String? message,
  ) async {
    final result = CheckResult(
      monitorId: monitorId,
      timestamp: DateTime.now(),
      responseTimeMs: responseTimeMs,
      statusCode: statusCode,
      success: success,
      message: message,
    );
    await _storage.appendResult(monitorId, result);
    return result;
  }

  /// Returns last N results for [monitorId] (newest first).
  Future<List<CheckResult>> getHistory(String monitorId, {int limit = 200}) async {
    final list = await _storage.loadHistory(monitorId);
    if (list.length <= limit) return list;
    return list.sublist(0, limit);
  }
}
