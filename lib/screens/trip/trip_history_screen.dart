import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/trip.dart';
import '../../providers/trip_provider.dart';

class TripHistoryScreen extends StatefulWidget {
  const TripHistoryScreen({super.key});

  @override
  _TripHistoryScreenState createState() => _TripHistoryScreenState();
}

class _TripHistoryScreenState extends State<TripHistoryScreen> {
  @override
  void initState() {
    super.initState();
    // Load trip history when the screen is first shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTripHistory();
    });
  }

  Future<void> _loadTripHistory() async {
    final tripProvider = context.read<TripProvider>();
    if (tripProvider.tripHistory.isEmpty) {
      await tripProvider.loadTripHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tripProvider = Provider.of<TripProvider>(context);
    final tripHistory = tripProvider.tripHistory;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trip History'),
        elevation: 0,
      ),
      body: tripProvider.isLoading && tripHistory.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : tripHistory.isEmpty
              ? _buildEmptyState()
              : _buildTripList(tripHistory),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.directions_car,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 20),
          Text(
            'No Trip History',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Your completed trips will appear here',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildTripList(List<Trip> trips) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: trips.length,
      itemBuilder: (context, index) {
        final trip = trips[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: ListTile(
            leading: const Icon(Icons.directions_car, color: Colors.blue),
            title: Text(
              'Trip - ${trip.route ?? 'Route ${trip.id.substring(0, 8)}'}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              '${_formatDate(trip.startTime)} • ${_formatDuration(Duration(seconds: trip.duration))}',
              style: const TextStyle(fontSize: 12),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showTripDetails(context, trip);
            },
          ),
        );
      },
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Unknown date';
    return DateFormat('MMM d, y • hh:mm a').format(date);
  }

  String _formatDuration(Duration? duration) {
    if (duration == null) return 'Unknown duration';
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours}h ${minutes}m';
  }

  void _showTripDetails(BuildContext context, Trip trip) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.directions_car, color: Colors.blue, size: 28),
                    const SizedBox(width: 12),
                    Text(
                      'Trip Details',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildDetailRow('Route', trip.route ?? 'Trip ${trip.id.substring(0, 8)}'),
                _buildDetailRow('Start Time', _formatDate(trip.startTime)),
                _buildDetailRow('End Time', _formatDate(trip.endTime)),
                _buildDetailRow('Duration', _formatDuration(Duration(seconds: trip.duration))),
                _buildDetailRow('Distance', '${trip.totalDistance.toStringAsFixed(1)} km'),
                _buildDetailRow('Avg. Speed', '${trip.avgSpeed.toStringAsFixed(1)} km/h'),
                _buildDetailRow('Max. Speed', '${trip.maxSpeed.toStringAsFixed(1)} km/h'),
                _buildDetailRow('Hazards', '${trip.hazardsEncountered}'),
                _buildDetailRow(
                  'Safety Score',
                  '${trip.safetyScore}/100',
                  valueColor: _getSafetyScoreColor(trip.safetyScore),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('CLOSE'),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              color: valueColor ?? Colors.black87,
            ),
          ),
          const Divider(height: 24),
        ],
      ),
    );
  }

  Color _getSafetyScoreColor(int score) {
    if (score >= 80) return Colors.green;
    if (score >= 50) return Colors.orange;
    return Colors.red;
  }
}
