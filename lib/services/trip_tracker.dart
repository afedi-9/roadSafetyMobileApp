import 'dart:async';
import 'dart:math';
import 'package:geolocator/geolocator.dart';
import 'package:myfirst_app/models/trip.dart';

class TripTracker {
  static final TripTracker _instance = TripTracker._internal();
  factory TripTracker() => _instance;
  TripTracker._internal();

  Trip? _currentTrip;
  Timer? _trackingTimer;
  final List<TripWaypoint> _waypoints = [];
  Position? _lastPosition;
  double _totalDistance = 0.0;
  double _maxSpeed = 0.0;
  int _hazardsEncountered = 0;
  
  // Callbacks
  Function(double speed, double distance, int duration)? onUpdate;
  Function(String message)? onHazardNearby;

  bool get isTripActive => _currentTrip != null;
  Trip? get currentTrip => _currentTrip;

  // Start tracking a new trip
  Future<void> startTrip({String? route}) async {
    if (_currentTrip != null) {
      throw Exception('Trip already in progress');
    }

    // Check and request location permission
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permission denied. Please enable location access in settings.');
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permission permanently denied. Please enable location access in device settings.');
    }

    // Get initial position
    final position = await Geolocator.getCurrentPosition();
    _lastPosition = position;

    // Create new trip
    _currentTrip = Trip(
      id: 'trip_${DateTime.now().millisecondsSinceEpoch}',
      startTime: DateTime.now(),
      waypoints: [],
      totalDistance: 0.0,
      duration: 0,
      avgSpeed: 0.0,
      maxSpeed: 0.0,
      hazardsEncountered: 0,
      safetyScore: 100,
      route: route,
    );

    // Reset tracking variables
    _waypoints.clear();
    _totalDistance = 0.0;
    _maxSpeed = 0.0;
    _hazardsEncountered = 0;

    // Add initial waypoint
    _addWaypoint(position);

    // Start GPS tracking (update every 3 seconds)
    _trackingTimer = Timer.periodic(const Duration(seconds: 3), (_) => _updateLocation());

    print('Trip started: ${_currentTrip!.id}');
  }

  // Update location during trip
  Future<void> _updateLocation() async {
    if (_currentTrip == null) return;

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Calculate distance from last position
      if (_lastPosition != null) {
        final distance = _calculateDistance(
          _lastPosition!.latitude,
          _lastPosition!.longitude,
          position.latitude,
          position.longitude,
        );
        _totalDistance += distance;
      }

      // Track max speed (convert m/s to km/h)
      final speedKmh = (position.speed * 3.6).clamp(0, 200).toDouble();
      if (speedKmh > _maxSpeed) {
        _maxSpeed = speedKmh;
      }

      // Add waypoint
      _addWaypoint(position);
      _lastPosition = position;

      // Check for nearby hazards (simulated)
      _checkNearbyHazards(position);

      // Calculate duration
      final duration = DateTime.now().difference(_currentTrip!.startTime).inSeconds;

      // Notify listeners
      onUpdate?.call(speedKmh, _totalDistance, duration);

    } catch (e) {
      print('Error updating location: $e');
    }
  }

  // Add waypoint to trip
  void _addWaypoint(Position position) {
    final waypoint = TripWaypoint(
      latitude: position.latitude,
      longitude: position.longitude,
      speed: (position.speed * 3.6).clamp(0, 200).toDouble(), // Convert m/s to km/h
      timestamp: DateTime.now(),
      altitude: position.altitude,
    );
    _waypoints.add(waypoint);
  }

  // Calculate distance between two points (Haversine formula)
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371; // km
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) *
            cos(_degreesToRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  // Check for nearby hazards (simulated - replace with actual API call)
  void _checkNearbyHazards(Position position) {
    // Simulate hazard detection
    if (_waypoints.length % 20 == 0) { // Every 20 waypoints (~1 minute)
      _hazardsEncountered++;
      onHazardNearby?.call('Pothole reported 500m ahead');
    }
  }

  // End trip and save data
  Future<Trip> endTrip() async {
    if (_currentTrip == null) {
      throw Exception('No active trip');
    }

    _trackingTimer?.cancel();

    final duration = DateTime.now().difference(_currentTrip!.startTime).inSeconds;
    final avgSpeed = duration > 0 ? (_totalDistance / duration) * 3600 : 0.0; // km/h

    // Calculate safety score
    final safetyScore = _calculateSafetyScore();

    // Create completed trip
    final completedTrip = Trip(
      id: _currentTrip!.id,
      startTime: _currentTrip!.startTime,
      endTime: DateTime.now(),
      waypoints: List.from(_waypoints),
      totalDistance: _totalDistance,
      duration: duration,
      avgSpeed: avgSpeed,
      maxSpeed: _maxSpeed,
      hazardsEncountered: _hazardsEncountered,
      safetyScore: safetyScore,
      route: _currentTrip!.route,
    );

    // Save to local storage (implement later)
    await _saveTripToStorage(completedTrip);

    // Reset current trip
    _currentTrip = null;
    _lastPosition = null;

    print('Trip ended: ${completedTrip.id}');
    print('Distance: ${_totalDistance.toStringAsFixed(2)} km');
    print('Duration: ${duration ~/ 60}:${(duration % 60).toString().padLeft(2, '0')}');
    print('Avg Speed: ${avgSpeed.toStringAsFixed(1)} km/h');
    print('Safety Score: $safetyScore');

    return completedTrip;
  }

  // Calculate safety score based on trip data
  int _calculateSafetyScore() {
    int score = 100;

    // Penalize for speeding (>80 km/h)
    if (_maxSpeed > 80) {
      score -= (((_maxSpeed - 80) / 10).round() * 5).clamp(0, 30);
    }

    // Penalize for hazards encountered
    score -= (_hazardsEncountered * 2).clamp(0, 20);

    // Bonus for completing trip safely
    if (score >= 90) {
      score = 100;
    }

    return score.clamp(0, 100);
  }

  // Save trip to storage (implement with database/shared preferences)
  Future<void> _saveTripToStorage(Trip trip) async {
    // TODO: Save to SQLite, Hive, or send to API
    // For now, just print
    print('Saving trip to storage...');
    print('Trip data: ${trip.toJson()}');
  }

  // Get current trip stats
  Map<String, dynamic> getCurrentStats() {
    if (_currentTrip == null) {
      return {'active': false};
    }

    final duration = DateTime.now().difference(_currentTrip!.startTime).inSeconds;
    final avgSpeed = duration > 0 ? (_totalDistance / duration) * 3600 : 0.0;
    final currentSpeed = _waypoints.isNotEmpty ? _waypoints.last.speed : 0.0;

    return {
      'active': true,
      'duration': duration,
      'distance': _totalDistance,
      'currentSpeed': currentSpeed,
      'avgSpeed': avgSpeed,
      'maxSpeed': _maxSpeed,
      'waypointCount': _waypoints.length,
      'hazardsEncountered': _hazardsEncountered,
    };
  }

  // Cancel trip without saving
  void cancelTrip() {
    _trackingTimer?.cancel();
    _currentTrip = null;
    _waypoints.clear();
    _lastPosition = null;
    _totalDistance = 0.0;
    _maxSpeed = 0.0;
    _hazardsEncountered = 0;
    print('Trip cancelled');
  }
}
