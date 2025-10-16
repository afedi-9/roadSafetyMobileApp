import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../theme/app_theme.dart';

class RouteDetailsSheet extends StatelessWidget {
  final String distance;
  final String duration;
  final VoidCallback onStartRoute;
  final List<LatLng> polylinePoints;

  const RouteDetailsSheet({
    super.key,
    required this.distance,
    required this.duration,
    required this.onStartRoute,
    required this.polylinePoints,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Route summary
          Row(
            children: [
              const Icon(Icons.route, color: AppTheme.primaryColor),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Route Summary', style: Theme.of(context).textTheme.titleMedium),
                  Text('$distance • $duration'),
                ],
              ),
            ],
          ),
          const Divider(),
          _buildDetailRow(icon: Icons.directions_car, title: 'Distance', value: distance),
          const SizedBox(height: 8),
          _buildDetailRow(icon: Icons.timer, title: 'Estimated Time', value: duration),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              onStartRoute();
              Navigator.pop(context);
            },
            child: const Text('Start Route'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 20),
        const SizedBox(width: 12),
        Text(title),
        const Spacer(),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
