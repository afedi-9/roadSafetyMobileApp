import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myfirst_app/config/supabase_config.dart';

class SupabaseAuthService {
  static final SupabaseAuthService _instance = SupabaseAuthService._internal();
  factory SupabaseAuthService() => _instance;
  SupabaseAuthService._internal();

  // Auth state stream
  Stream<AuthState> get authStateChanges => supabase.auth.onAuthStateChange;

  // Get current user
  User? get currentUser => supabase.auth.currentUser;

  // Check if authenticated
  bool get isAuthenticated => currentUser != null;

  /// Sign up with email and password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? phoneNumber,
    String? licenseNumber,
    String? vehicleNumber,
    String? vehicleType,
  }) async {
    try {
      // Sign up user
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'role': role,
        },
      );

      if (response.user != null) {
        // Create user profile in database
        await supabase.from('users').insert({
          'id': response.user!.id,
          'email': email,
          'full_name': fullName,
          'role': role,
          'phone_number': phoneNumber,
          'license_number': licenseNumber,
          'vehicle_number': vehicleNumber,
          'vehicle_type': vehicleType,
          'created_at': DateTime.now().toIso8601String(),
        });

        debugPrint('✅ User signed up successfully: ${response.user!.email}');
      }

      return response;
    } catch (e) {
      debugPrint('❌ Sign up error: $e');
      rethrow;
    }
  }

  /// Sign in with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        // Update last login
        await supabase.from('users').update({
          'last_login_at': DateTime.now().toIso8601String(),
        }).eq('id', response.user!.id);

        debugPrint('✅ User signed in successfully: ${response.user!.email}');
      }

      return response;
    } catch (e) {
      debugPrint('❌ Sign in error: $e');
      rethrow;
    }
  }

  /// Sign in with Google (OAuth)
  Future<bool> signInWithGoogle() async {
    try {
      final response = await supabase.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'io.supabase.flutterdemo://login-callback/',
      );

      debugPrint('✅ Google sign in initiated');
      return response;
    } catch (e) {
      debugPrint('❌ Google sign in error: $e');
      rethrow;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await supabase.auth.signOut();
      debugPrint('✅ User signed out successfully');
    } catch (e) {
      debugPrint('❌ Sign out error: $e');
      rethrow;
    }
  }

  /// Reset password
  Future<void> resetPassword({required String email}) async {
    try {
      await supabase.auth.resetPasswordForEmail(email);
      debugPrint('✅ Password reset email sent to: $email');
    } catch (e) {
      debugPrint('❌ Password reset error: $e');
      rethrow;
    }
  }

  /// Update password
  Future<UserResponse> updatePassword({required String newPassword}) async {
    try {
      final response = await supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      debugPrint('✅ Password updated successfully');
      return response;
    } catch (e) {
      debugPrint('❌ Password update error: $e');
      rethrow;
    }
  }

  /// Get user role from database
  Future<String?> getUserRole() async {
    try {
      final userId = currentUser?.id;
      if (userId == null) return null;

      final response = await supabase
          .from('users')
          .select('role')
          .eq('id', userId)
          .single();

      return response['role'] as String?;
    } catch (e) {
      debugPrint('❌ Get user role error: $e');
      return null;
    }
  }

  /// Check if user has specific role
  Future<bool> hasRole(String role) async {
    final userRole = await getUserRole();
    return userRole == role;
  }

  /// Check if user is admin
  Future<bool> isAdmin() async {
    return await hasRole('admin');
  }

  /// Check if user is driver
  Future<bool> isDriver() async {
    return await hasRole('driver');
  }

  /// Delete account
  Future<void> deleteAccount() async {
    try {
      final userId = currentUser?.id;
      if (userId == null) throw Exception('No user logged in');

      // Delete user data (CASCADE will handle related records)
      await supabase.from('users').delete().eq('id', userId);

      // Sign out
      await signOut();

      debugPrint('✅ Account deleted successfully');
    } catch (e) {
      debugPrint('❌ Account deletion error: $e');
      rethrow;
    }
  }
}
