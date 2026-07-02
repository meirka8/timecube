import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';
import '../models/timer_preset.dart';
import '../services/widget_service.dart';

class TimerProvider extends ChangeNotifier {
  static const _presetsKey = 'presets';
  static const _ringModeKey = 'ring_mode';

  List<TimerPreset> _presets = List.from(TimerPreset.defaults);
  RingMode _ringMode = RingMode.both;

  Timer? _timer;
  int _remainingSeconds = 0;
  int _totalSeconds = 0;
  bool _isRunning = false;
  bool _isFinished = false;
  int? _activeIndex;

  List<TimerPreset> get presets => List.unmodifiable(_presets);
  RingMode get ringMode => _ringMode;
  int get remainingSeconds => _remainingSeconds;
  int get totalSeconds => _totalSeconds;
  bool get isRunning => _isRunning;
  bool get isFinished => _isFinished;
  int? get activeIndex => _activeIndex;

  double get progress =>
      _totalSeconds == 0 ? 0 : 1 - (_remainingSeconds / _totalSeconds);

  String get formattedTime {
    final m = _remainingSeconds ~/ 60;
    final s = _remainingSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  TimerProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_presetsKey);
    if (raw != null) {
      final list = (jsonDecode(raw) as List)
          .map((e) => TimerPreset.fromJson(e as Map<String, dynamic>))
          .toList();
      if (list.length == 4) _presets = list;
    }
    final rm = prefs.getInt(_ringModeKey);
    if (rm != null) _ringMode = RingMode.values[rm];
    notifyListeners();
    // Push preset labels to widget on load
    WidgetService.updatePresets(_presets.map((p) => p.displayLabel).toList());
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _presetsKey, jsonEncode(_presets.map((e) => e.toJson()).toList()));
    await prefs.setInt(_ringModeKey, _ringMode.index);
  }

  void startTimer(int index) {
    _timer?.cancel();
    _activeIndex = index;
    _totalSeconds = _presets[index].seconds;
    _remainingSeconds = _totalSeconds;
    _isFinished = false;
    _isRunning = true;
    _tick();
    notifyListeners();
  }

  void _tick() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        WidgetService.updateTimer(
          timeText: formattedTime,
          label: _presets[_activeIndex!].displayLabel,
        );
        notifyListeners();
      } else {
        _timer?.cancel();
        _isRunning = false;
        _isFinished = true;
        WidgetService.updateTimer(timeText: 'Done!', label: 'Tap to open');
        _onFinished();
        notifyListeners();
      }
    });
  }

  Future<void> _onFinished() async {
    if (kIsWeb) return; // vibration not supported on web
    if (_ringMode == RingMode.vibration || _ringMode == RingMode.both) {
      final hasVibrator = (await Vibration.hasVibrator()) == true;
      if (hasVibrator) {
        // Three short pulses to signal completion
        Vibration.vibrate(pattern: [0, 300, 200, 300, 200, 600]);
      }
    }
  }

  void pauseResume() {
    if (_isRunning) {
      _timer?.cancel();
      _isRunning = false;
    } else if (!_isFinished) {
      _isRunning = true;
      _tick();
    }
    notifyListeners();
  }

  void stopTimer() {
    _timer?.cancel();
    _isRunning = false;
    _isFinished = false;
    _activeIndex = null;
    _remainingSeconds = 0;
    _totalSeconds = 0;
    notifyListeners();
  }

  void updatePreset(int index, TimerPreset preset) {
    _presets[index] = preset;
    _save();
    WidgetService.updatePresets(_presets.map((p) => p.displayLabel).toList());
    notifyListeners();
  }

  void updateRingMode(RingMode mode) {
    _ringMode = mode;
    _save();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
