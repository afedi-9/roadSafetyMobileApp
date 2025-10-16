import 'package:flutter/material.dart';
import '../services/fatigue_monitor_service.dart';

class BreakReminderDialog extends StatefulWidget {
  final FatigueMonitorService fatigueMonitor;
  final VoidCallback? onBreakStarted;

  const BreakReminderDialog({
    super.key,
    required this.fatigueMonitor,
    this.onBreakStarted,
  });

  @override
  _BreakReminderDialogState createState() => _BreakReminderDialogState();
}

class _BreakReminderDialogState extends State<BreakReminderDialog> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _isTakingBreak = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hours = widget.fatigueMonitor.timeSinceLastBreak.inHours;
    final minutes = widget.fatigueMonitor.timeSinceLastBreak.inMinutes.remainder(60);

    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.coffee, color: Colors.brown),
          SizedBox(width: 12),
          Text('Time for a Break!'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'You\'ve been driving for $hours hours and $minutes minutes. '
            'Taking regular breaks is important for your safety and alertness.',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          const Text('Recommended break duration:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _buildBreakDurationItem('15-20 minutes', 'For every 2 hours of driving'),
          _buildBreakDurationItem('30 minutes', 'For every 4-5 hours of driving'),
          _buildBreakDurationItem('Longer break', 'If you feel tired or drowsy'),
          const SizedBox(height: 8),
          const Text(
            'Use this time to stretch, hydrate, and refresh yourself.',
            style: TextStyle(fontStyle: FontStyle.italic),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('I\'ll take a break soon'),
        ),
        ElevatedButton(
          onPressed: _isTakingBreak ? null : _startBreak,
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.primaryColor,
            foregroundColor: Colors.white,
          ),
          child: _isTakingBreak
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text('Start My Break Now'),
        ),
      ],
    );
  }

  Widget _buildBreakDurationItem(String duration, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2.0, right: 8.0),
            child: Icon(Icons.timer, size: 16, color: Colors.grey),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(duration, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(description, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _startBreak() {
    setState(() {
      _isTakingBreak = true;
    });

    // Record the break in the fatigue monitor
    widget.fatigueMonitor.recordBreak();

    // Notify parent if needed
    if (widget.onBreakStarted != null) {
      widget.onBreakStarted!();
    }

    // Close the dialog after a short delay to show feedback
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }
}
