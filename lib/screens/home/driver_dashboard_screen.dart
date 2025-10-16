import 'package:flutter/material.dart';
import 'package:myfirst_app/models/driver_model.dart';
import 'package:provider/provider.dart';
import 'package:myfirst_app/providers/trip_provider.dart';
import 'package:myfirst_app/theme/app_theme.dart';
import 'package:myfirst_app/theme/theme_manager.dart';

// Screens
import '../trip/trip_screen_new.dart' as trip_screen;
import '../trip/trip_history_screen.dart';
import '../analytics/analytics_screen.dart';
import '../profile/profile_screen_new.dart' as profile_screen;
import '../settings/settings_screen_new.dart' as settings_screen;
import '../help/help_screen.dart';
import '../driver/find_route_screen.dart';


class DriverDashboardScreen extends StatefulWidget {
  final String userName;
  
  const DriverDashboardScreen({
    super.key,
    required this.userName,
  });

  @override
  _DriverDashboardScreenState createState() => _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends State<DriverDashboardScreen> {
  late String userName;
  bool _isLoading = true;
  bool _isFatigued = false; // Simple state for demo purposes
  
  // Driver data
  Driver? _driver;
  // final DriverService _driverService = DriverService(); // Commented out for frontend-only development
  
  // Statistics
  int _totalTrips = 0;
  double _averageRating = 0.0;
  double _totalDistance = 0.0;
  
  @override
  void initState() {
    super.initState();
    userName = widget.userName;
    _initializeData();
  }
  
  Future<void> _initializeData() async {
    // --- MOCK DATA FOR FRONTEND DEVELOPMENT ---
    // In a real app, you would fetch this from your backend.
    setState(() => _isLoading = true);

    // Simulate a network delay
    await Future.delayed(const Duration(seconds: 1));

    // Create a mock driver object
    _driver = Driver(
      id: 'mock-driver-id',
      name: 'John Doe',
      email: 'john.doe@example.com',
      licenseNumber: 'AB123456',
      vehicleNumber: 'GH-5432-21',
    );

    // Set mock statistics
    _totalTrips = 128;
    _averageRating = 4.8;
    _totalDistance = 2450.7;

    if (mounted) {
      setState(() => _isLoading = false);
    }
    // --- END OF MOCK DATA ---

    // try {
    //   setState(() => _isLoading = true);
      
    //   // Load driver profile
    //   _driver = await _driverService.getCurrentDriverProfile();
      
    //   // Load driver statistics
    //   if (_driver != null) {
    //     final stats = await _driverService.getDriverStatistics(_driver!.id);
    //     setState(() {
    //       _totalTrips = stats['totalTrips'] ?? 0;
    //       _averageRating = stats['averageRating'] ?? 0.0;
    //       _totalDistance = stats['totalDistance'] ?? 0.0;
    //     });
    //   }
    // } catch (e) {
    //   print('Error initializing data: $e');
    // } finally {
    //   if (mounted) {
    //     setState(() => _isLoading = false);
    //   }
    // }
  }


  void _toggleTrip() {
    final tripProvider = Provider.of<TripProvider>(context, listen: false);

    if (tripProvider.tripStatus == TripStatus.notStarted || tripProvider.tripStatus == TripStatus.completed) {
      // --- START A NEW TRIP ---
      tripProvider.startTrip();
      setState(() {
        _isFatigued = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Trip started! Opening trip monitor...'),
          backgroundColor: Colors.green,
        ),
      );

      // Navigate to Trip Screen for monitoring
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const trip_screen.TripScreen()),
      );

    } else if (tripProvider.tripStatus == TripStatus.inProgress) {
      // --- END THE CURRENT TRIP ---
      tripProvider.endTrip();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Trip ended successfully!'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }


  // Navigate to Report Hazard screen
  void _reportHazard() {
    Navigator.pushNamed(context, '/report-hazard');
  }
  
  // Navigate to Safety Tips screen
  void _navigateToSafetyTips() {
    Navigator.pushNamed(context, '/safety-tips');
  }

  Future<void> _triggerSOS() async {
    // Navigate to the full emergency screen
    if (mounted) {
      Navigator.pushNamed(context, '/emergency');
    }
  }

  // Build the navigation drawer
  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Drawer Header with User Info
          UserAccountsDrawerHeader(
            accountName: Text(userName),
            accountEmail: const Text('Professional Driver'),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                userName[0].toUpperCase(),
                style: const TextStyle(fontSize: 40.0, color: Colors.black54),
              ),
            ),
            decoration: const BoxDecoration(
              color: AppTheme.primaryColor,
            ),
          ),
          
          // Main Features Section
          _buildDrawerSectionHeader('MAIN FEATURES'),
          _buildDrawerItem(
            context,
            icon: Icons.dashboard,
            title: 'Dashboard',
            onTap: () => Navigator.pop(context),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.report_problem,
            title: 'Report Hazard',
            onTap: () {
              Navigator.pop(context);
              _reportHazard();
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.emergency,
            title: 'SOS Emergency',
            onTap: () {
              Navigator.pop(context);
              _triggerSOS();
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.directions_car,
            title: 'Start Trip',
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const trip_screen.TripScreen()),
              );
            },
          ),
          
          // Navigation Section
          _buildDrawerSectionHeader('NAVIGATION'),
          _buildDrawerItem(
            context,
            icon: Icons.timelapse,
            title: 'Trip History',
            onTap: () {
              Navigator.pop(context);
              _navigateToScreen('/trip-history');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.analytics,
            title: 'Analytics',
            onTap: () {
              Navigator.pop(context);
              _navigateToScreen('/analytics');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.safety_check,
            title: 'Safety Tips',
            onTap: () {
              Navigator.pop(context); // Close drawer
              _navigateToSafetyTips();
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.help_outline,
            title: 'Help & Support',
            onTap: () {
              Navigator.pop(context);
              _navigateToScreen('/help');
            },
          ),
          
          // Account Section
          _buildDrawerSectionHeader('ACCOUNT'),
          _buildDrawerItem(
            context,
            icon: Icons.person_outline,
            title: 'Profile',
            onTap: () {
              Navigator.pop(context);
              _navigateToScreen('/profile');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.settings,
            title: 'Settings',
            onTap: () {
              Navigator.pop(context);
              _navigateToScreen('/settings');
            },
          ),
          const Divider(),
          _buildDrawerItem(
            context,
            icon: Icons.logout,
            title: 'Sign Out',
            onTap: () {
              Navigator.pop(context);
              _signOut();
            },
          ),
        ],
      ),
    );
  }
  
  // Helper method to create section headers in drawer
  Widget _buildDrawerSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
  
  // Helper method to navigate to different screens
  void _navigateToScreen(String routeName) {
    switch (routeName) {
      case '/trip-history':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const TripHistoryScreen()),
        );
        break;
      case '/analytics':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AnalyticsScreen()),
        );
        break;
      case '/profile':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const profile_screen.ProfileScreen()),
        );
        break;
      case '/settings':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const settings_screen.SettingsScreen()),
        );
        break;
      case '/help':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const HelpScreen()),
        );
        break;
      default:
        Navigator.pushNamed(context, routeName);
    }
  }
  
  // Sign out method
  void _signOut() {
    // TODO: Implement sign out logic
    Navigator.pushReplacementNamed(context, '/login');
  }

  // Helper method to create drawer items
  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[700]),
      title: Text(title, style: const TextStyle(fontSize: 16)),
      onTap: onTap,
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final themeManager = Provider.of<ThemeManager>(context);
    final tripProvider = Provider.of<TripProvider>(context);
    
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              // TODO: Implement notifications
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _initializeData,
          ),
          IconButton(
            icon: Icon(
              themeManager.isDarkMode 
                  ? Icons.light_mode 
                  : Icons.dark_mode,
            ),
            onPressed: () => themeManager.toggleTheme(),
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            
            // Welcome Card (simplified)
            _buildWelcomeCard(context, userName),
            const SizedBox(height: 24),
            
            // Trip Control (main action)
            _buildTripControlCard(tripProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context, String name) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  child: Icon(Icons.person, size: 30),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back,',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    Text(
                      name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _StatItem(
                  value: '4.8',
                  label: 'Rating',
                  icon: Icons.star,
                ),
                _StatItem(
                  value: '128',
                  label: 'Trips',
                  icon: Icons.directions_car,
                ),
                _StatItem(
                  value: '98%',
                  label: 'Safety',
                  icon: Icons.safety_check,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDriverHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Theme.of(context).primaryColor,
            child: Text(
              _driver?.name.isNotEmpty == true ? _driver!.name[0].toUpperCase() : 'D',
              style: const TextStyle(fontSize: 24, color: Colors.white),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _driver?.name ?? 'Driver',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_driver?.vehicleNumber != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Vehicle: ${_driver!.vehicleNumber!}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                if (_driver?.licenseNumber != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'License: ${_driver!.licenseNumber!}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDriverStats() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Driver Statistics',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  'Trips',
                  '$_totalTrips',
                  Icons.directions_car,
                ),
                _buildStatItem(
                  'Rating',
                  _averageRating.toStringAsFixed(1),
                  Icons.star,
                  color: Colors.amber,
                ),
                _buildStatItem(
                  '${_totalDistance.toStringAsFixed(1)} km',
                  'Driven',
                  Icons.alt_route,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripControlCard(TripProvider tripProvider) {
    final isTripActive = tripProvider.tripStatus == TripStatus.inProgress;
    final hours = tripProvider.tripDuration.inHours;
    final minutes = tripProvider.tripDuration.inMinutes.remainder(60);
    
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Your Trip',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                ),
                Icon(
                  isTripActive ? Icons.directions_car : Icons.local_taxi_outlined,
                  color: isTripActive ? Colors.green : Colors.grey,
                  size: 32,
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Trip Status
            if (isTripActive) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green, width: 2),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.timer, color: Colors.green, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Trip Active',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Duration: ${hours}h ${minutes}m',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, color: Colors.green, size: 20),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Tap "End Trip" to stop monitoring',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.route,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No Active Trip',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Start a trip to enable monitoring',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: 20),
            
            // Start/End Trip Button
            ElevatedButton.icon(
              onPressed: _toggleTrip,
              icon: Icon(isTripActive ? Icons.stop_circle : Icons.play_circle_filled),
              label: Text(isTripActive ? 'End Trip' : 'Start Trip'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isTripActive ? Colors.red : AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    // Mock data - replace with actual data from your backend
    final activities = [
      {'title': 'Trip completed', 'time': '2 hours ago', 'icon': Icons.check_circle},
      {'title': 'New safety alert', 'time': '5 hours ago', 'icon': Icons.warning_amber},
      {'title': 'Maintenance due', 'time': '1 day ago', 'icon': Icons.build},
      {'title': 'Profile updated', 'time': '2 days ago', 'icon': Icons.person_outline},
    ];

    return Card(
      elevation: 4,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: activities.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          return ListTile(
            leading: Icon(
              activities[index]['icon'] as IconData? ?? Icons.circle_notifications_outlined,
              color: AppTheme.primaryColor,
            ),
            title: Text(activities[index]['title'].toString()),
            subtitle: Text(
              activities[index]['time'].toString(),
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () {
              // Handle activity tap
            },
          );
        },
      ),
    );
  }

  
  Widget _buildStatItem(String value, String label, IconData icon, {Color? color}) {
    return Column(
      children: [
        Icon(icon, size: 28, color: color ?? Theme.of(context).primaryColor),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  // NEW CLEAN METHODS FOR MINIMAL DESIGN

  Widget _buildCleanWelcomeSection(BuildContext context, String name) {
  final IconData icon;

  const _StatItem({
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppTheme.primaryColor),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}
