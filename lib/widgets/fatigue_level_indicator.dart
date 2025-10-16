import 'dart:async';
import 'package:flutter/material.dart';
import '../services/fatigue_monitor_service.dart';

class FatigueLevelIndicator extends StatelessWidget {
  final FatigueMonitorService fatigueMonitor;
  final double size;
  final bool showLabel;

  const FatigueLevelIndicator({
    super.key,
    required this.fatigueMonitor,
    this.size = 100.0,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<FatigueLevel>(
      stream: _fatigueLevelStream(),
      initialData: fatigueMonitor.fatigueLevel,
      builder: (context, snapshot) {
        final fatigueLevel = snapshot.data ?? FatigueLevel.normal;
        final hours = fatigueMonitor.timeSinceLastBreak.inHours;
        final minutes = fatigueMonitor.timeSinceLastBreak.inMinutes.remainder(60);
        
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                // Background circle
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey[200],
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                ),
                // Fatigue level indicator
                Container(
                  width: size * 0.9,
                  height: size * 0.9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: fatigueLevel.color.withOpacity(0.2),
                    border: Border.all(
                      color: fatigueLevel.color,
                      width: 3.0,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _getFatigueIcon(fatigueLevel),
                        size: size * 0.4,
                        color: fatigueLevel.color,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        fatigueLevel.displayName,
                        style: TextStyle(
                          fontSize: size * 0.14,
                          fontWeight: FontWeight.bold,
                          color: fatigueLevel.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (showLabel) ...[
              const SizedBox(height: 8),
              Text(
                'Time since last break:',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                '${hours}h ${minutes}m',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: fatigueLevel.color,
                    ),
              ),
            ],
          ],
        );
      },
    );
  }

  Stream<FatigueLevel> _fatigueLevelStream() async* {
    yield fatigueMonitor.fatigueLevel;
    await for (final level in _fatigueLevelChanges()) {
      yield level;
    }
  }

  Stream<FatigueLevel> _fatigueLevelChanges() async* {
    final completer = Completer<void>();
    final controller = StreamController<FatigueLevel>();
    
    void onFatigueLevelChanged(FatigueLevel level) {
      if (!controller.isClosed) {
        controller.add(level);
      }
    }
    
    fatigueMonitor.registerFatigueLevelCallback(onFatigueLevelChanged);
    
    // Clean up when the stream is cancelled
    controller.onCancel = () {
      fatigueMonitor.unregisterFatigueLevelCallback(onFatigueLevelChanged);
      if (!completer.isCompleted) completer.complete();
    };
    
    await for (final level in controller.stream) {
      yield level;
    }
  }

  IconData _getFatigueIcon(FatigueLevel level) {
    switch (level) {
      case FatigueLevel.normal:
        return Icons.emoji_emotions_outlined;
      case FatigueLevel.caution:
        return Icons.emoji_emotions_outlined;
      case FatigueLevel.warning:
        return Icons.sentiment_neutral_outlined;
      case FatigueLevel.danger:
        return Icons.sentiment_very_dissatisfied_outlined;
    }
  }
}
