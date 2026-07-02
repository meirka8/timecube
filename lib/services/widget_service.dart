import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

/// Service that syncs timer state to the Android home-screen widget.
/// On non-Android or web platforms this is a no-op.
class WidgetService {
  static const _appGroupId = 'com.timecube.timecube';
  static const _widgetName = 'TimecubeWidgetProvider';

  static Future<void> init() async {
    if (kIsWeb) return;
    await HomeWidget.setAppGroupId(_appGroupId);
  }

  /// Push current timer display to the widget.
  static Future<void> updateTimer({
    required String timeText,
    required String label,
  }) async {
    if (kIsWeb) return;
    try {
      await HomeWidget.saveWidgetData('widget_time', timeText);
      await HomeWidget.saveWidgetData('widget_label', label);
      await HomeWidget.updateWidget(
        androidName: _widgetName,
      );
    } catch (_) {
      // Widget update is best-effort; ignore errors (e.g. no widget placed)
    }
  }

  /// Push preset labels to the widget so buttons show correct durations.
  static Future<void> updatePresets(List<String> labels) async {
    if (kIsWeb) return;
    try {
      for (var i = 0; i < labels.length && i < 4; i++) {
        await HomeWidget.saveWidgetData('preset_label_$i', labels[i]);
      }
      await HomeWidget.updateWidget(androidName: _widgetName);
    } catch (_) {}
  }

  /// Register a callback so widget button taps can start a timer
  /// even when the app is not running (background isolate).
  static Future<void> registerInteractivityCallback(
      FutureOr<void> Function(Uri?) callback) async {
    if (kIsWeb) return;
    await HomeWidget.registerInteractivityCallback(callback);
  }
}
