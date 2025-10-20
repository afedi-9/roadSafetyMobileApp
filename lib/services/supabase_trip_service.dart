import 'package:flutter/material.dart';
import 'package:myfirst_app/config/supabase_config.dart';
import 'package:myfirst_app/models/trip.dart';

class SupabaseTripService {
  static final SupabaseTripService _instance = SupabaseTripService._internal();
  factory SupabaseTripService() => _instance;
  SupabaseTripService._internal();

  /// Save trip to database
  Future<String?> saveTrip(Trip trip) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) throw Exception('No user logged in');

      // Prepare waypoints for JSONB storage
      final waypointsJson = trip.waypoints.map((w) => w.toJson()).toList();

      // Prepare trip data
      final tripData = {
        'id': trip.id,
        'user_id': userId,
        'start_time': trip.startTime.toIso8601String(),
        'end_time': trip.endTime?.toIso8601String(),
        'route': trip.route,
        'distance_km': trip.totalDistance,
        'duration_seconds': trip.duration,
        'avg_speed_kmh': trip.avgSpeed,
        'max_speed_kmh': trip.maxSpeed,
        'safety_score': trip.safetyScore,
        'hazards_encountered': trip.hazardsEncountered,
        'waypoints': waypointsJson,
        'status': 'completed',
      };

      // Add start/end locations if available
      if (trip.waypoints.isNotEmpty) {
        final first = trip.waypoints.first;
        final last = trip.waypoints.last;
        tripData['start_location'] = 'POINT(${first.longitude} ${first.latitude})';
        tripData['end_location'] = 'POINT(${last.longitude} ${last.latitude})';
      }

      final response = await supabase
          .from('trips')
          .insert(tripData)
          .select()
          .single();

      debugPrint('✅ Trip saved: ${response['id']}');
      return response['id'];
    } catch (e) {
      debugPrint('❌ Save trip error: $e');
      return null;
    }
  }

  /// Get user trips
  Future<List<Map<String, dynamic>>> getUserTrips({int limit = 10}) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) return [];

      final response = await supabase
          .from('trips')
          .select()
          .eq('user_id', userId)
          .order('start_time', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('❌ Get user trips error: $e');
      return [];
    }
  }

  /// Get trip by ID
  Future<Map<String, dynamic>?> getTripById(String tripId) async {
    try {
      final response = await supabase
          .from('trips')
          .select()
          .eq('id', tripId)
          .single();

      return response;
    } catch (e) {
      debugPrint('❌ Get trip error: $e');
      return null;
    }
  }

  /// Get trip statistics
  Future<Map<String, dynamic>?> getTripStats() async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) return null;

      final response = await supabase
          .from('trips')
          .select()
          .eq('user_id', userId);

      if (response.isEmpty) {
        return {
          'total_trips': 0,
          'total_distance': 0.0,
          'total_duration': 0,
          'avg_speed': 0.0,
          'avg_safety_score': 100,
        };
      }

      final trips = List<Map<String, dynamic>>.from(response);
      
      final totalTrips = trips.length;
      final totalDistance = trips.fold<double>(
        0.0, 
        (sum, trip) => sum + (trip['distance_km'] as num).toDouble(),
      );
      final totalDuration = trips.fold<int>(
        0, 
        (sum, trip) => sum + (trip['duration_seconds'] as int),
      );
      final avgSpeed = trips.fold<double>(
        0.0, 
        (sum, trip) => sum + (trip['avg_speed_kmh'] as num).toDouble(),
      ) / totalTrips;
      final avgSafetyScore = trips.fold<int>(
        0, 
        (sum, trip) => sum + (trip['safety_score'] as int),
      ) ~/ totalTrips;

      return {
        'total_trips': totalTrips,
        'total_distance': totalDistance,
        'total_duration': totalDuration,
        'avg_speed': avgSpeed,
        'avg_safety_score': avgSafetyScore,
      };
    } catch (e) {
      debugPrint('❌ Get trip stats error: $e');
      return null;
    }
  }

  /// Get all trips (admin only)
  Future<List<Map<String, dynamic>>> getAllTrips({int limit = 50}) async {
    try {
      final response = await supabase
          .from('trips')
          .select('*, users(full_name, email)')
          .order('start_time', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('❌ Get all trips error: $e');
      return [];
    }
  }

  /// Delete trip
  Future<bool> deleteTrip(String tripId) async {
    try {
      await supabase
          .from('trips')
          .delete()
          .eq('id', tripId);

      debugPrint('✅ Trip deleted: $tripId');
      return true;
    } catch (e) {
      debugPrint('❌ Delete trip error: $e');
      return false;
    }
  }

  /// Listen to trip updates (real-time)
  Stream<List<Map<String, dynamic>>> watchUserTrips() {
    final userId = getCurrentUserId();
    if (userId == null) {
      return Stream.value([]);
    }

    return supabase
        .from('trips')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('start_time', ascending: false);
  }
}
