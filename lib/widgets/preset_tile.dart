import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/timer_provider.dart';

class PresetTile extends StatelessWidget {
  final int index;
  const PresetTile({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerProvider>();
    final preset = timer.presets[index];
    final scheme = Theme.of(context).colorScheme;

    // Distinct pastel colors per tile
    final tileColors = [
      (scheme.primaryContainer, scheme.onPrimaryContainer),
      (scheme.secondaryContainer, scheme.onSecondaryContainer),
      (scheme.tertiaryContainer, scheme.onTertiaryContainer),
      (scheme.surfaceContainerHighest, scheme.onSurface),
    ];
    final (bg, fg) = tileColors[index % tileColors.length];

    return GestureDetector(
      onTap: () => timer.startTimer(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Center(
          child: Text(
            preset.displayLabel,
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ),
      ),
    );
  }
}
