import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum FatigueLevel {
  fresh,
  alert,
  tired,
  fatigued,
  danger,
}

extension FatigueLevelExtension on FatigueLevel {
  String get label {
    switch (this) {
      case FatigueLevel.fresh:
        return 'Fresh';
      case FatigueLevel.alert:
        return 'Alert';
      case FatigueLevel.tired:
        return 'Tired';
      case FatigueLevel.fatigued:
        return 'Fatigued';
      case FatigueLevel.danger:
        return 'Danger!';
    }
  }

  Color get color {
    switch (this) {
      case FatigueLevel.fresh:
        return Colors.green;
      case FatigueLevel.alert:
        return Colors.lightGreen;
      case FatigueLevel.tired:
        return Colors.orange;
      case FatigueLevel.fatigued:
        return Colors.deepOrange;
      case FatigueLevel.danger:
        return Colors.red;
    }
  }

  IconData get icon {
    switch (this) {
      case FatigueLevel.fresh:
        return Icons.emoji_emotions;
      case FatigueLevel.alert:
        return Icons.sentiment_satisfied;
      case FatigueLevel.tired:
        return Icons.sentiment_neutral;
      case FatigueLevel.fatigued:
        return Icons.sentiment_dissatisfied;
      case FatigueLevel.danger:
        return Icons.sentiment_very_dissatisfied;
    }
  }

  String get message {
    switch (this) {
      case FatigueLevel.fresh:
        return 'You\'re well rested! Drive safe.';
      case FatigueLevel.alert:
        return 'Good to drive. Stay focused.';
      case FatigueLevel.tired:
        return 'Consider taking a break soon.';
      case FatigueLevel.fatigued:
        return 'Take a break! Driver fatigue detected.';
      case FatigueLevel.danger:
        return 'Stop and rest immediately!';
    }
  }
}

class FatigueCard extends StatelessWidget {
  final Duration drivingDuration;
  final bool isTripActive;
  final VoidCallback? onTakeBreak;

  const FatigueCard({
    super.key,
    required this.drivingDuration,
    required this.isTripActive,
    this.onTakeBreak,
  });

  FatigueLevel _calculateFatigueLevel() {
    final minutes = drivingDuration.inMinutes;
    
    if (minutes < 60) {
      return FatigueLevel.fresh;
    } else if (minutes < 90) {
      return FatigueLevel.alert;
    } else if (minutes < 120) {
      return FatigueLevel.tired;
    } else if (minutes < 150) {
      return FatigueLevel.fatigued;
    } else {
      return FatigueLevel.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fatigueLevel = isTripActive ? _calculateFatigueLevel() : FatigueLevel.fresh;
    final hours = drivingDuration.inHours;
    final minutes = drivingDuration.inMinutes.remainder(60);
    final progress = (drivingDuration.inMinutes / 120).clamp(0.0, 1.0);

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Fatigue Monitor',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                ),
                const Icon(
                  Icons.psychology_outlined,
                  color: AppTheme.primaryColor,
                  size: 28,
                ),
              ],
            ),
            const SizedBox(height: 20),

            if (!isTripActive) ...[
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    children: [
                      Icon(
                        Icons.bedtime_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Start a trip to monitor fatigue',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              // Fatigue Level Indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: fatigueLevel.color.withOpacity(0.1),
                      border: Border.all(
                        color: fatigueLevel.color,
                        width: 4,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          fatigueLevel.icon,
                          size: 48,
                          color: fatigueLevel.color,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          fatigueLevel.label,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: fatigueLevel.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Driving Time
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Continuous Driving Time',
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '${hours}h ${minutes}m',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: fatigueLevel.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 12,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          fatigueLevel.color,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '0h',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          'Recommended break at 2h',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          '2h',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Message
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: fatigueLevel.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: fatigueLevel.color.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: fatigueLevel.color,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        fatigueLevel.message,
                        style: TextStyle(
                          color: fatigueLevel.color.withOpacity(0.9),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Take Break Button (show when fatigued or danger)
              if (fatigueLevel == FatigueLevel.fatigued ||
                  fatigueLevel == FatigueLevel.danger) ...[
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: onTakeBreak,
                  icon: const Icon(Icons.local_cafe),
                  label: const Text('Take a Break'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: fatigueLevel.color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],

              // Safety Tips
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.blue[200]!,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          color: Colors.blue[700],
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Fatigue Safety Tips',
                          style: TextStyle(
                            color: Colors.blue[900],
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• Take a 15-minute break every 2 hours\n'
                      '• Get 7-8 hours of sleep before long drives\n'
                      '• Avoid driving between 2-6 AM\n'
                      '• Share driving duties when possible',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue[800],
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
