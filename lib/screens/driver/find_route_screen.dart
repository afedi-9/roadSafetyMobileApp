import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../theme/app_theme.dart';

class FindRouteScreen extends StatefulWidget {
  const FindRouteScreen({super.key});

  @override
  _FindRouteScreenState createState() => _FindRouteScreenState();
}

class _FindRouteScreenState extends State<FindRouteScreen> {
  final TextEditingController _originController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  
  LatLng? _origin;
  LatLng? _destination;
  bool _isLoading = false;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  final Completer<GoogleMapController> _mapController = Completer();
  
  // Mock locations for demo
  final List<Map<String, dynamic>> _popularLocations = [
    {'name': 'Accra Mall', 'location': const LatLng(5.6108, -0.1677)},
    {'name': 'Kotoka Airport', 'location': const LatLng(5.6052, -0.1669)},
    {'name': 'Kwame Nkrumah Circle', 'location': const LatLng(5.5698, -0.2227)},
    {'name': 'Legon Campus', 'location': const LatLng(5.6503, -0.1868)},
    {'name': 'Tema Station', 'location': const LatLng(5.5600, -0.2058)},
    {'name': 'Osu Oxford Street', 'location': const LatLng(5.5560, -0.1830)},
  ];

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _origin = LatLng(position.latitude, position.longitude);
        _originController.text = 'Current Location';
        _updateMarkers();
      });
      _updateCamera(_origin!);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not get current location: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _updateCamera(LatLng position) {
    _mapController.future.then((controller) {
      controller.animateCamera(
        CameraUpdate.newLatLngZoom(position, 14),
      );
    });
  }
  
  void _updateMarkers() {
    _markers.clear();
    
    if (_origin != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('origin'),
          position: _origin!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: InfoWindow(
            title: 'Pickup Location',
            snippet: _originController.text,
          ),
        ),
      );
    }
    
    if (_destination != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('destination'),
          position: _destination!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(
            title: 'Destination',
            snippet: _destinationController.text,
          ),
        ),
      );
    }
    
    // If both locations set, create a mock polyline
    if (_origin != null && _destination != null) {
      _createRoute();
    }
  }
  
  void _createRoute() {
    // Mock route: simple straight line for demo
    // In real app, use Google Directions API
    _polylines.clear();
    _polylines.add(
      Polyline(
        polylineId: const PolylineId('route'),
        points: [_origin!, _destination!],
        color: AppTheme.primaryColor,
        width: 5,
      ),
    );
  }

  Widget _buildSearchField({
    required TextEditingController controller,
    required String hintText,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hintText,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          prefixIcon: Icon(icon, color: AppTheme.primaryColor),
          suffixIcon: IconButton(
            icon: const Icon(Icons.search),
            onPressed: onTap,
          ),
          filled: true,
          fillColor: Colors.white,
        ),
        readOnly: true,
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Route'),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: _clearRoute,
            tooltip: 'Clear route',
          ),
        ],
      ),
      body: Stack(
        children: [
          // Map View
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(5.6037, -0.1870), // Default to Accra
              zoom: 12,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            markers: _markers,
            polylines: _polylines,
            onMapCreated: (controller) {
              _mapController.complete(controller);
              _getCurrentLocation();
            },
          ),
          
          // Search Fields
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Column(
              children: [
                // Origin Field
                _buildSearchField(
                  controller: _originController,
                  hintText: 'Pickup location',
                  onTap: () => _showLocationSearch(isOrigin: true),
                  icon: Icons.my_location,
                ),
                const SizedBox(height: 8),
                // Destination Field
                _buildSearchField(
                  controller: _destinationController,
                  hintText: 'Where to?',
                  onTap: () => _showLocationSearch(isOrigin: false),
                  icon: Icons.location_on,
                ),
              ],
            ),
          ),
          
          // Current Location Button
          Positioned(
            right: 16,
            bottom: 100,
            child: FloatingActionButton(
              onPressed: _getCurrentLocation,
              backgroundColor: Colors.white,
              heroTag: 'currentLocation',
              child: const Icon(Icons.my_location, color: AppTheme.primaryColor),
            ),
          ),
          
          // Loading Indicator
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
          
          // Route Button
          if (_origin != null && _destination != null)
            Positioned(
              bottom: 24,
              left: 16,
              right: 16,
              child: ElevatedButton.icon(
                onPressed: _showRouteDetails,
                icon: const Icon(Icons.directions_car),
                label: const Text('Show Route Details'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
  
  void _clearRoute() {
    setState(() {
      _origin = null;
      _destination = null;
      _originController.clear();
      _destinationController.clear();
      _markers.clear();
      _polylines.clear();
    });
  }
  
  void _showLocationSearch({required bool isOrigin}) async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                isOrigin ? 'Select Pickup Location' : 'Select Destination',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: _popularLocations.length,
                itemBuilder: (context, index) {
                  final location = _popularLocations[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                      child: const Icon(
                        Icons.location_on,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    title: Text(location['name']),
                    subtitle: Text(
                      '${location['location'].latitude.toStringAsFixed(4)}, ${location['location'].longitude.toStringAsFixed(4)}',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    onTap: () => Navigator.pop(context, location),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    
    if (result != null) {
      setState(() {
        if (isOrigin) {
          _origin = result['location'];
          _originController.text = result['name'];
        } else {
          _destination = result['location'];
          _destinationController.text = result['name'];
        }
        _updateMarkers();
        _updateCamera(result['location']);
      });
    }
  }
  
  void _showRouteDetails() {
    // Calculate mock distance (in km)
    final double distance = _calculateDistance(_origin!, _destination!);
    final int estimatedTime = (distance / 40 * 60).round(); // Assuming 40 km/h average
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            const SizedBox(height: 16),
            Text(
              'Route Details',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildRouteInfo(
                    icon: Icons.straighten,
                    label: 'Distance',
                    value: '${distance.toStringAsFixed(1)} km',
                  ),
                ),
                Expanded(
                  child: _buildRouteInfo(
                    icon: Icons.access_time,
                    label: 'Est. Time',
                    value: '$estimatedTime min',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            _buildLocationItem(
              icon: Icons.my_location,
              label: 'From',
              value: _originController.text,
              color: Colors.green,
            ),
            const SizedBox(height: 12),
            _buildLocationItem(
              icon: Icons.location_on,
              label: 'To',
              value: _destinationController.text,
              color: Colors.red,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    label: const Text('Cancel'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Navigation started!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    icon: const Icon(Icons.navigation),
                    label: const Text('Start'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildRouteInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildLocationItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  double _calculateDistance(LatLng from, LatLng to) {
    // Simple distance calculation (Haversine formula)
    const double earthRadius = 6371; // km
    double dLat = _toRadians(to.latitude - from.latitude);
    double dLon = _toRadians(to.longitude - from.longitude);
    double a = (dLat / 2).sin() * (dLat / 2).sin() +
        from.latitude.toRadians() * to.latitude.toRadians() *
        (dLon / 2).sin() * (dLon / 2).sin();
    double c = 2 * (a.sqrt()).asin();
    return earthRadius * c;
  }
  
  double _toRadians(double degree) {
    return degree * 3.141592653589793 / 180;
  }
}

extension on double {
  double toRadians() => this * 3.141592653589793 / 180;
  double sin() => this;
  double sqrt() => this;
  double asin() => this;
}
