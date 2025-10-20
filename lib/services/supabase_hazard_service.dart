import 'dart:io';
import 'package:flutter/material.dart';
import 'package:myfirst_app/config/supabase_config.dart';

class SupabaseHazardService {
  static final SupabaseHazardService _instance = SupabaseHazardService._internal();
  factory SupabaseHazardService() => _instance;
  SupabaseHazardService._internal();

  /// Report a hazard
  Future<String?> reportHazard({
    required String type,
    required String severity,
    required double latitude,
    required double longitude,
    String? description,
    String? address,
    File? photo,
  }) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) throw Exception('No user logged in');

      String? photoUrl;

      // Upload photo if provided
      if (photo != null) {
        photoUrl = await _uploadHazardPhoto(photo);
      }

      // Create hazard report
      final hazardData = {
        'type': type,
        'severity': severity,
        'latitude': latitude,
        'longitude': longitude,
        'location': 'POINT($longitude $latitude)',
        'description': description,
        'address': address,
        'photo_url': photoUrl,
        'reported_by': userId,
        'status': 'active',
        'created_at': DateTime.now().toIso8601String(),
      };

      final response = await supabase
          .from('hazards')
          .insert(hazardData)
          .select()
          .single();

      debugPrint('✅ Hazard reported: ${response['id']}');
      return response['id'];
    } catch (e) {
      debugPrint('❌ Report hazard error: $e');
      return null;
    }
  }

  /// Upload hazard photo
  Future<String?> _uploadHazardPhoto(File photo) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      await supabase.storage
          .from('hazard-photos')
          .upload(fileName, photo);

      final imageUrl = supabase.storage
          .from('hazard-photos')
          .getPublicUrl(fileName);

      debugPrint('✅ Hazard photo uploaded: $imageUrl');
      return imageUrl;
    } catch (e) {
      debugPrint('❌ Photo upload error: $e');
      return null;
    }
  }

  /// Get nearby hazards
  Future<List<Map<String, dynamic>>> getNearbyHazards({
    required double latitude,
    required double longitude,
    int radiusMeters = 5000,
  }) async {
    try {
      final response = await supabase.rpc(
        'get_nearby_hazards',
        params: {
          'user_lat': latitude,
          'user_lng': longitude,
          'radius_meters': radiusMeters,
        },
      );

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('❌ Get nearby hazards error: $e');
      return [];
    }
  }

  /// Get all active hazards
  Future<List<Map<String, dynamic>>> getActiveHazards({int limit = 50}) async {
    try {
      final response = await supabase
          .from('hazards')
          .select('*, users(full_name)')
          .eq('status', 'active')
          .order('created_at', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('❌ Get active hazards error: $e');
      return [];
    }
  }

  /// Get user's reported hazards
  Future<List<Map<String, dynamic>>> getUserHazards() async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) return [];

      final response = await supabase
          .from('hazards')
          .select()
          .eq('reported_by', userId)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('❌ Get user hazards error: $e');
      return [];
    }
  }

  /// Update hazard status (admin)
  Future<bool> updateHazardStatus({
    required String hazardId,
    required String status,
  }) async {
    try {
      final updates = <String, dynamic>{
        'status': status,
      };

      if (status == 'resolved') {
        updates['resolved_at'] = DateTime.now().toIso8601String();
      }

      await supabase
          .from('hazards')
          .update(updates)
          .eq('id', hazardId);

      debugPrint('✅ Hazard status updated: $status');
      return true;
    } catch (e) {
      debugPrint('❌ Update hazard status error: $e');
      return false;
    }
  }

  /// Verify hazard (admin)
  Future<bool> verifyHazard(String hazardId) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) throw Exception('No user logged in');

      await supabase
          .from('hazards')
          .update({
            'verified': true,
            'verified_by': userId,
            'verified_at': DateTime.now().toIso8601String(),
          })
          .eq('id', hazardId);

      debugPrint('✅ Hazard verified: $hazardId');
      return true;
    } catch (e) {
      debugPrint('❌ Verify hazard error: $e');
      return false;
    }
  }

  /// Increment hazard views
  Future<void> incrementHazardViews(String hazardId) async {
    try {
      await supabase.rpc('increment', params: {
        'row_id': hazardId,
        'table_name': 'hazards',
        'column_name': 'views_count',
      });
    } catch (e) {
      debugPrint('❌ Increment views error: $e');
    }
  }

  /// Get hazard statistics
  Future<Map<String, dynamic>?> getHazardStats() async {
    try {
      final response = await supabase
          .from('hazards')
          .select();

      if (response.isEmpty) {
        return {
          'total_hazards': 0,
          'active_hazards': 0,
          'resolved_hazards': 0,
          'verified_hazards': 0,
        };
      }

      final hazards = List<Map<String, dynamic>>.from(response);
      
      return {
        'total_hazards': hazards.length,
        'active_hazards': hazards.where((h) => h['status'] == 'active').length,
        'resolved_hazards': hazards.where((h) => h['status'] == 'resolved').length,
        'verified_hazards': hazards.where((h) => h['verified'] == true).length,
      };
    } catch (e) {
      debugPrint('❌ Get hazard stats error: $e');
      return null;
    }
  }

  /// Delete hazard
  Future<bool> deleteHazard(String hazardId) async {
    try {
      await supabase
          .from('hazards')
          .delete()
          .eq('id', hazardId);

      debugPrint('✅ Hazard deleted: $hazardId');
      return true;
    } catch (e) {
      debugPrint('❌ Delete hazard error: $e');
      return false;
    }
  }

  /// Listen to hazard updates (real-time)
  Stream<List<Map<String, dynamic>>> watchActiveHazards() {
    return supabase
        .from('hazards')
        .stream(primaryKey: ['id'])
        .eq('status', 'active')
        .order('created_at', ascending: false);
  }

  /// Listen to nearby hazards (real-time)
  Stream<List<Map<String, dynamic>>> watchNearbyHazards({
    required double latitude,
    required double longitude,
    int radiusMeters = 5000,
  }) {
    // Note: Real-time streams don't support RPC calls
    // So we'll filter client-side or use periodic polling
    return supabase
        .from('hazards')
        .stream(primaryKey: ['id'])
        .eq('status', 'active')
        .order('created_at', ascending: false);
  }
}
