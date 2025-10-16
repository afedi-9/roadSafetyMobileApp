import 'dart:async';
import 'package:flutter/material.dart';

enum FatigueLevel {
  normal(0, 'Normal', Colors.green),
  caution(1, 'Caution', Colors.orange),
  warning(2, 'Warning', Colors.orangeAccent),
  danger(3, 'Danger', Colors.red);
  
  final int level;
  final String displayName;
  final Color color;
  
  const FatigueLevel(this.level, this.displayName, this.color);
}

class FatigueMonitorService {
  // Singleton pattern
  static final FatigueMonitorService _instance = FatigueMonitorService._internal();
  factory FatigueMonitorService() => _instance;
  FatigueMonitorService._internal();

  // Fatigue detection parameters
  static const int maxContinuousDrivingHours = 2;
  static const int maxDailyDrivingHours = 8;
  static const double steeringThreshold = 0.7; // Threshold for irregular steering
  static const double speedVariationThreshold = 20.0; // km/h
  
  // State
  bool _isMonitoring = false;
  Timer? _fatigueCheckTimer;
  Timer? _drivingTimeTimer;
  Timer? _breakReminderTimer;
  Duration _drivingDuration = Duration.zero;
  Duration _timeSinceLastBreak = Duration.zero;
  double _lastSpeed = 0.0;
  int _irregularSteeringCount = 0;
  FatigueLevel _fatigueLevel = FatigueLevel.normal;
  DateTime? _lastBreakTime;
  final List<Function(String)> _fatigueCallbacks = [];
  final List<Function(FatigueLevel)> _fatigueLevelCallbacks = [];

  // Getters
  bool get isMonitoring => _isMonitoring;
  Duration get drivingDuration => _drivingDuration;
  FatigueLevel get fatigueLevel => _fatigueLevel;
  Duration get timeSinceLastBreak => _timeSinceLastBreak;
  DateTime? get lastBreakTime => _lastBreakTime;

  // Start monitoring driver fatigue
  void startMonitoring() {
    if (_isMonitoring) return;
    
    _isMonitoring = true;
    _drivingDuration = Duration.zero;
    _irregularSteeringCount = 0;
    _fatigueLevel = FatigueLevel.normal;
    _lastBreakTime = DateTime.now();
    
    // Check for fatigue every 30 seconds
    _fatigueCheckTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _checkFatigue();
    });
    
    // Update driving duration every minute
    _drivingTimeTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _drivingDuration += const Duration(minutes: 1);
      _timeSinceLastBreak = DateTime.now().difference(_lastBreakTime!);
      _updateFatigueLevel();
    });
    
    // Check for break reminders every 5 minutes
    _breakReminderTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      _checkBreakReminder();
    });
  }

  // Stop monitoring
  void stopMonitoring() {
    _fatigueCheckTimer?.cancel();
    _drivingTimeTimer?.cancel();
    _breakReminderTimer?.cancel();
    _isMonitoring = false;
  }
  
  // Record a break
  void recordBreak() {
    _lastBreakTime = DateTime.now();
    _timeSinceLastBreak = Duration.zero;
    _irregularSteeringCount = 0;
    _updateFatigueLevel(forceUpdate: true);
  }
  
  // Update fatigue level based on driving patterns
  void _updateFatigueLevel({bool forceUpdate = false}) {
    FatigueLevel newLevel = FatigueLevel.normal;
    
    // Time-based fatigue
    if (_timeSinceLastBreak.inHours >= 3) {
      newLevel = FatigueLevel.danger;
    } else if (_timeSinceLastBreak.inHours >= 2) {
      newLevel = FatigueLevel.warning;
    } else if (_timeSinceLastBreak.inHours >= 1) {
      newLevel = FatigueLevel.caution;
    }
    
    // Pattern-based fatigue
    if (_irregularSteeringCount > 10) {
      newLevel = FatigueLevel.values[newLevel.level + 1 > FatigueLevel.danger.level 
          ? FatigueLevel.danger.level 
          : newLevel.level + 1];
    }
    
    if (newLevel != _fatigueLevel || forceUpdate) {
      _fatigueLevel = newLevel;
      _notifyFatigueLevel();
    }
  }
  
  // Check if a break reminder is needed
  void _checkBreakReminder() {
    if (_timeSinceLastBreak.inHours >= 2) {
      _notifyFatigue('You\'ve been driving for ${_timeSinceLastBreak.inHours} hours. Consider taking a break soon.');
    }
  }

  // Update driving metrics (call this from your trip screen)
  void updateMetrics({
    required double currentSpeed,
    required double steeringAngle, // -1.0 to 1.0, where 0 is straight
    required bool isDaytime,
  }) {
    if (!_isMonitoring) return;
    
    // Check for sudden speed changes
    if ((currentSpeed - _lastSpeed).abs() > speedVariationThreshold) {
      _irregularSteeringCount++;
    }
    _lastSpeed = currentSpeed;
    
    // Check for irregular steering patterns
    if (steeringAngle.abs() > steeringThreshold) {
      _irregularSteeringCount++;
    }
  }

  // Check for fatigue conditions
  void _checkFatigue() {
    if (!_isMonitoring) return;
    
    // Fatigue conditions
    final bool excessiveDrivingTime = 
        _drivingDuration.inHours >= maxContinuousDrivingHours;
    
    final bool irregularDrivingPattern = 
        _irregularSteeringCount > 5; // More than 5 irregular patterns in 30 seconds
    
    // Reset counter for next check
    _irregularSteeringCount = 0;
    
    // Trigger appropriate alerts
    if (excessiveDrivingTime) {
      _notifyFatigue('You have been driving for ${_drivingDuration.inHours} hours. Consider taking a break.');
    } else if (irregularDrivingPattern) {
      _notifyFatigue('Irregular driving pattern detected. Are you feeling tired?');
    }
  }

  // Register callback for fatigue alerts
  void registerFatigueCallback(Function(String) callback) {
    if (!_fatigueCallbacks.contains(callback)) {
      _fatigueCallbacks.add(callback);
    }
  }
  
  // Register callback for fatigue level changes
  void registerFatigueLevelCallback(Function(FatigueLevel) callback) {
    if (!_fatigueLevelCallbacks.contains(callback)) {
      _fatigueLevelCallbacks.add(callback);
    }
  }
  
  // Unregister callbacks
  void unregisterFatigueCallback(Function(String) callback) {
    _fatigueCallbacks.remove(callback);
  }
  
  void unregisterFatigueLevelCallback(Function(FatigueLevel) callback) {
    _fatigueLevelCallbacks.remove(callback);
  }
  
  // Notify all registered callbacks of fatigue level changes
  void _notifyFatigueLevel() {
    for (var callback in _fatigueLevelCallbacks) {
      callback(_fatigueLevel);
    }
  }

  // Notify all registered callbacks
  void _notifyFatigue(String message) {
    for (var callback in _fatigueCallbacks) {
      callback(message);
    }
  }
  
  // Reset the monitoring service
  void reset() {
    stopMonitoring();
    _drivingDuration = Duration.zero;
    _irregularSteeringCount = 0;
    _lastSpeed = 0.0;
  }
}
