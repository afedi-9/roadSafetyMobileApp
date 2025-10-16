import 'dart:async';
import 'package:flutter/material.dart';
import '../services/fatigue_monitor_service.dart';

class FatigueAlertBanner extends StatefulWidget {
  final FatigueMonitorService fatigueMonitor;
  
  const FatigueAlertBanner({
    super.key,
    required this.fatigueMonitor,
  });

  @override
  _FatigueAlertBannerState createState() => _FatigueAlertBannerState();
}

class _FatigueAlertBannerState extends State<FatigueAlertBanner> {
  String? _alertMessage;
  bool _isVisible = false;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    widget.fatigueMonitor.registerFatigueCallback(_showAlert);
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    widget.fatigueMonitor.unregisterFatigueCallback(_showAlert);
    super.dispose();
  }

  void _showAlert(String message) {
    if (!mounted) return;
    
    setState(() {
      _alertMessage = message;
      _isVisible = true;
    });

    // Auto-hide after 10 seconds
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 10), () {
      if (mounted) {
        setState(() => _isVisible = false);
      }
    });
  }

  void _dismissAlert() {
    if (!mounted) return;
    setState(() => _isVisible = false);
    _hideTimer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible || _alertMessage == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.orange[700],
      child: Row(
        children: [
          const Icon(Icons.warning_amber, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _alertMessage!,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: _dismissAlert,
          ),
        ],
      ),
    );
  }
}
