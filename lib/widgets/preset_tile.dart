import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

    final tileColors = [
      (scheme.primaryContainer, scheme.onPrimaryContainer),
      (scheme.secondaryContainer, scheme.onSecondaryContainer),
      (scheme.tertiaryContainer, scheme.onTertiaryContainer),
      (scheme.surfaceContainerHighest, scheme.onSurface),
    ];
    final (bg, fg) = tileColors[index % tileColors.length];

    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        timer.startTimer(index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                preset.displayLabel,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Icon(Icons.play_circle_outline_rounded,
                  color: fg.withValues(alpha: 0.5), size: 28),
            ],
          ),
        ),
      ),
    );
  }
}
