import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:provider/provider.dart';
import '../../providers/trip_provider.dart';


class TripScreen extends StatefulWidget {
  const TripScreen({super.key});

  @override
  _TripScreenState createState() => _TripScreenState();
}

class _TripScreenState extends State<TripScreen> {
  // Controllers
  final Completer<GoogleMapController> _mapController = Completer();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Trip state - Now managed by TripProvider
  double _distanceTraveled = 0.0; // TODO: Move this to provider
  final List<Position> _positionHistory = [];
  final List<LatLng> _tripPath = [];
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  // Location state
  // double _currentSpeed = 0.0; // Now managed by TripProvider
  // bool _isSpeeding = false; // Now managed by TripProvider
  final double _speedLimit = 50.0; // Default speed limit in km/h

  // UI state
  bool _showTraffic = true;
  bool _showSpeedLimitWarnings = true;

  // Initial camera position (Accra, Ghana)
  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(5.6037, -0.1870),
    zoom: 14.0,
  );

  // Fatigue monitoring
  // TODO: This will be passed in from the dashboard

  StreamSubscription<Position>? _positionStream;

  @override
  void initState() {
    super.initState();
    _requestLocationPermission().then((_) {
      _startListeningToLocation();
    });
  }

  void _startListeningToLocation() {
    final tripProvider = Provider.of<TripProvider>(context, listen: false);
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Update every 10 meters
      ),
    ).listen((position) {
      tripProvider.updateSpeed(position.speed * 3.6); // Convert m/s to km/h
      _updatePosition(position);
    });
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }


  Future<void> _requestLocationPermission() async {
    // Skip permission check on web as it's handled by the browser
    if (kIsWeb) {
      _getCurrentLocation();
      return;
    }

    // For mobile platforms, request permission
    final status = await ph.Permission.locationWhenInUse.request();
    if (status.isGranted) {
      _getCurrentLocation();
    } else if (status.isPermanentlyDenied) {
      // Open app settings if permission is permanently denied
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Location permission is required for this feature'),
            action: SnackBarAction(
              label: 'Open Settings',
              onPressed: () => ph.openAppSettings(),
            ),
          ),
        );
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location permission is required')),
      );
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      _updateCamera(position);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not get current location')),
        );
      }
    }
  }

  void _updateCamera(Position position) async {
    final controller = await _mapController.future;
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(position.latitude, position.longitude),
          zoom: 16.0,
        ),
      ),
    );
  }

  Future<void> _centerMapOnCurrentUserLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10), // Add a timeout
      );
      if (!mounted) return;

      final controller = await _mapController.future;
      controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(position.latitude, position.longitude),
            zoom: 16.0, // You might want to use the current zoom level
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not retrieve current location: $e')),
        );
      }
    }
  }


  void _updatePosition(Position position) {
    if (!mounted) return;
    final tripProvider = Provider.of<TripProvider>(context, listen: false);

    setState(() {
      // Update position history
      if (_positionHistory.isNotEmpty) {
        final lastPosition = _positionHistory.last;
        final distance = Geolocator.distanceBetween(
          lastPosition.latitude,
          lastPosition.longitude,
          position.latitude,
          position.longitude,
        ) / 1000; // Convert to kilometers
        _distanceTraveled += distance;
      }
      _positionHistory.add(position);

      // Update trip path
      final latLng = LatLng(position.latitude, position.longitude);
      _tripPath.add(latLng);

      // Update polyline
      _polylines.clear();
      _polylines.add(
        Polyline(
          polylineId: const PolylineId('trip_path'),
          points: List.from(_tripPath),
          color: Colors.blue,
          width: 5,
        ),
      );

      // Update markers
      _markers.clear();
      if (_tripPath.isNotEmpty) {
        _markers.add(
          Marker(
            markerId: const MarkerId('start'),
            position: _tripPath.first,
            infoWindow: const InfoWindow(title: 'Start'),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          ),
        );
        _markers.add(
          Marker(
            markerId: const MarkerId('current'),
            position: _tripPath.last,
            infoWindow: const InfoWindow(title: 'Current Location'),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          ),
        );
      }
    });
  }

  Widget _buildInfoCard(String title, String value, {IconData? icon, bool isWarning = false}) {
    return Card(
      elevation: 2,
      color: isWarning ? Colors.red[50] : null,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              Icon(icon, color: isWarning ? Colors.red : Colors.blue, size: 20),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isWarning ? Colors.red : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpeedWidget(TripProvider tripProvider, bool isSpeeding) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: isSpeeding ? Colors.red[100] : Colors.blue[100],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '${tripProvider.currentSpeed.toStringAsFixed(0)} km/h',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: isSpeeding ? Colors.red[900] : Colors.blue[900],
        ),
      ),
    );
  }

  void _showTripHistory() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Trip History'),
        content: const Text('Trip history will be shown here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              title: const Text('Show Traffic'),
              value: _showTraffic,
              onChanged: (value) {
                setState(() {
                  _showTraffic = value;
                });
                Navigator.pop(context);
              },
            ),
            SwitchListTile(
              title: const Text('Speed Limit Warnings'),
              value: _showSpeedLimitWarnings,
              onChanged: (value) {
                setState(() {
                  _showSpeedLimitWarnings = value;
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & Support'),
        content: const Text('Need help? Contact support@roadsafety-gh.com'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tripProvider = Provider.of<TripProvider>(context);
    final isSpeeding = tripProvider.currentSpeed > _speedLimit;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: const Text('Trip Monitor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: _showTripHistory,
            tooltip: 'Trip History',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showSettings,
            tooltip: 'Settings',
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: _initialPosition,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: true,
            polylines: _polylines,
            markers: _markers,
            onMapCreated: (controller) {
              _mapController.complete(controller);
            },
            onCameraMove: (position) {},
            onTap: (location) {},
            compassEnabled: true,
            mapToolbarEnabled: true,
            indoorViewEnabled: false,
            trafficEnabled: _showTraffic,
            buildingsEnabled: true,
            mapType: MapType.normal,
            minMaxZoomPreference: const MinMaxZoomPreference(5, 20),
            rotateGesturesEnabled: true,
            scrollGesturesEnabled: true,
            tiltGesturesEnabled: true,
            zoomGesturesEnabled: true,
          ),
          // Top info bar with trip metrics
          Positioned(
            top: 80,
            left: 0,
            right: 0,
            child: Column(
              children: [
                // Trip metrics
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildInfoCard(
                          'Duration',
                          '${tripProvider.tripDuration.inHours.toString().padLeft(2, '0')}:${(tripProvider.tripDuration.inMinutes % 60).toString().padLeft(2, '0')}:${(tripProvider.tripDuration.inSeconds % 60).toString().padLeft(2, '0')}',
                          icon: Icons.timer,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildInfoCard(
                          'Distance',
                          '${_distanceTraveled.toStringAsFixed(1)} km',
                          icon: Icons.directions_car,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildInfoCard(
                          'Speed',
                          '${tripProvider.currentSpeed.toStringAsFixed(0)} km/h',
                          icon: Icons.speed,
                          isWarning: isSpeeding,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Speed indicator
          if (tripProvider.currentSpeed > 0) ...[
            Positioned(
              bottom: 100,
              left: 0,
              right: 0,
              child: Center(
                child: _buildSpeedWidget(tripProvider, isSpeeding),
              ),
            ),
          ],
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FloatingActionButton(
                  heroTag: 'locate_btn',
                  onPressed: _centerMapOnCurrentUserLocation,
                  mini: true,
                  backgroundColor: Colors.white,
                  child: const Icon(Icons.my_location, color: Colors.blue),
                ),
                FloatingActionButton.extended(
                  heroTag: 'trip_btn',
                  onPressed: () {
                    // When the trip is stopped, simply navigate back to the dashboard
                    Navigator.of(context).pop();
                  },
                  backgroundColor: Colors.red,
                  label: const Text('STOP TRIP'),
                  icon: const Icon(Icons.stop),
                ),
                FloatingActionButton(
                  heroTag: 'help_btn',
                  onPressed: _showHelp,
                  mini: true,
                  backgroundColor: Colors.white,
                  child: const Icon(Icons.help_outline, color: Colors.blue),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  
}
