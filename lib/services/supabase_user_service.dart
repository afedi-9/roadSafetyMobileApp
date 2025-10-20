import 'dart:io';
import 'package:flutter/material.dart';
import 'package:myfirst_app/config/supabase_config.dart';

class SupabaseUserService {
  static final SupabaseUserService _instance = SupabaseUserService._internal();
  factory SupabaseUserService() => _instance;
  SupabaseUserService._internal();

  /// Get user profile by ID
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final response = await supabase
          .from('users')
          .select()
          .eq('id', userId)
          .single();

      debugPrint('✅ User profile retrieved: ${response['email']}');
      return response;
    } catch (e) {
      debugPrint('❌ Get user profile error: $e');
      return null;
    }
  }

  /// Get current user profile
  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    final userId = getCurrentUserId();
    if (userId == null) return null;
    return await getUserProfile(userId);
  }

  /// Update user profile
  Future<bool> updateUserProfile({
    String? fullName,
    String? phoneNumber,
    String? licenseNumber,
    String? vehicleNumber,
    String? vehicleType,
    DateTime? dateOfBirth,
  }) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) throw Exception('No user logged in');

      final updates = <String, dynamic>{};
      if (fullName != null) updates['full_name'] = fullName;
      if (phoneNumber != null) updates['phone_number'] = phoneNumber;
      if (licenseNumber != null) updates['license_number'] = licenseNumber;
      if (vehicleNumber != null) updates['vehicle_number'] = vehicleNumber;
      if (vehicleType != null) updates['vehicle_type'] = vehicleType;
      if (dateOfBirth != null) updates['date_of_birth'] = dateOfBirth.toIso8601String();

      await supabase
          .from('users')
          .update(updates)
          .eq('id', userId);

      debugPrint('✅ User profile updated successfully');
      return true;
    } catch (e) {
      debugPrint('❌ Update user profile error: $e');
      return false;
    }
  }

  /// Upload user avatar
  Future<String?> uploadAvatar(String filePath) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) throw Exception('No user logged in');

      final fileName = '$userId-${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      // Upload to Supabase Storage
      await supabase.storage
          .from('avatars')
          .upload(fileName, File(filePath));

      // Get public URL
      final imageUrl = supabase.storage
          .from('avatars')
          .getPublicUrl(fileName);

      // Update user profile
      await supabase
          .from('users')
          .update({'avatar_url': imageUrl})
          .eq('id', userId);

      debugPrint('✅ Avatar uploaded: $imageUrl');
      return imageUrl;
    } catch (e) {
      debugPrint('❌ Avatar upload error: $e');
      return null;
    }
  }

  /// Get user statistics
  Future<Map<String, dynamic>?> getUserStats(String userId) async {
    try {
      final response = await supabase
          .from('users')
          .select('safety_score, total_trips, total_reports, total_distance_km')
          .eq('id', userId)
          .single();

      return response;
    } catch (e) {
      debugPrint('❌ Get user stats error: $e');
      return null;
    }
  }

  /// Update user safety score
  Future<bool> updateSafetyScore(String userId, int newScore) async {
    try {
      await supabase
          .from('users')
          .update({'safety_score': newScore})
          .eq('id', userId);

      debugPrint('✅ Safety score updated: $newScore');
      return true;
    } catch (e) {
      debugPrint('❌ Update safety score error: $e');
      return false;
    }
  }

  /// Get top safe drivers (leaderboard)
  Future<List<Map<String, dynamic>>> getTopSafeDrivers({int limit = 10}) async {
    try {
      final response = await supabase
          .from('users')
          .select('id, full_name, email, safety_score, total_trips, total_distance_km')
          .eq('role', 'driver')
          .gt('total_trips', 0)
          .order('safety_score', ascending: false)
          .order('total_trips', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('❌ Get top drivers error: $e');
      return [];
    }
  }

  /// Verify user
  Future<bool> verifyUser(String userId) async {
    try {
      await supabase
          .from('users')
          .update({
            'is_verified': true,
            'verified_at': DateTime.now().toIso8601String(),
          })
          .eq('id', userId);

      debugPrint('✅ User verified: $userId');
      return true;
    } catch (e) {
      debugPrint('❌ Verify user error: $e');
      return false;
    }
  }

  /// Get all users (admin only)
  Future<List<Map<String, dynamic>>> getAllUsers({String? role}) async {
    try {
      var query = supabase.from('users').select();
      
      if (role != null) {
        query = query.eq('role', role);
      }

      final response = await query.order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('❌ Get all users error: $e');
      return [];
    }
  }

  /// Search users by name or email
  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    try {
      final response = await supabase
          .from('users')
          .select()
          .or('full_name.ilike.%$query%,email.ilike.%$query%')
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('❌ Search users error: $e');
      return [];
    }
  }
}
