import 'package:flutter/material.dart';
import 'package:myfirst_app/models/emergency_contact.dart';
import 'package:myfirst_app/providers/emergency_provider.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

enum EmergencyType {
  medical,
  police,
  roadside,
  other,
}

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: const _EmergencyBody(),
    );
  }
}

class _EmergencyBody extends StatefulWidget {
  const _EmergencyBody();

  @override
  _EmergencyBodyState createState() => _EmergencyBodyState();
}

class _EmergencyBodyState extends State<_EmergencyBody> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final emergencyProvider = Provider.of<EmergencyProvider>(context);
    
    return SafeArea(
      child: emergencyProvider.isLoading || _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),
        _buildSOSButton(context),
        const SizedBox(height: 30),
        _buildQuickActions(context),
        const SizedBox(height: 20),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Emergency Contacts',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        _buildEmergencyContacts(context),
      ],
    );
  }

  Widget _buildSOSButton(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1.0, end: 1.1),
      duration: const Duration(seconds: 1),
      curve: Curves.easeInOut,
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: GestureDetector(
            onTapDown: (_) => _handleSOS(context),
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFF3B30), Color(0xFFD70015)],
                ),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.4),
                    blurRadius: 25,
                    spreadRadius: 10,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.emergency,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'EMERGENCY',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Press and hold for 3 seconds',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final emergencyProvider = Provider.of<EmergencyProvider>(context);
    final primaryContact = emergencyProvider.emergencyContacts.isNotEmpty
        ? emergencyProvider.emergencyContacts.firstWhere(
            (contact) => contact.isPrimary,
            orElse: () => emergencyProvider.emergencyContacts.first,
          )
        : EmergencyContact(
            id: 'default',
            name: 'Emergency',
            phoneNumber: '191',
            relationship: 'Emergency',
            isPrimary: true,
            createdAt: DateTime.now(),
          );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildQuickActionButton(
                context,
                icon: Icons.phone,
                label: 'Call ${primaryContact.name.split(' ')[0]}',
                color: Colors.green,
                onTap: () => _callEmergencyNumber(primaryContact.phoneNumber),
              ),
              _buildQuickActionButton(
                context,
                icon: Icons.local_police,
                label: 'Call Police',
                color: Colors.blue,
                onTap: () => _callEmergencyNumber('191'),
              ),
              _buildQuickActionButton(
                context,
                icon: Icons.local_hospital,
                label: 'Ambulance',
                color: Colors.orange,
                onTap: () => _callEmergencyNumber('193'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(50),
          child: Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2),
            ),
            child: Icon(icon, color: color, size: 30),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 80,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildEmergencyContacts(BuildContext context) {
    final emergencyProvider = Provider.of<EmergencyProvider>(context);
    final contacts = emergencyProvider.emergencyContacts;
    
    return Expanded(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'My Emergency Contacts',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/manage-contacts');
                  },
                  child: const Text('Manage'),
                ),
              ],
            ),
          ),
          Expanded(
            child: contacts.isEmpty
                ? const Center(
                    child: Text('No emergency contacts added yet'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    itemCount: contacts.length,
                    itemBuilder: (context, index) {
                      final contact = contacts[index];
                      return _buildContactItem(context, contact);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem(BuildContext context, EmergencyContact contact) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: contact.isPrimary ? Colors.red[100] : Colors.grey[200],
          child: Icon(
            contact.isPrimary ? Icons.star : Icons.person,
            color: contact.isPrimary ? Colors.red : Colors.grey,
          ),
        ),
        title: Text(contact.name),
        subtitle: Text(contact.relationship),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.message, color: Colors.blue),
              onPressed: () => _sendMessage(context, contact),
            ),
            IconButton(
              icon: const Icon(Icons.phone, color: Colors.green),
              onPressed: () => _callEmergencyNumber(contact.phoneNumber),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSOS(BuildContext context) async {
    if (!mounted) return;
    
    // Show the emergency alert dialog
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false, // Prevent dismissing by tapping outside
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        content: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Warning icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_rounded,
                  color: Colors.red,
                  size: 50,
                ),
              ),
              const SizedBox(height: 20),
              
              // Title
              const Text(
                'Emergency Alert',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 15),
              
              // Message
              const Text(
                'Are you sure you want to send an emergency alert? Your emergency contacts will be notified immediately.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 25),
              
              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Cancel Button
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        side: const BorderSide(color: Colors.grey),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'CANCEL',
                        style: TextStyle(
                          color: Colors.black54,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  
                  // Send Alert Button
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'SEND ALERT',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ) ?? false;

    if (!confirmed || !mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final emergencyProvider = Provider.of<EmergencyProvider>(context, listen: false);
      
      // Trigger emergency
      await emergencyProvider.triggerEmergency(
        message: 'I need help! This is an emergency!',
        shareLocation: true,
      );

      // Show success message
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Emergency alert sent successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      // Show error message
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to send emergency alert. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _callEmergencyNumber(String phoneNumber) async {
    final url = 'tel:$phoneNumber';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  Future<void> _sendMessage(BuildContext context, EmergencyContact contact) async {
    final message = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Message ${contact.name}'),
        content: const TextField(
          decoration: InputDecoration(
            hintText: 'Type your emergency message...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              const text = ''; // In a real app, get the text from the form
              Navigator.of(context).pop(text);
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );

    if (message != null && message.isNotEmpty) {
      // In a real app, implement SMS sending
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Message sent!')),
        );
      }
    }
  }
}
