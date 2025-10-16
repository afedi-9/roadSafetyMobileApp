import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:myfirst_app/redux/store.dart';
import 'package:myfirst_app/screens/admin/admin_dashboard_screen.dart';
import 'package:myfirst_app/screens/auth/forgot_password_screen.dart';
import 'package:myfirst_app/screens/auth/login_screen.dart';
import 'package:myfirst_app/screens/auth/register_screen.dart';
import 'package:myfirst_app/screens/splash/splash_screen.dart';
import 'package:myfirst_app/screens/auth/welcome_screen.dart';
import 'package:myfirst_app/screens/home/home_screen.dart';
import 'package:myfirst_app/screens/home/driver_dashboard_clean.dart';
import 'package:myfirst_app/screens/hazard/report_hazard_screen.dart';
import 'package:myfirst_app/screens/safety/safety_tips_screen.dart';
import 'package:myfirst_app/screens/trip/trip_screen_new.dart' as trip;
import 'package:myfirst_app/screens/trip/trip_history_screen.dart';
import 'package:myfirst_app/screens/emergency/emergency_screen.dart';
import 'package:myfirst_app/screens/emergency/manage_contacts_screen.dart';
import 'package:myfirst_app/screens/analytics/analytics_screen.dart';
import 'package:myfirst_app/screens/help/help_screen.dart';
import 'package:myfirst_app/theme/app_theme.dart';
import 'package:myfirst_app/theme/theme_manager.dart';
import 'package:provider/provider.dart';
import 'package:myfirst_app/providers/emergency_provider.dart';
import 'package:myfirst_app/providers/trip_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize theme manager
  final themeManager = ThemeManager();
  await themeManager.loadTheme();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => themeManager),
        ChangeNotifierProvider(create: (_) => EmergencyProvider()..initializeMockData()),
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
          '/welcome': (context) => const WelcomeScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/forgot-password': (context) => const ForgotPasswordScreen(),
          '/home': (context) => const HomeScreen(),
          '/driver': (context) => const DriverDashboardCleanScreen(userName: 'Driver'),
          '/admin': (context) => const AdminDashboardScreen(),
          '/report-hazard': (context) => const ReportHazardScreen(),
          '/safety-tips': (context) => const SafetyTipsScreen(),
          '/trip': (context) => const trip.TripScreen(),
          '/trip-history': (context) => const TripHistoryScreen(),
          '/emergency': (context) => const EmergencyScreen(),
          '/manage-contacts': (context) => const ManageContactsScreen(),
          '/analytics': (context) => const AnalyticsScreen(),
          '/help': (context) => const HelpScreen(),
        },
        onGenerateRoute: (settings) {
          // Handle deep linking or custom routes here
          if (settings.name == '/admin-dashboard') {
            return MaterialPageRoute(
              builder: (context) => const AdminDashboardScreen(),
            );
          }
          return null;
        },
      ),
    );
  }
}
