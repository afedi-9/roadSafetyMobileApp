import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:myfirst_app/theme/app_theme.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../../providers/emergency_provider.dart';
import '../../providers/trip_provider.dart';
import '../../widgets/speedometer_gauge.dart';
import '../../widgets/fatigue_card.dart';

class TripScreen extends StatefulWidget {
  const TripScreen({super.key});

  @override
  _TripScreenState createState() => _TripScreenState();
}

class _TripScreenState extends State<TripScreen> {
  // Map and location
  final Completer<GoogleMapController> _mapController = Completer();
  Position? _currentPosition;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  final List<LatLng> _tripPath = [];
  
  // Trip data tracking
  double _distanceTraveled = 0.0;
  double _currentSpeed = 0.0;
  final double _speedLimit = 50.0;
  
  // Location tracking
  StreamSubscription<Position>? _positionStream;
  
  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(5.6037, -0.1870), // Default to Accra, Ghana
    zoom: 14.0,
  );
  
  @override
  void initState() {
    super.initState();
    _requestLocationPermission();
  }
  
  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }

  Future<void> _requestLocationPermission() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      _getCurrentLocation();
      _startLocationTracking();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission is required for trip tracking')),
        );
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() {
          _currentPosition = position;
          _updateCamera(position);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error getting location: $e')),
        );
      }
    }
  }

  void _startLocationTracking() {
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((Position position) {
      if (mounted) {
        setState(() {
          // Calculate distance if we have previous position
          if (_currentPosition != null) {
            final distance = Geolocator.distanceBetween(
              _currentPosition!.latitude,
              _currentPosition!.longitude,
              position.latitude,
              position.longitude,
            );
            _distanceTraveled += distance / 1000; // Convert to km
          }
          
          _currentPosition = position;
          _currentSpeed = position.speed * 3.6; // Convert m/s to km/h
          _tripPath.add(LatLng(position.latitude, position.longitude));
          
          _updatePolyline();
          _updateCamera(position);
        });
      }
    });
  }

  void _updateCamera(Position position) {
    _mapController.future.then((controller) {
      controller.animateCamera(
        CameraUpdate.newLatLng(
          LatLng(position.latitude, position.longitude),
        ),
      );
    });
  }

  void _updatePolyline() {
    if (_tripPath.length > 1) {
      setState(() {
        _polylines.clear();
        _polylines.add(
          Polyline(
            polylineId: const PolylineId('trip_path'),
            points: _tripPath,
            color: AppTheme.primaryColor,
            width: 5,
          ),
        );
      });
      _fitCameraToTripPath();
    }
  }

  Future<void> _fitCameraToTripPath() async {
    if (_tripPath.isEmpty || !_mapController.isCompleted) return;
    final controller = await _mapController.future;
    if (_tripPath.length == 1) {
      controller.animateCamera(CameraUpdate.newLatLng(_tripPath.first));
      return;
    }

    double minLat = _tripPath.first.latitude;
    double maxLat = _tripPath.first.latitude;
    double minLng = _tripPath.first.longitude;
    double maxLng = _tripPath.first.longitude;

    for (final p in _tripPath) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
    // Padding to keep path visible away from edges
    await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 60));
  }

  @override
  Widget build(BuildContext context) {
    final tripProvider = Provider.of<TripProvider>(context);
    final isTripActive = tripProvider.tripStatus == TripStatus.inProgress;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Trip'),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Google Map
          GoogleMap(
            initialCameraPosition: _initialPosition,
            mapType: MapType.normal,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            polylines: _polylines,
            markers: _markers,
            onMapCreated: (GoogleMapController controller) {
              _mapController.complete(controller);
              if (_currentPosition != null) {
                _updateCamera(_currentPosition!);
              }
            },
          ),
          
          // Trip Stats Overlay
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildQuickStat(
                      icon: Icons.timer,
                      label: 'Duration',
                      value: _formatDuration(tripProvider.tripDuration),
                      color: AppTheme.primaryColor,
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: Colors.grey[300],
                    ),
                    _buildQuickStat(
                      icon: Icons.alt_route,
                      label: 'Distance',
                      value: '${_distanceTraveled.toStringAsFixed(1)} km',
                      color: Colors.green,
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: Colors.grey[300],
                    ),
                    _buildQuickStat(
                      icon: Icons.speed,
                      label: 'Speed',
                      value: '${_currentSpeed.toStringAsFixed(0)} km/h',
                      color: _currentSpeed > _speedLimit ? Colors.red : Colors.blue,
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Over-speed banner
          if (isTripActive && _currentSpeed > _speedLimit)
            Positioned(
              top: 72,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 8, offset: const Offset(0, 3)),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.white),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Over speed limit! ${_currentSpeed.toStringAsFixed(0)} km/h (Limit: ${_speedLimit.toStringAsFixed(0)})',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Current Location Button
          Positioned(
            right: 16,
            bottom: 200,
            child: FloatingActionButton(
              onPressed: () {
                if (_currentPosition != null) {
                  _updateCamera(_currentPosition!);
                }
              },
              backgroundColor: Colors.white,
              heroTag: 'myLocation',
              child: const Icon(Icons.my_location, color: AppTheme.primaryColor),
            ),
          ),
          
          // SOS Emergency Button
          Positioned(
            left: 16,
            bottom: 200,
            child: FloatingActionButton(
              onPressed: () async {
                try {
                  final emergencyProvider = Provider.of<EmergencyProvider>(context, listen: false);
                  final result = await emergencyProvider.triggerEmergency();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Emergency triggered. ID: ${result['id']}')),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Could not trigger SOS: $e')),
                  );
                }
              },
              backgroundColor: Colors.red,
              heroTag: 'sosButton',
              child: const Icon(Icons.sos, color: Colors.white),
            ),
          ),
          
          // Bottom Sheet with Details
          DraggableScrollableSheet(
            initialChildSize: 0.65,
            minChildSize: 0.2,
            maxChildSize: 0.85,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Drag Handle
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // Speed Monitor
                    SpeedometerGauge(
                      currentSpeed: _currentSpeed,
                      speedLimit: _speedLimit,
                      isActive: isTripActive,
                    ),
                    const SizedBox(height: 20),
                    
                    // Fatigue Monitor
                    FatigueCard(
                      drivingDuration: tripProvider.tripDuration,
                      isTripActive: isTripActive,
                      onTakeBreak: () {
                        _showBreakDialog(tripProvider);
                      },
                    ),
                    const SizedBox(height: 20),
                    
                    // End Trip Button
                    ElevatedButton.icon(
                      onPressed: () {
                        _showEndTripDialog(tripProvider);
                      },
                      icon: const Icon(Icons.stop_circle),
                      label: const Text('End Trip'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStat({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  void _showBreakDialog(TripProvider tripProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.local_cafe, color: AppTheme.primaryColor),
            SizedBox(width: 8),
            Text('Take a Break'),
          ],
        ),
        content: const Text(
          'Driver fatigue detected! It\'s important to rest. '
          'Find a safe place to park and take a 15-20 minute break.\n\n'
          'Would you like to end your current trip?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continue Driving'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _endTrip(tripProvider);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
            ),
            child: const Text('End Trip'),
          ),
        ],
      ),
    );
  }

  void _showEndTripDialog(TripProvider tripProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('End Trip'),
        content: Text(
          'Are you sure you want to end this trip?\n\n'
          'Duration: ${_formatDuration(tripProvider.tripDuration)}\n'
          'Distance: ${_distanceTraveled.toStringAsFixed(1)} km',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _endTrip(tripProvider);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('End Trip'),
          ),
        ],
      ),
    );
  }

  void _endTrip(TripProvider tripProvider) {
    tripProvider.endTrip();
    _positionStream?.cancel();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Trip ended. Duration: ${_formatDuration(tripProvider.tripDuration)}, '
          'Distance: ${_distanceTraveled.toStringAsFixed(1)} km',
        ),
        backgroundColor: Colors.green,
      ),
    );
    
    Navigator.pop(context);
  }
}
