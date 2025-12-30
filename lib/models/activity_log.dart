class ActivityLog {
  final DateTime timestamp;
  final Duration? duration;
  final String type; // 'exit' or 'return'

  ActivityLog({
    required this.timestamp,
    this.duration,
    required this.type,
  });

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'duration': duration?.inSeconds,
      'type': type,
    };
  }

  factory ActivityLog.fromJson(Map<String, dynamic> json) {
    return ActivityLog(
      timestamp: DateTime.parse(json['timestamp']),
      duration: json['duration'] != null
          ? Duration(seconds: json['duration'])
          : null,
      type: json['type'],
    );
  }
}

