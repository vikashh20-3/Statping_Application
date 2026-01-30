/// Result of a single ping/check for a monitor.
class CheckResult {
  const CheckResult({
    required this.monitorId,
    required this.timestamp,
    required this.responseTimeMs,
    required this.statusCode,
    required this.success,
    this.message,
  });

  final String monitorId;
  final DateTime timestamp;
  final int responseTimeMs;
  final int statusCode;
  final bool success;
  final String? message;

  Map<String, dynamic> toJson() {
    return {
      'monitorId': monitorId,
      'timestamp': timestamp.toIso8601String(),
      'responseTimeMs': responseTimeMs,
      'statusCode': statusCode,
      'success': success,
      'message': message,
    };
  }

  factory CheckResult.fromJson(Map<String, dynamic> json) {
    return CheckResult(
      monitorId: json['monitorId'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'] as String) ?? DateTime.now()
          : DateTime.now(),
      responseTimeMs: (json['responseTimeMs'] as num?)?.toInt() ?? 0,
      statusCode: (json['statusCode'] as num?)?.toInt() ?? 0,
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
    );
  }
}
