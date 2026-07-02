import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/timer_provider.dart';
import '../models/timer_preset.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customize'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          _SectionHeader('Timer Presets'),
          const SizedBox(height: 4),
          Text(
            'Tap a preset to change its duration.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 16),
          ...List.generate(4, (i) => _PresetRow(index: i)),
          const SizedBox(height: 32),
          _SectionHeader('Alert Mode'),
          const SizedBox(height: 12),
          const _RingModeGrid(),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: Theme.of(context).colorScheme.primary,
          ),
    );
  }
}

class _PresetRow extends StatelessWidget {
  final int index;
  const _PresetRow({required this.index});

  static const _quickPicks = [
    (5, '5 sec'),
    (10, '10 sec'),
    (20, '20 sec'),
    (30, '30 sec'),
    (60, '1 min'),
    (120, '2 min'),
    (300, '5 min'),
    (600, '10 min'),
    (900, '15 min'),
    (1200, '20 min'),
    (1800, '30 min'),
    (3600, '60 min'),
  ];

  void _showPicker(BuildContext context, TimerPreset current) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _DurationPicker(
        index: index,
        current: current,
        quickPicks: _quickPicks,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerProvider>();
    final preset = timer.presets[index];
    final scheme = Theme.of(context).colorScheme;

    final dotColors = [
      scheme.primary,
      scheme.secondary,
      scheme.tertiary,
      scheme.outline,
    ];

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: dotColors[index].withValues(alpha: 0.15),
          child: Text(
            '${index + 1}',
            style: TextStyle(
                color: dotColors[index], fontWeight: FontWeight.w700),
          ),
        ),
        title: Text(
          preset.displayLabel,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => _showPicker(context, preset),
      ),
    );
  }
}

class _DurationPicker extends StatefulWidget {
  final int index;
  final TimerPreset current;
  final List<(int, String)> quickPicks;

  const _DurationPicker({
    required this.index,
    required this.current,
    required this.quickPicks,
  });

  @override
  State<_DurationPicker> createState() => _DurationPickerState();
}

class _DurationPickerState extends State<_DurationPicker> {
  late int _selected;
  final _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selected = widget.current.seconds;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  int? _parseCustom(String raw) {
    raw = raw.trim().toLowerCase();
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

  void _save(BuildContext ctx) {
    final timer = ctx.read<TimerProvider>();
    timer.updatePreset(
      widget.index,
      TimerPreset(seconds: _selected, label: _formatLabel(_selected)),
    );
    Navigator.pop(ctx);
  }

  String _formatLabel(int s) {
    if (s < 60) return '${s}s';
    if (s % 60 == 0) return '${s ~/ 60}m';
    return '${s ~/ 60}m ${s % 60}s';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        top: 24,
        left: 20,
        right: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Choose duration',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.quickPicks.map((p) {
              final (secs, label) = p;
              final chosen = _selected == secs;
              return ChoiceChip(
                label: Text(label),
                selected: chosen,
                onSelected: (_) => setState(() => _selected = secs),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          // Custom input
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  decoration: const InputDecoration(
                    labelText: 'Custom (e.g. 7m, 2m 30s, 90s)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onSubmitted: (v) {
                    final parsed = _parseCustom(v);
                    if (parsed != null && parsed > 0 && parsed <= 7200) {
                      setState(() => _selected = parsed);
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filled(
                icon: const Icon(Icons.check_rounded),
                onPressed: () {
                  final parsed = _parseCustom(_ctrl.text);
                  if (parsed != null && parsed > 0 && parsed <= 7200) {
                    setState(() => _selected = parsed);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => _save(context),
              child: Text(
                'Set to ${_formatLabel(_selected)}',
                style: TextStyle(color: scheme.onPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingModeGrid extends StatelessWidget {
  const _RingModeGrid();

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerProvider>();

    final modes = [
      (RingMode.sound, Icons.volume_up_rounded, 'Sound', 'Audio alert'),
      (RingMode.vibration, Icons.vibration_rounded, 'Vibrate', 'Motor pulse'),
      (RingMode.both, Icons.notifications_active_rounded, 'Both', 'Sound + Vibrate'),
      (RingMode.silent, Icons.notifications_off_rounded, 'Silent', 'No alert'),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.4,
      children: modes.map((m) {
        final (mode, icon, label, sub) = m;
        final selected = timer.ringMode == mode;
        final scheme = Theme.of(context).colorScheme;

        return GestureDetector(
          onTap: () => timer.updateRingMode(mode),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: selected
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
              border: selected
                  ? Border.all(color: scheme.primary, width: 2)
                  : null,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(icon,
                    color: selected ? scheme.primary : scheme.onSurfaceVariant,
                    size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: selected
                                        ? scheme.onPrimaryContainer
                                        : scheme.onSurface,
                                  )),
                      Text(sub,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                  fontSize: 11,
                                  color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
