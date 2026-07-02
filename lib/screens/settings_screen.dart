import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/timer_provider.dart';
import '../models/timer_preset.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Customize')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Timer Presets',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          ...List.generate(
            timer.presets.length,
            (i) => _PresetEditor(index: i),
          ),
          const SizedBox(height: 24),
          Text('Alert Mode', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          _RingModeSelector(),
        ],
      ),
    );
  }
}

class _PresetEditor extends StatefulWidget {
  final int index;
  const _PresetEditor({required this.index});

  @override
  State<_PresetEditor> createState() => _PresetEditorState();
}

class _PresetEditorState extends State<_PresetEditor> {
  late TextEditingController _ctrl;
  int? _parsedSeconds;

  @override
  void initState() {
    super.initState();
    final preset = context.read<TimerProvider>().presets[widget.index];
    _ctrl = TextEditingController(text: _secondsToInput(preset.seconds));
    _parsedSeconds = preset.seconds;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _secondsToInput(int s) {
    if (s < 60) return '${s}s';
    if (s % 60 == 0) return '${s ~/ 60}m';
    return '${s ~/ 60}m ${s % 60}s';
  }

  int? _parseInput(String raw) {
    raw = raw.trim().toLowerCase();
    // e.g. "5m", "5m 30s", "90s", "300"
    final onlyMin = RegExp(r'^(\d+)m$').firstMatch(raw);
    if (onlyMin != null) return int.parse(onlyMin.group(1)!) * 60;
    final minSec = RegExp(r'^(\d+)m\s*(\d+)s$').firstMatch(raw);
    if (minSec != null) {
      return int.parse(minSec.group(1)!) * 60 + int.parse(minSec.group(2)!);
    }
    final onlySec = RegExp(r'^(\d+)s$').firstMatch(raw);
    if (onlySec != null) return int.parse(onlySec.group(1)!);
    final onlyNum = RegExp(r'^(\d+)$').firstMatch(raw);
    if (onlyNum != null) return int.parse(onlyNum.group(1)!) * 60;
    return null;
  }

  void _commit() {
    final parsed = _parseInput(_ctrl.text);
    if (parsed != null && parsed > 0 && parsed <= 3600) {
      final timer = context.read<TimerProvider>();
      timer.updatePreset(
          widget.index,
          TimerPreset(
              seconds: parsed,
              label: _secondsToInput(parsed)));
      setState(() => _parsedSeconds = parsed);
    } else {
      // Reset to last valid
      if (_parsedSeconds != null) {
        _ctrl.text = _secondsToInput(_parsedSeconds!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text('${widget.index + 1}',
                  style: TextStyle(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextField(
                controller: _ctrl,
                decoration: const InputDecoration(
                  labelText: 'Duration',
                  hintText: '5m, 10m, 1m 30s, 90s',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onSubmitted: (_) => _commit(),
                onEditingComplete: _commit,
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              icon: const Icon(Icons.check_rounded),
              onPressed: _commit,
            ),
          ],
        ),
      ),
    );
  }
}

class _RingModeSelector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerProvider>();

    final modes = [
      (RingMode.sound, Icons.volume_up_rounded, 'Sound'),
      (RingMode.vibration, Icons.vibration_rounded, 'Vibration'),
      (RingMode.both, Icons.notifications_active_rounded, 'Both'),
      (RingMode.silent, Icons.notifications_off_rounded, 'Silent'),
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: modes.map((m) {
        final (mode, icon, label) = m;
        final selected = timer.ringMode == mode;
        return ChoiceChip(
          avatar: Icon(icon, size: 18),
          label: Text(label),
          selected: selected,
          onSelected: (_) => timer.updateRingMode(mode),
        );
      }).toList(),
    );
  }
}
