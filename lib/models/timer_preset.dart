// Duration preset model
class TimerPreset {
  final int seconds;
  final String label;

  const TimerPreset({required this.seconds, required this.label});

  String get displayLabel {
    if (seconds < 60) return '${seconds}s';
    if (seconds % 60 == 0) return '${seconds ~/ 60}m';
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m}m ${s}s';
  }

  Map<String, dynamic> toJson() => {'seconds': seconds, 'label': label};

  factory TimerPreset.fromJson(Map<String, dynamic> json) =>
      TimerPreset(seconds: json['seconds'] as int, label: json['label'] as String);

  static const List<TimerPreset> defaults = [
    TimerPreset(seconds: 5 * 60, label: '5 min'),
    TimerPreset(seconds: 10 * 60, label: '10 min'),
    TimerPreset(seconds: 15 * 60, label: '15 min'),
    TimerPreset(seconds: 30 * 60, label: '30 min'),
  ];
}

enum RingMode { sound, vibration, both, silent }
