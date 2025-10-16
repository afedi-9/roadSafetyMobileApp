import 'dart:async';
import 'package:flutter/material.dart';
import '../models/trip_model.dart';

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
  Timer? _tripTimer;

  TripStatus get tripStatus => _tripStatus;
  Duration get tripDuration => _tripDuration;
  double get currentSpeed => _currentSpeed;

  // Load trip history (in a real app, this would fetch from an API)
  Future<void> loadTripHistory() async {
    _setLoading(true);
    _setError(null);

    try {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 800));
      
      // Mock data - in a real app, this would come from an API
      _tripHistory = [
        Trip(
          id: '1',
          destination: 'Work',
          startTime: DateTime.now().subtract(const Duration(days: 2, hours: 4)),
          endTime: DateTime.now().subtract(const Duration(days: 2)),
          duration: const Duration(hours: 4),
          distance: 25.5,
          averageSpeed: 63.8,
          fatigueLevel: 4.2,
          notes: 'Morning commute with moderate traffic',
        ),
        Trip(
          id: '2',
          destination: 'Home',
          startTime: DateTime.now().subtract(const Duration(days: 1, hours: 8)),
          endTime: DateTime.now().subtract(const Duration(days: 1, hours: 7)),
          duration: const Duration(hours: 1),
          distance: 12.3,
          averageSpeed: 45.2,
          fatigueLevel: 2.1,
          notes: 'Evening drive with light traffic',
        ),
      ];
      
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load trip history');
      _setLoading(false);
      rethrow;
    }
  }

  // Add a new trip to history
  Future<void> addTrip(Trip trip) async {
    _setLoading(true);
    _setError(null);

    try {
      // In a real app, this would save to an API
      await Future.delayed(const Duration(milliseconds: 500));
      _tripHistory = [trip, ..._tripHistory];
      _setLoading(false);
    } catch (e) {
      _setError('Failed to save trip');
      _setLoading(false);
      rethrow;
    }
  }

  // Clear all trip history
  Future<void> clearTripHistory() async {
    _setLoading(true);
    _setError(null);

    try {
      // In a real app, this would make an API call
      await Future.delayed(const Duration(milliseconds: 500));
      _tripHistory = [];
      _setLoading(false);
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

  void startTrip() {
    if (_tripStatus == TripStatus.inProgress) return; // Prevent starting a trip that's already running

    _tripStatus = TripStatus.inProgress;
    _tripDuration = Duration.zero;
    _startTripTimer();
    notifyListeners();
  }

  void endTrip() {
    if (_tripStatus != TripStatus.inProgress) return;

    _tripStatus = TripStatus.completed;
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
