import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Quick test to verify Supabase credentials are correct
Future<void> main() async {
  try {
    // Load environment variables
    await dotenv.load(fileName: ".env");
    
    final supabaseUrl = dotenv.env['SUPABASE_URL'];
    final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'];
    
    print('📡 Testing Supabase Connection...\n');
    print('URL: $supabaseUrl');
    print('Key: ${supabaseAnonKey?.substring(0, 20)}...\n');
    
    // Initialize Supabase
    await Supabase.initialize(
      url: supabaseUrl!,
      anonKey: supabaseAnonKey!,
    );
    
    final supabase = Supabase.instance.client;
    
    // Test 1: Check connection by querying database
    print('✅ Test 1: Checking database connection...');
    final response = await supabase
        .from('users')
        .select('count')
        .limit(1);
    
    print('✅ Database connection successful!');
    print('Response: $response\n');
    
    // Test 2: Check auth
    print('✅ Test 2: Checking auth service...');
    final session = supabase.auth.currentSession;
    print('Session status: ${session == null ? "No active session (expected)" : "Active session"}');
    
    print('\n🎉 ALL TESTS PASSED!');
    print('✅ Your Supabase credentials are CORRECT and WORKING!');
    
  } catch (e) {
    print('\n❌ CONNECTION FAILED!');
    print('Error: $e');
    print('\nPlease check:');
    print('1. SUPABASE_URL is correct');
    print('2. SUPABASE_ANON_KEY is correct');
    print('3. Your Supabase project is active');
    print('4. Database schema has been deployed');
  }
}
