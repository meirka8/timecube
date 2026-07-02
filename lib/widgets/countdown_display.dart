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

    final Color ringColor = timer.isFinished
        ? scheme.error
        : timer.progress > 0.75
            ? scheme.error.withValues(alpha: 0.7)
            : scheme.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Label
          Text(
            preset.displayLabel,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 40),

          // Ring + time
          SizedBox(
            width: 240,
            height: 240,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: timer.progress),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOut,
                    builder: (_, value, _) => CircularProgressIndicator(
                      value: value,
                      strokeWidth: 16,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: ringColor,
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      timer.isFinished ? 'Done!' : timer.formattedTime,
                      style:
                          Theme.of(context).textTheme.displayLarge?.copyWith(
                                color: timer.isFinished
                                    ? scheme.error
                                    : scheme.onSurface,
                                fontSize: 56,
                              ),
                    ),
                    if (timer.isRunning)
                      Text(
                        'running',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 48),

          // Action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!timer.isFinished) ...[
                FilledButton.tonalIcon(
                  onPressed: timer.pauseResume,
                  icon: Icon(timer.isRunning
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded),
                  label: Text(timer.isRunning ? 'Pause' : 'Resume'),
                ),
                const SizedBox(width: 12),
              ],
              // Restart same timer
              IconButton.outlined(
                onPressed: () => timer.startTimer(timer.activeIndex!),
                icon: const Icon(Icons.replay_rounded),
                tooltip: 'Restart',
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: timer.stopTimer,
                icon: const Icon(Icons.grid_view_rounded),
                label: const Text('Tiles'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
