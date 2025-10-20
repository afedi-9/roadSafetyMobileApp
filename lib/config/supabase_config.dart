import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase client singleton
final supabase = Supabase.instance.client;

/// Initialize Supabase
Future<void> initializeSupabase() async {
  // Load environment variables
  await dotenv.load(fileName: ".env");

  final supabaseUrl = dotenv.env['SUPABASE_URL'];
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'];

  if (supabaseUrl == null || supabaseAnonKey == null) {
    throw Exception(
      'Supabase credentials not found! Please add SUPABASE_URL and SUPABASE_ANON_KEY to .env file',
    );
  }

  // Initialize Supabase
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
    ),
    realtimeClientOptions: const RealtimeClientOptions(
      logLevel: RealtimeLogLevel.info,
    ),
  );

  debugPrint('✅ Supabase initialized successfully');
  debugPrint('📍 URL: $supabaseUrl');
}

/// Check if user is authenticated
bool isAuthenticated() {
  return supabase.auth.currentSession != null;
}

/// Get current user ID
String? getCurrentUserId() {
  return supabase.auth.currentUser?.id;
}

/// Get current user email
String? getCurrentUserEmail() {
  return supabase.auth.currentUser?.email;
}

/// Get current user role
Future<String?> getCurrentUserRole() async {
  final userId = getCurrentUserId();
  if (userId == null) return null;

  try {
    final response = await supabase
        .from('users')
        .select('role')
        .eq('id', userId)
        .single();
    
    return response['role'] as String?;
  } catch (e) {
    debugPrint('Error getting user role: $e');
    return null;
  }
}
