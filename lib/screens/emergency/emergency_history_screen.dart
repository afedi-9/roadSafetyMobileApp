import 'package:flutter/material.dart';
import 'package:myfirst_app/providers/emergency_provider.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class EmergencyHistoryScreen extends StatefulWidget {
  const EmergencyHistoryScreen({super.key});

  @override
  _EmergencyHistoryScreenState createState() => _EmergencyHistoryScreenState();
}

class _EmergencyHistoryScreenState extends State<EmergencyHistoryScreen> {
  @override
  void initState() {
    super.initState();
    // Load emergency history when the screen is first shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadEmergencyHistory();
    });
  }

  Future<void> _loadEmergencyHistory() async {
    final emergencyProvider = context.read<EmergencyProvider>();
    if (emergencyProvider.emergencyHistory.isEmpty) {
      await emergencyProvider.loadEmergencyHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final emergencyProvider = Provider.of<EmergencyProvider>(context);
    final emergencyHistory = emergencyProvider.emergencyHistory;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency History'),
        elevation: 0,
        actions: [
          if (emergencyHistory.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Clear All',
              onPressed: () => _showClearHistoryDialog(context),
            ),
        ],
      ),
      body: emergencyProvider.isLoading && emergencyHistory.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : emergencyHistory.isEmpty
              ? _buildEmptyState()
              : _buildHistoryList(emergencyHistory),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 20),
          Text(
            'No Emergency History',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Your emergency alerts will appear here',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList(List<Map<String, dynamic>> history) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final alert = history[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: ListTile(
            leading: const Icon(Icons.warning_amber_rounded, color: Colors.orange),
            title: Text(
              alert['message'] ?? 'Emergency Alert',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              DateFormat('MMM d, y • hh:mm a').format(
                alert['timestamp'] is DateTime 
                    ? alert['timestamp'] 
                    : DateTime.now(),
              ),
              style: const TextStyle(fontSize: 12),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showEmergencyDetails(context, alert);
            },
          ),
        );
      },
    );
  }

  void _showEmergencyDetails(BuildContext context, Map<String, dynamic> alert) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
                const SizedBox(width: 12),
                Text(
                  'Emergency Details',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildDetailRow('Status', alert['status']?.toString() ?? 'Completed'),
            _buildDetailRow('Time', 
              DateFormat('MMM d, y • hh:mm a').format(
                alert['timestamp'] is DateTime 
                    ? alert['timestamp'] 
                    : DateTime.now(),
              ),
            ),
            if (alert['message'] != null)
              _buildDetailRow('Message', alert['message']),
            if (alert['location'] != null)
              _buildDetailRow('Location', 'View on map', isClickable: true, onTap: () {
                // TODO: Open maps with the location
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Opening location in maps...')),
                );
              }),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('CLOSE'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isClickable = false, VoidCallback? onTap}) {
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
          GestureDetector(
            onTap: isClickable ? onTap : null,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                color: isClickable ? Theme.of(context).primaryColor : Colors.black87,
                decoration: isClickable ? TextDecoration.underline : null,
              ),
            ),
          ),
          const Divider(height: 24),
        ],
      ),
    );
  }

  Future<void> _showClearHistoryDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text(
            'Are you sure you want to clear all emergency history? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('CLEAR'),
          ),
        ],
      ),
    ) ?? false;

    if (confirmed && mounted) {
      final emergencyProvider = context.read<EmergencyProvider>();
      await emergencyProvider.clearEmergencyHistory();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Emergency history cleared')),
        );
      }
    }
  }
}
