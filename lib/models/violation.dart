class Violation {
  final DateTime timestamp;
  final Duration duration;

  Violation({
    required this.timestamp,
    required this.duration,
  });

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'duration': duration.inSeconds,
    };
  }

  factory Violation.fromJson(Map<String, dynamic> json) {
    return Violation(
      timestamp: DateTime.parse(json['timestamp']),
      duration: Duration(seconds: json['duration']),
    );
  }
}

