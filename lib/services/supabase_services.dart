/// Supabase Services - Single import file for all services
/// 
/// Usage:
/// import 'package:myfirst_app/services/supabase_services.dart';
/// 
/// Then access:
/// - authService.signIn(...)
/// - userService.getUserProfile(...)
/// - tripService.saveTrip(...)
/// - hazardService.reportHazard(...)
/// - emergencyService.sendSOSAlert(...)
/// - notificationService.getNotifications(...)

export 'supabase_auth_service.dart';
export 'supabase_user_service.dart';
export 'supabase_trip_service.dart';
export 'supabase_hazard_service.dart';
export 'supabase_emergency_service.dart';
export 'supabase_notification_service.dart';

// Singleton instances for easy access
import 'supabase_auth_service.dart';
import 'supabase_user_service.dart';
import 'supabase_trip_service.dart';
import 'supabase_hazard_service.dart';
import 'supabase_emergency_service.dart';
import 'supabase_notification_service.dart';

// Global service instances
final authService = SupabaseAuthService();
final userService = SupabaseUserService();
final tripService = SupabaseTripService();
final hazardService = SupabaseHazardService();
final emergencyService = SupabaseEmergencyService();
final notificationService = SupabaseNotificationService();
