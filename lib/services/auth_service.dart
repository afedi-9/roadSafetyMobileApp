// Temporarily commented out Supabase for build testing
// import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart' as app_models;
import '../models/user_model.dart' show UserType;

typedef User = app_models.User;

// Helper function to safely convert dynamic to DateTime
DateTime _parseDateTime(dynamic date) {
  if (date == null) return DateTime.now();
  if (date is DateTime) return date;
  if (date is String) return DateTime.parse(date);
  return DateTime.now();
}

class AuthService {
  // Mock AuthService for testing without Supabase
  User? _currentUser;

  // Get current user
  User? get currentUser => _currentUser;

  // Check if user is logged in
  bool get isAuthenticated => _currentUser != null;

  // Email & Password Sign Up
  Future<User> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    UserType userType = UserType.driver,
  }) async {
    // Mock signup - just create a user
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
    
    final user = User(
      id: 'mock_user_${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      phoneNumber: phoneNumber,
      fullName: fullName,
      userType: userType,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    _currentUser = user;
    return user;
  }

  // Email & Password Login
  Future<User> signInWithEmail({
    required String email,
    required String password,
  }) async {
    // Mock login - accept any credentials
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
    
    final user = User(
      id: 'mock_user_login',
      email: email,
      phoneNumber: '+233501234567',
      fullName: 'Test Driver',
      userType: UserType.driver,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      updatedAt: DateTime.now(),
    );
    
    _currentUser = user;
    return user;
  }

  // Sign Out
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 200)); // Quick network simulation
    _currentUser = null;
  }

  // Reset Password
  Future<void> resetPassword(String email) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
    // Mock - just pretend we sent an email
  }
}
