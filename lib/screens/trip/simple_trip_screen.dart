import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:myfirst_app/providers/trip_provider.dart';
import 'package:myfirst_app/theme/app_theme.dart';

class SimpleTripScreen extends StatefulWidget {
  const SimpleTripScreen({super.key});

  @override
  State<SimpleTripScreen> createState() => _SimpleTripScreenState();
}

class _SimpleTripScreenState extends State<SimpleTripScreen> with TickerProviderStateMixin {
  Timer? _speedUpdateTimer;
  Timer? _fatigueCheckTimer;
  
  // Simulated speed (for testing without GPS)
  double _currentSpeed = 0.0;
  double _maxSpeed = 0.0;
  double _avgSpeed = 0.0;
  double _distance = 0.0;
  
  // Fatigue monitoring
  int _drivingMinutes = 0;
  bool _showFatigueWarning = false;
  
  late AnimationController _speedometerController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    
    _speedometerController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    
    _startSimulation();
  }

  @override
  void dispose() {
    _speedUpdateTimer?.cancel();
    _fatigueCheckTimer?.cancel();
    _speedometerController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _startSimulation() {
    // Simulate speed changes (for demo)
    _speedUpdateTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (mounted) {
        setState(() {
          // Random speed between 20-80 km/h for demo
          _currentSpeed = 20 + Random().nextDouble() * 60;
          if (_currentSpeed > _maxSpeed) _maxSpeed = _currentSpeed;
          
          // Calculate distance (simplified)
          _distance += (_currentSpeed / 3600) * 2; // Distance in km
          
          // Calculate average speed
          _avgSpeed = _distance / (_drivingMinutes / 60 + 0.1);
        });
      }
    });
    
    // Fatigue monitoring
    _fatigueCheckTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (mounted) {
        setState(() {
          _drivingMinutes++;
          
          // Show fatigue warning after 30 minutes
          if (_drivingMinutes >= 30 && _drivingMinutes % 30 == 0) {
            _showFatigueWarning = true;
            _showFatigueAlert();
          }
        });
      }
    });
  }

  void _showFatigueAlert() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 32),
            const SizedBox(width: 12),
            const Text('Take a Break!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'You\'ve been driving for $_drivingMinutes minutes.',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'Consider taking a 15-minute break to stay alert and safe.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _endTrip();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
            ),
            child: const Text('End Trip'),
          ),
        ],
      ),
    );
  }

  void _endTrip() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Trip Summary'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryRow('Duration', '${_drivingMinutes} minutes'),
            _buildSummaryRow('Distance', '${_distance.toStringAsFixed(1)} km'),
            _buildSummaryRow('Avg Speed', '${_avgSpeed.toStringAsFixed(0)} km/h'),
            _buildSummaryRow('Max Speed', '${_maxSpeed.toStringAsFixed(0)} km/h'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); // Go back to dashboard
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
            ),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trip Tracking'),
        backgroundColor: AppTheme.primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.stop),
            onPressed: _endTrip,
            tooltip: 'End Trip',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor.withOpacity(0.1),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // SPEEDOMETER - Main Feature
                _buildSpeedometer(),
                
                const SizedBox(height: 30),
                
                // Trip Stats Cards
                _buildTripStats(),
                
                const SizedBox(height: 20),
                
                // Fatigue Monitor
                _buildFatigueMonitor(),
                
                const SizedBox(height: 20),
                
                // Safety Warnings
                _buildSafetyWarnings(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // SPEEDOMETER WIDGET
  Widget _buildSpeedometer() {
    final speedPercentage = _currentSpeed / 160; // Max 160 km/h display
    final isOverSpeed = _currentSpeed > 80;
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Speed Circle
          Stack(
            alignment: Alignment.center,
            children: [
              // Background circle
              SizedBox(
                width: 200,
                height: 200,
                child: CircularProgressIndicator(
                  value: speedPercentage,
                  strokeWidth: 20,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation(
                    isOverSpeed ? Colors.red : AppTheme.primaryColor,
                  ),
                ),
              ),
              
              // Speed display
              Column(
                children: [
                  Text(
                    _currentSpeed.toStringAsFixed(0),
                    style: TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.bold,
                      color: isOverSpeed ? Colors.red : AppTheme.primaryColor,
                    ),
                  ),
                  Text(
                    'km/h',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Speed warning
          if (isOverSpeed)
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1 + (_pulseController.value * 0.1)),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.warning, color: Colors.red),
                      const SizedBox(width: 8),
                      const Text(
                        'Slow Down!',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // TRIP STATS CARDS
  Widget _buildTripStats() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Distance',
            '${_distance.toStringAsFixed(1)} km',
            Icons.straighten,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Avg Speed',
            '${_avgSpeed.toStringAsFixed(0)} km/h',
            Icons.speed,
            Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Max Speed',
            '${_maxSpeed.toStringAsFixed(0)} km/h',
            Icons.trending_up,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  // FATIGUE MONITOR
  Widget _buildFatigueMonitor() {
    final fatigueLevel = (_drivingMinutes / 120).clamp(0.0, 1.0); // 2 hours max
    final fatigueColor = fatigueLevel < 0.5
        ? Colors.green
        : fatigueLevel < 0.75
            ? Colors.orange
            : Colors.red;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.psychology, color: fatigueColor),
              const SizedBox(width: 12),
              const Text(
                'Fatigue Monitor',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Fatigue bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: fatigueLevel,
              minHeight: 12,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation(fatigueColor),
            ),
          ),
          
          const SizedBox(height: 12),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Driving time: $_drivingMinutes min',
                style: TextStyle(color: Colors.grey[600]),
              ),
              Text(
                fatigueLevel < 0.5
                    ? 'Fresh'
                    : fatigueLevel < 0.75
                        ? 'Getting Tired'
                        : 'Take a Break!',
                style: TextStyle(
                  color: fatigueColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // SAFETY WARNINGS
  Widget _buildSafetyWarnings() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue[700]),
              const SizedBox(width: 12),
              Text(
                'Safety Tips',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildSafetyTip('Keep eyes on the road'),
          _buildSafetyTip('Maintain safe following distance'),
          _buildSafetyTip('Take breaks every 2 hours'),
          _buildSafetyTip('Stay hydrated'),
        ],
      ),
    );
  }

  Widget _buildSafetyTip(String tip) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.check_circle, size: 16, color: Colors.green[700]),
          const SizedBox(width: 8),
          Text(
            tip,
            style: TextStyle(color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }
}
