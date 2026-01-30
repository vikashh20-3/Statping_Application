/// Monitor model: website to check with URL, interval, expected codes, keywords.
class Monitor {
  Monitor({
    required this.id,
    required this.name,
    required this.url,
    this.intervalSeconds = 60,
    this.timeoutSeconds = 10,
    this.expectedStatusCodes = '200',
    this.keywords = '',
    this.enabled = true,
    DateTime? createdAtValue,
  }) : createdAt = createdAtValue ?? DateTime.now();

  final String id;
  final String name;
  final String url;
  final int intervalSeconds;
  final int timeoutSeconds;
  final String expectedStatusCodes;
  final String keywords;
  final bool enabled;
  final DateTime createdAt;

  List<int> get expectedCodesList {
    return expectedStatusCodes
        .split(',')
        .map((s) => int.tryParse(s.trim()) ?? 200)
        .where((c) => c > 0)
        .toList();
  }

  List<String> get keywordsList {
    if (keywords.trim().isEmpty) return [];
    return keywords.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
  }

  Monitor copyWith({
    String? id,
    String? name,
    String? url,
    int? intervalSeconds,
    int? timeoutSeconds,
    String? expectedStatusCodes,
    String? keywords,
    bool? enabled,
    DateTime? createdAtValue,
  }) {
    return Monitor(
      id: id ?? this.id,
      name: name ?? this.name,
      url: url ?? this.url,
      intervalSeconds: intervalSeconds ?? this.intervalSeconds,
      timeoutSeconds: timeoutSeconds ?? this.timeoutSeconds,
      expectedStatusCodes: expectedStatusCodes ?? this.expectedStatusCodes,
      keywords: keywords ?? this.keywords,
      enabled: enabled ?? this.enabled,
      createdAtValue: createdAtValue ?? createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'url': url,
      'intervalSeconds': intervalSeconds,
      'timeoutSeconds': timeoutSeconds,
      'expectedStatusCodes': expectedStatusCodes,
      'keywords': keywords,
      'enabled': enabled,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Monitor.fromJson(Map<String, dynamic> json) {
    return Monitor(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      url: json['url'] as String? ?? '',
      intervalSeconds: (json['intervalSeconds'] as num?)?.toInt() ?? 60,
      timeoutSeconds: (json['timeoutSeconds'] as num?)?.toInt() ?? 10,
      expectedStatusCodes: json['expectedStatusCodes'] as String? ?? '200',
      keywords: json['keywords'] as String? ?? '',
      enabled: json['enabled'] as bool? ?? true,
      createdAtValue: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }
}
