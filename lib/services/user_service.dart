import 'package:flutter/foundation.dart';
import 'package:myfirst_app/models/user_model.dart';
import 'package:myfirst_app/config/supabase_config.dart';

class UserService {
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();

  // Get all users from Supabase
  Future<List<User>> getAllUsers() async {
    try {
      final response = await supabase
          .from('users')
          .select()
          .order('created_at', ascending: false);

      final users = (response as List).map((data) {
        return User(
          id: data['id'],
          email: data['email'],
          phoneNumber: data['phone_number'] ?? '',
          fullName: data['full_name'] ?? 'Unknown User',
          userType: _mapRole(data['role']),
          profileImage: data['avatar_url'],
          createdAt: DateTime.parse(data['created_at']),
          updatedAt: DateTime.parse(data['updated_at'] ?? data['created_at']),
        );
      }).toList();

      return users;
    } catch (e) {
      debugPrint('❌ Error loading users: $e');
      rethrow;
    }
  }

  // Map database role to UserType
  UserType _mapRole(String? role) {
    switch (role?.toLowerCase()) {
      case 'admin':
        return UserType.admin;
      case 'driver':
        return UserType.driver;
      case 'user':
        return UserType.officer; // Map 'user' to 'officer' for compatibility
      default:
        return UserType.driver;
    }
  }

  // Map UserType to database role
  String _mapUserType(UserType userType) {
    switch (userType) {
      case UserType.admin:
        return 'admin';
      case UserType.driver:
        return 'driver';
      case UserType.officer:
        return 'user'; // Map 'officer' to 'user' for compatibility
    }
  }

  // Get users by type from Supabase
  Future<List<User>> getUsersByType(UserType userType) async {
    try {
      final role = _mapUserType(userType);
      final response = await supabase
          .from('users')
          .select()
          .eq('role', role)
          .order('created_at', ascending: false);

      final users = (response as List).map((data) {
        return User(
          id: data['id'],
          email: data['email'],
          phoneNumber: data['phone_number'] ?? '',
          fullName: data['full_name'] ?? 'Unknown User',
          userType: _mapRole(data['role']),
          profileImage: data['avatar_url'],
          createdAt: DateTime.parse(data['created_at']),
          updatedAt: DateTime.parse(data['updated_at'] ?? data['created_at']),
        );
      }).toList();

      return users;
    } catch (e) {
      debugPrint('❌ Error loading users by type: $e');
      rethrow;
    }
  }

  // Search users by name or email in Supabase
  Future<List<User>> searchUsers(String query) async {
    try {
      if (query.isEmpty) return await getAllUsers();

      final response = await supabase
          .from('users')
          .select()
          .or('full_name.ilike.%$query%,email.ilike.%$query%')
          .order('created_at', ascending: false);

      final users = (response as List).map((data) {
        return User(
          id: data['id'],
          email: data['email'],
          phoneNumber: data['phone_number'] ?? '',
          fullName: data['full_name'] ?? 'Unknown User',
          userType: _mapRole(data['role']),
          profileImage: data['avatar_url'],
          createdAt: DateTime.parse(data['created_at']),
          updatedAt: DateTime.parse(data['updated_at'] ?? data['created_at']),
        );
      }).toList();

      return users;
    } catch (e) {
      debugPrint('❌ Error searching users: $e');
      rethrow;
    }
  }

  // Get user by ID from Supabase
  Future<User?> getUserById(String id) async {
    try {
      final response = await supabase
          .from('users')
          .select()
          .eq('id', id)
          .single();

      return User(
        id: response['id'],
        email: response['email'],
        phoneNumber: response['phone_number'] ?? '',
        fullName: response['full_name'] ?? 'Unknown User',
        userType: _mapRole(response['role']),
        profileImage: response['avatar_url'],
        createdAt: DateTime.parse(response['created_at']),
        updatedAt: DateTime.parse(response['updated_at'] ?? response['created_at']),
      );
    } catch (e) {
      debugPrint('❌ Error getting user by ID: $e');
      return null;
    }
  }

  // Add new user to Supabase
  Future<bool> addUser(User user) async {
    try {
      // Note: In a real app, user creation should go through Supabase Auth
      // This is for admin-created users only
      // Let Supabase generate the UUID automatically
      await supabase.from('users').insert({
        // Remove 'id' - let Supabase auto-generate UUID
        'email': user.email,
        'phone_number': user.phoneNumber,
        'full_name': user.fullName,
        'role': _mapUserType(user.userType),
        'avatar_url': user.profileImage,
        // Remove timestamps - let Supabase handle with DEFAULT NOW()
      });

      return true;
    } catch (e) {
      debugPrint('❌ Error adding user: $e');
      if (e.toString().contains('duplicate key')) {
        if (e.toString().contains('email')) {
          throw Exception('Email already exists');
        } else if (e.toString().contains('phone')) {
          throw Exception('Phone number already exists');
        }
      }
      rethrow;
    }
  }

  // Update user in Supabase
  Future<bool> updateUser(User updatedUser) async {
    try {
      await supabase
          .from('users')
          .update({
            'email': updatedUser.email,
            'phone_number': updatedUser.phoneNumber,
            'full_name': updatedUser.fullName,
            'role': _mapUserType(updatedUser.userType),
            'avatar_url': updatedUser.profileImage,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', updatedUser.id);

      return true;
    } catch (e) {
      debugPrint('❌ Error updating user: $e');
      if (e.toString().contains('duplicate key')) {
        if (e.toString().contains('email')) {
          throw Exception('Email already exists');
        } else if (e.toString().contains('phone')) {
          throw Exception('Phone number already exists');
        }
      }
      rethrow;
    }
  }

  // Delete user from Supabase
  Future<bool> deleteUser(String userId) async {
    try {
      await supabase
          .from('users')
          .delete()
          .eq('id', userId);

      return true;
    } catch (e) {
      debugPrint('❌ Error deleting user: $e');
      rethrow;
    }
  }

  // Get user statistics from Supabase
  Future<Map<String, int>> getUserStats() async {
    try {
      // Get total counts by role
      final totalResponse = await supabase
          .from('users')
          .select('role')
          .count();

      final driversResponse = await supabase
          .from('users')
          .select('role')
          .eq('role', 'driver')
          .count();

      final usersResponse = await supabase
          .from('users')
          .select('role')
          .eq('role', 'user')
          .count();

      final adminsResponse = await supabase
          .from('users')
          .select('role')
          .eq('role', 'admin')
          .count();

      // Recent users (last 7 days)
      final weekAgo = DateTime.now().subtract(const Duration(days: 7));
      final recentResponse = await supabase
          .from('users')
          .select('created_at')
          .gte('created_at', weekAgo.toIso8601String())
          .count();

      return {
        'total': totalResponse.count,
        'drivers': driversResponse.count,
        'officers': usersResponse.count, // Map 'user' to 'officers'
        'admins': adminsResponse.count,
        'recent': recentResponse.count,
      };
    } catch (e) {
      debugPrint('❌ Error getting user stats: $e');
      return {
        'total': 0,
        'drivers': 0,
        'officers': 0,
        'admins': 0,
        'recent': 0,
      };
    }
  }

  // Generate unique ID for new users (UUID will be generated by Supabase)
  String generateUserId() {
    // This is now handled by Supabase's uuid_generate_v4()
    // But we can still provide a fallback
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'user_$timestamp';
  }
}
