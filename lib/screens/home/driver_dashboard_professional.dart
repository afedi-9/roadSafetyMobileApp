import 'package:flutter/material.dart';
import 'dart:async';
import 'package:myfirst_app/services/trip_tracker.dart';
import 'package:myfirst_app/screens/trip/trip_summary_screen.dart';

class DriverDashboardProfessional extends StatefulWidget {
  final String userName;
  const DriverDashboardProfessional({super.key, this.userName = 'Driver'});

  @override
  State<DriverDashboardProfessional> createState() => _DriverDashboardProfessionalState();
}

class _DriverDashboardProfessionalState extends State<DriverDashboardProfessional> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TripTracker _tripTracker = TripTracker();
  bool _isTripActive = false;
  int _currentSpeed = 0;
  int _tripDuration = 0;
  double _tripDistance = 0.0;
  Timer? _updateTimer;

  @override
  void initState() {
    super.initState();
    // Set up trip tracker callbacks
    _tripTracker.onUpdate = (speed, distance, duration) {
      if (mounted) {
        setState(() {
          _currentSpeed = speed.round();
          _tripDistance = distance;
          _tripDuration = duration;
        });
      }
    };
    _tripTracker.onHazardNearby = (message) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.warning, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text(message)),
              ],
            ),
            backgroundColor: Colors.orange[700],
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    };
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  void _toggleTrip() async {
    if (_isTripActive) {
      // End trip
      try {
        final trip = await _tripTracker.endTrip();
        setState(() => _isTripActive = false);
        
        if (mounted) {
          // Show trip summary
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TripSummaryScreen(trip: trip),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error ending trip: $e')),
          );
        }
      }
    } else {
      // Start trip
      try {
        await _tripTracker.startTrip(route: 'Accra to Tema');
        setState(() => _isTripActive = true);
        
        // Start UI update timer
        _updateTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
          if (mounted && _isTripActive) {
            final stats = _tripTracker.getCurrentStats();
            if (stats['active'] == true) {
              setState(() {
                _currentSpeed = (stats['currentSpeed'] as double).round();
                _tripDistance = stats['distance'] as double;
                _tripDuration = stats['duration'] as int;
              });
            }
          }
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error starting trip: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF5F7FA),
      drawer: _buildDrawer(),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text('Driver Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Colors.blue[700]!, Colors.blue[500]!]),
          ),
        ),
        actions: [
          Stack(
            children: [
              IconButton(icon: const Icon(Icons.notifications_outlined, color: Colors.white), onPressed: () {}),
              Positioned(
                right: 8, top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  child: const Text('2', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => await Future.delayed(const Duration(seconds: 1)),
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildWelcomeCard(),
              if (_isTripActive) _buildActiveTripCard(),
              _buildSpeedMonitorCard(),
              _buildFatigueAlertCard(),
              _buildQuickActionsGrid(),
              _buildRecentTripsSection(),
              _buildPerformanceMetrics(),
              _buildEmergencySection(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildFloatingTripButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.blue[700]!, Colors.blue[500]!]),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.local_shipping, color: Colors.white, size: 40),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Welcome back,', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 16)),
                const SizedBox(height: 6),
                Text(widget.userName, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Drive safe, stay alert', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveTripCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.green[600]!, Colors.green[400]!]),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.navigation, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              const Text('Trip in Progress', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const Spacer(),
              Container(width: 12, height: 12, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _buildTripStat('Duration', '${_tripDuration ~/ 60}:${(_tripDuration % 60).toString().padLeft(2, '0')}', Icons.timer)),
              Expanded(child: _buildTripStat('Distance', '${_tripDistance.toStringAsFixed(1)} km', Icons.straighten)),
              Expanded(child: _buildTripStat('Speed', '$_currentSpeed km/h', Icons.speed)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTripStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
      ],
    );
  }

  Widget _buildSpeedMonitorCard() {
    final bool isSpeeding = _currentSpeed > 60;
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Speed Monitoring', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isSpeeding ? Colors.red[50] : Colors.green[50],
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isSpeeding ? Colors.red[200]! : Colors.green[200]!, width: 2),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: isSpeeding ? Colors.red[100] : Colors.green[100], shape: BoxShape.circle),
                  child: Icon(isSpeeding ? Icons.warning_rounded : Icons.check_circle, color: isSpeeding ? Colors.red[700] : Colors.green[700], size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isSpeeding ? 'Speed Alert!' : 'Speed Normal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isSpeeding ? Colors.red[900] : Colors.green[900])),
                      const SizedBox(height: 4),
                      Text(isSpeeding ? 'Slow down! Current: $_currentSpeed km/h' : 'You\'re driving safely', style: TextStyle(fontSize: 14, color: isSpeeding ? Colors.red[700] : Colors.green[700])),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFatigueAlertCard() {
    final int drivingMinutes = _tripDuration ~/ 60;
    final bool needsRest = drivingMinutes > 90;
    
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Fatigue Detection', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: needsRest ? Colors.orange[50] : Colors.blue[50],
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: needsRest ? Colors.orange[200]! : Colors.blue[200]!, width: 2),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: needsRest ? Colors.orange[100] : Colors.blue[100], shape: BoxShape.circle),
                  child: Icon(needsRest ? Icons.hotel : Icons.emoji_emotions, color: needsRest ? Colors.orange[700] : Colors.blue[700], size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(needsRest ? 'Time to Rest!' : 'You\'re Fresh', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: needsRest ? Colors.orange[900] : Colors.blue[900])),
                      const SizedBox(height: 4),
                      Text(needsRest ? 'Driven for $drivingMinutes mins. Take a break!' : 'Driven for $drivingMinutes mins. Stay alert!', style: TextStyle(fontSize: 14, color: needsRest ? Colors.orange[700] : Colors.blue[700])),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsGrid() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Quick Actions', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: [
              _buildQuickActionCard('Report Hazard', Icons.warning_rounded, Colors.orange, const Color(0xFFFFF3E0), () => Navigator.pushNamed(context, '/report-hazard')),
              _buildQuickActionCard('Trip History', Icons.history, Colors.purple, const Color(0xFFF3E5F5), () => Navigator.pushNamed(context, '/trip-history')),
              _buildQuickActionCard('Safety Tips', Icons.tips_and_updates, Colors.teal, const Color(0xFFE0F2F1), () => Navigator.pushNamed(context, '/safety-tips')),
              _buildQuickActionCard('Emergency', Icons.emergency_share, Colors.red, const Color(0xFFFFEBEE), () => Navigator.pushNamed(context, '/emergency')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(String label, IconData icon, Color color, Color bgColor, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 32)),
            const SizedBox(height: 12),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentTripsSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Recent Trips', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
              TextButton(onPressed: () => Navigator.pushNamed(context, '/trip-history'), child: const Text('View All')),
            ],
          ),
          const SizedBox(height: 12),
          _buildTripCard('Accra to Tema', '45 km', '1h 15m', '60 km/h', Colors.blue),
          const SizedBox(height: 12),
          _buildTripCard('Kumasi to Accra', '250 km', '3h 30m', '71 km/h', Colors.green),
          const SizedBox(height: 12),
          _buildTripCard('Tema to Legon', '18 km', '25m', '43 km/h', Colors.purple),
        ],
      ),
    );
  }

  Widget _buildTripCard(String route, String distance, String duration, String avgSpeed, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))]),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: Icon(Icons.route, color: color, size: 28)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(route, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.straighten, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(distance, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                    const SizedBox(width: 12),
                    Icon(Icons.timer, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(duration, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                    const SizedBox(width: 12),
                    Icon(Icons.speed, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(avgSpeed, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  ],
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: Colors.grey[400]),
        ],
      ),
    );
  }

  Widget _buildPerformanceMetrics() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your Performance', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _buildStatItem('Total Trips', '156', Icons.route, Colors.blue)),
              Expanded(child: _buildStatItem('Safe Drives', '98%', Icons.shield, Colors.green)),
              Expanded(child: _buildStatItem('Total KM', '4.2K', Icons.straighten, Colors.purple)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildEmergencySection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.red[600]!, Colors.red[400]!]), borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [Icon(Icons.emergency, color: Colors.white, size: 28), SizedBox(width: 12), Text('Emergency Contacts', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white))]),
          const SizedBox(height: 20),
          Row(children: [Expanded(child: _buildEmergencyButton('Police\n191', Icons.local_police)), const SizedBox(width: 12), Expanded(child: _buildEmergencyButton('Ambulance\n193', Icons.local_hospital)), const SizedBox(width: 12), Expanded(child: _buildEmergencyButton('Fire\n192', Icons.fire_truck))]),
        ],
      ),
    );
  }

  Widget _buildEmergencyButton(String label, IconData icon) {
    return GestureDetector(
      onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Calling $label'))),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.3), width: 2)),
        child: Column(children: [Icon(icon, color: Colors.white, size: 32), const SizedBox(height: 8), Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))]),
      ),
    );
  }

  Widget _buildFloatingTripButton() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: _isTripActive ? [Colors.red[600]!, Colors.red[400]!] : [Colors.green[600]!, Colors.green[400]!]),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: (_isTripActive ? Colors.red : Colors.green).withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: FloatingActionButton.extended(
        onPressed: _toggleTrip,
        backgroundColor: Colors.transparent,
        elevation: 0,
        icon: Icon(_isTripActive ? Icons.stop : Icons.play_arrow, size: 28),
        label: Text(_isTripActive ? 'End Trip' : 'Start Trip', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Container(
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.blue[700]!, Colors.white], stops: const [0.0, 0.3])),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                    child: Icon(Icons.person, size: 40, color: Colors.blue[700]),
                  ),
                  const SizedBox(height: 16),
                  Text(widget.userName, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('driver@example.com', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _buildDrawerItem(Icons.person_outline, 'My Profile', () => Navigator.pushNamed(context, '/profile')),
            _buildDrawerItem(Icons.history, 'Trip History', () => Navigator.pushNamed(context, '/trip-history')),
            _buildDrawerItem(Icons.settings_outlined, 'Settings', () => Navigator.pushNamed(context, '/settings')),
            _buildDrawerItem(Icons.menu_book_outlined, 'Safety Tips', () => Navigator.pushNamed(context, '/safety-tips')),
            _buildDrawerItem(Icons.info_outline, 'Help & Support', () => Navigator.pushNamed(context, '/help')),
            const Divider(height: 30, indent: 20, endIndent: 20),
            ListTile(
              leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.logout, color: Colors.red, size: 24)),
              title: const Text('Logout', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    title: const Text('Logout'),
                    content: const Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pushReplacementNamed(context, '/welcome');
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                        child: const Text('Logout'),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            Center(child: Text('Drive Smart Ghana v1.0.0', style: TextStyle(color: Colors.grey[400], fontSize: 12))),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.blue[600]!.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: Colors.blue[600], size: 24)),
      title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    );
  }
}
