import 'dart:async';
import 'package:flutter/material.dart';
import '../models/trip.dart';
import 'package:myfirst_app/services/supabase_services.dart';

enum TripStatus { notStarted, inProgress, completed }

class TripProvider extends ChangeNotifier {
  // --- Trip History State ---
  List<Trip> _tripHistory = [];
  bool _isLoading = false;
  String? _error;

  List<Trip> get tripHistory => _tripHistory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // --- Live Trip State ---
  TripStatus _tripStatus = TripStatus.notStarted;
  Duration _tripDuration = Duration.zero;
  double _currentSpeed = 0.0;
  bool _isPaused = false;
  Timer? _tripTimer;

  TripStatus get tripStatus => _tripStatus;
  Duration get tripDuration => _tripDuration;
  double get currentSpeed => _currentSpeed;
  bool get isOnTrip => _tripStatus == TripStatus.inProgress;
  bool get isPaused => _isPaused;

  // Load trip history from Supabase
  Future<void> loadTripHistory() async {
    _setLoading(true);
    _setError(null);

    try {
      final tripsData = await tripService.getUserTrips();
      
      _tripHistory = tripsData.map((data) => Trip(
        id: data['id'],
        startTime: DateTime.parse(data['start_time']),
        endTime: data['end_time'] != null ? DateTime.parse(data['end_time']) : null,
        waypoints: [], // Will be populated from route data if available
        totalDistance: (data['distance_km'] ?? 0).toDouble(),
        duration: data['duration_seconds'] ?? 0,
        avgSpeed: (data['average_speed'] ?? 0).toDouble(),
        maxSpeed: (data['max_speed'] ?? 0).toDouble(),
        hazardsEncountered: data['hazards_encountered'] ?? 0,
        safetyScore: data['safety_score'] ?? 100,
        route: data['route_polyline'],
      )).toList();
      
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load trip history: $e');
      debugPrint('❌ Error loading trips: $e');
      _setLoading(false);
      rethrow;
    }
  }

  // Add a new trip to history
  Future<void> addTrip(Trip trip) async {
    _setLoading(true);
    _setError(null);

    try {
      final tripId = await tripService.saveTrip(trip);
      
      if (tripId != null) {
        await loadTripHistory(); // Reload to get fresh data
        _setError(null);
      }
      _setLoading(false);
    } catch (e) {
      _setError('Failed to save trip: $e');
      debugPrint('\u274c Error saving trip: $e');
      _setLoading(false);
      rethrow;
    }
  }

  // Clear all trip history (optional - might want to keep trip history)
  Future<void> clearTripHistory() async {
    _setLoading(true);
    _setError(null);

    try {
      // Note: This doesn't delete from database, just clears local cache
      // If you want to delete from database, add tripService.deleteAllTrips()
      _tripHistory = [];
      _setLoading(false);
      debugPrint('✅ Trip history cleared from cache');
    } catch (e) {
      _setError('Failed to clear trip history');
      _setLoading(false);
      rethrow;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    if (error != null) {
      debugPrint('TripProvider Error: $error');
    }
    notifyListeners();
  }

  // --- Live Trip Methods ---

  Future<void> startTrip() async {
    if (_tripStatus == TripStatus.inProgress) return; // Prevent starting a trip that's already running

    _tripStatus = TripStatus.inProgress;
    _tripDuration = Duration.zero;
    _isPaused = false;
    _startTripTimer();
    notifyListeners();
  }

  void pauseTrip() {
    if (_tripStatus != TripStatus.inProgress || _isPaused) return;

    _isPaused = true;
    _tripTimer?.cancel();
    notifyListeners();
  }

  void resumeTrip() {
    if (_tripStatus != TripStatus.inProgress || !_isPaused) return;

    _isPaused = false;
    _startTripTimer();
    notifyListeners();
  }

  void endTrip() {
    if (_tripStatus != TripStatus.inProgress) return;

    _tripStatus = TripStatus.completed;
    _isPaused = false;
    _tripTimer?.cancel();
    // Here you would also save the trip to the history
    notifyListeners();
  }

  void updateSpeed(double newSpeed) {
    _currentSpeed = newSpeed;
    notifyListeners();
  }

  void _startTripTimer() {
    _tripTimer?.cancel(); // Cancel any existing timer
    _tripTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _tripDuration += const Duration(seconds: 1);
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _tripTimer?.cancel();
    super.dispose();
  }
}
