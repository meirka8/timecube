import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/timer_provider.dart';

class CountdownDisplay extends StatelessWidget {
  const CountdownDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerProvider>();
    final scheme = Theme.of(context).colorScheme;
    final preset = timer.presets[timer.activeIndex!];

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            preset.displayLabel,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 32),
          // Ring progress
          SizedBox(
            width: 260,
            height: 260,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: timer.progress,
                    strokeWidth: 14,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: timer.isFinished ? scheme.error : scheme.primary,
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Text(
                  timer.isFinished ? 'Done!' : timer.formattedTime,
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: timer.isFinished ? scheme.error : scheme.onSurface,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!timer.isFinished)
                FilledButton.tonalIcon(
                  onPressed: timer.pauseResume,
                  icon: Icon(timer.isRunning
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded),
                  label: Text(timer.isRunning ? 'Pause' : 'Resume'),
                ),
              if (!timer.isFinished) const SizedBox(width: 16),
              OutlinedButton.icon(
                onPressed: timer.stopTimer,
                icon: const Icon(Icons.stop_rounded),
                label: const Text('Stop'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
