import 'package:myfirst_app/models/driver_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DriverService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get current driver profile
  Future<Driver?> getCurrentDriverProfile() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final response = await _supabase
          .from('drivers')
          .select()
          .eq('id', user.id)
          .single();

      return Driver.fromMap(response);
    } on PostgrestException catch (e) {
      print('Error fetching driver profile: ${e.message}');
      return null;
    } catch (e) {
      print('Unexpected error: $e');
      return null;
    }
  }

  // Update driver profile
  Future<Driver?> updateDriverProfile(Driver driver) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final response = await _supabase
          .from('drivers')
          .update(driver.toMap())
          .eq('id', user.id)
          .select()
          .single();

      return Driver.fromMap(response);
    } on PostgrestException catch (e) {
      print('Error updating driver profile: ${e.message}');
      return null;
    } catch (e) {
      print('Unexpected error: $e');
      return null;
    }
  }

  // Update driver's online status
  Future<bool> updateDriverStatus(bool isOnline) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return false;

      await _supabase
          .from('drivers')
          .update({
            'is_online': isOnline,
            'last_active': DateTime.now().toIso8601String(),
          })
          .eq('id', user.id);

      return true;
    } catch (e) {
      print('Error updating driver status: $e');
      return false;
    }
  }

  // Get driver statistics
  Future<Map<String, dynamic>> getDriverStatistics(String driverId) async {
    try {
      // Get total trips
      final tripsResponse = await _supabase
          .from('trips')
          .select('count')
          .eq('driver_id', driverId)
          .single();

      // Get average rating
      final ratingResponse = await _supabase
          .rpc('get_driver_rating', params: {'driver_id': driverId});

      // Get total distance
      final distanceResponse = await _supabase
          .rpc('get_total_distance', params: {'driver_id': driverId});

      return {
        'totalTrips': tripsResponse['count'] ?? 0,
        'averageRating': (ratingResponse as num?)?.toDouble() ?? 0.0,
        'totalDistance': (distanceResponse as num?)?.toDouble() ?? 0.0,
      };
    } catch (e) {
      print('Error getting driver statistics: $e');
      return {
        'totalTrips': 0,
        'averageRating': 0.0,
        'totalDistance': 0.0,
      };
    }
  }

  // Update driver's current location
  Future<bool> updateDriverLocation(double latitude, double longitude) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return false;

      await _supabase.from('driver_locations').upsert({
        'driver_id': user.id,
        'location': 'POINT($longitude $latitude)', // PostGIS format
        'updated_at': DateTime.now().toIso8601String(),
      });

      return true;
    } catch (e) {
      print('Error updating driver location: $e');
      return false;
    }
  }
}
