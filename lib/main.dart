import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:myfirst_app/redux/store.dart';
import 'package:myfirst_app/screens/admin/admin_dashboard_redesigned.dart';
import 'package:myfirst_app/screens/auth/forgot_password_screen.dart';
import 'package:myfirst_app/screens/auth/login_screen_redesigned.dart';
import 'package:myfirst_app/screens/auth/register_screen_redesigned.dart';
import 'package:myfirst_app/screens/splash/splash_screen.dart';
import 'package:myfirst_app/screens/onboarding/onboarding_screen.dart';
import 'package:myfirst_app/screens/auth/welcome_screen_redesigned.dart';
import 'package:myfirst_app/screens/home/home_screen_professional.dart';
import 'package:myfirst_app/screens/home/driver_dashboard_professional.dart';
import 'package:myfirst_app/screens/hazard/report_hazard_screen_professional.dart';
import 'package:myfirst_app/screens/safety/safety_tips_screen.dart';
import 'package:myfirst_app/screens/trip/simple_trip_screen.dart';
import 'package:myfirst_app/screens/trip/trip_history_screen.dart';
import 'package:myfirst_app/screens/emergency/emergency_screen_professional.dart';
import 'package:myfirst_app/screens/emergency/manage_contacts_screen.dart';
import 'package:myfirst_app/screens/analytics/analytics_screen.dart';
import 'package:myfirst_app/screens/help/help_screen.dart';
import 'package:myfirst_app/screens/settings/settings_screen_new.dart' as settings;
import 'package:myfirst_app/screens/profile/profile_screen_professional.dart';
import 'package:myfirst_app/screens/admin/user_management_screen.dart';
import 'package:myfirst_app/screens/admin/reports_dashboard_screen.dart';
import 'package:myfirst_app/screens/admin/analytics_dashboard_screen.dart';
import 'package:myfirst_app/theme/app_theme.dart';
import 'package:myfirst_app/theme/theme_manager.dart';
import 'package:provider/provider.dart';
import 'package:myfirst_app/providers/emergency_provider.dart';
import 'package:myfirst_app/providers/trip_provider.dart';
import 'package:myfirst_app/config/supabase_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase backend
  try {
    await initializeSupabase();
  } catch (e) {
    debugPrint('⚠️ Supabase initialization failed: $e');
    debugPrint('App will run with limited functionality');
  }
  
  // Initialize theme manager
  final themeManager = ThemeManager();
  await themeManager.loadTheme();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => themeManager),
        ChangeNotifierProvider(create: (_) => EmergencyProvider()..loadContacts()),
        ChangeNotifierProvider(create: (_) => TripProvider()),
      ],
      child: const MyApp(),
    ),
  );
  
  // TODO: Remove this in production - for testing admin access
  // Uncomment to test admin dashboard directly
  // runApp(
  //   StoreProvider(
  //     store: store,
  //     child: MaterialApp(
  //       home: const AdminDashboardScreen(),
  //       theme: AppTheme.lightTheme,
  //     ),
  //   ),
  // );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeManager = Provider.of<ThemeManager>(context);
    
    return StoreProvider(
      store: store,
      child: MaterialApp(
        title: 'Ghana Road Safety',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeManager.themeMode,
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/onboarding': (context) => const OnboardingScreen(),
          '/welcome': (context) => const WelcomeScreenRedesigned(),
          '/login': (context) => const LoginScreenRedesigned(),
          '/register': (context) => const RegisterScreenRedesigned(),
          '/forgot-password': (context) => const ForgotPasswordScreen(),
          '/home': (context) => const HomeScreenProfessional(),
          '/driver': (context) => const DriverDashboardProfessional(userName: 'Driver'),
          '/admin': (context) => const AdminDashboardRedesigned(),
          '/report-hazard': (context) => const ReportHazardScreenProfessional(),
          '/safety-tips': (context) => const SafetyTipsScreen(),
          '/trip': (context) => const SimpleTripScreen(),
          '/trip-history': (context) => const TripHistoryScreen(),
          '/emergency': (context) => const EmergencyScreenProfessional(),
          '/manage-contacts': (context) => const ManageContactsScreen(),
          '/analytics': (context) => const AnalyticsScreen(),
          '/help': (context) => const HelpScreen(),
          '/settings': (context) => const settings.SettingsScreen(),
          '/profile': (context) => const ProfileScreenProfessional(),
          '/user-management': (context) => const UserManagementScreen(),
          '/reports-dashboard': (context) => const ReportsDashboardScreen(),
          '/analytics-dashboard': (context) => const AnalyticsDashboardScreen(),
        },
        onGenerateRoute: (settings) {
          // Handle deep linking or custom routes here
          if (settings.name == '/admin-dashboard') {
            return MaterialPageRoute(
              builder: (context) => const AdminDashboardRedesigned(),
            );
          }
          return null;
        },
      ),
    );
  }
}
