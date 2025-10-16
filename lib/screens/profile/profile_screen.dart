import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isEditing = false;
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  // User data
  String _name = 'John Doe';
  String _email = 'john.doe@example.com';
  String _phone = '+233 55 123 4567';
  String _licenseNumber = 'GHA-2023-123456';
  String _vehicleNumber = 'GS 1234-23';

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _profileImage = File(image.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to pick image')),
      );
    }
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() {
        _isEditing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        elevation: 0,
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _toggleEdit,
            )
          else
            TextButton(
              onPressed: _saveProfile,
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Profile Picture
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: theme.primaryColor.withOpacity(0.2),
                    backgroundImage: _profileImage != null
                        ? FileImage(_profileImage!) as ImageProvider
                        : const AssetImage('assets/images/default_avatar.png'),
                    child: _profileImage == null
                        ? const Icon(Icons.person, size: 60, color: Colors.grey)
                        : null,
                  ),
                  if (_isEditing)
                    Container(
                      decoration: BoxDecoration(
                        color: theme.primaryColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                        onPressed: _pickImage,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              
              // User Info Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildInfoRow(
                        context,
                        Icons.person,
                        'Full Name',
                        _isEditing
                            ? TextFormField(
                                initialValue: _name,
                                decoration: const InputDecoration(
                                  hintText: 'Enter your full name',
                                  border: InputBorder.none,
                                ),
                                onSaved: (value) => _name = value!,
                                validator: (value) =>
                                    value!.isEmpty ? 'Please enter your name' : null,
                              )
                            : Text(_name, style: theme.textTheme.titleMedium),
                      ),
                      const Divider(),
                      _buildInfoRow(
                        context,
                        Icons.email,
                        'Email',
                        _isEditing
                            ? TextFormField(
                                initialValue: _email,
                                decoration: const InputDecoration(
                                  hintText: 'Enter your email',
                                  border: InputBorder.none,
                                ),
                                keyboardType: TextInputType.emailAddress,
                                onSaved: (value) => _email = value!,
                                validator: (value) =>
                                    !value!.contains('@') ? 'Enter a valid email' : null,
                              )
                            : Text(_email, style: theme.textTheme.bodyMedium),
                      ),
                      const Divider(),
                      _buildInfoRow(
                        context,
                        Icons.phone,
                        'Phone',
                        _isEditing
                            ? TextFormField(
                                initialValue: _phone,
                                decoration: const InputDecoration(
                                  hintText: 'Enter your phone number',
                                  border: InputBorder.none,
                                ),
                                keyboardType: TextInputType.phone,
                                onSaved: (value) => _phone = value!,
                              )
                            : Text(_phone, style: theme.textTheme.bodyMedium),
                      ),
                      const Divider(),
                      _buildInfoRow(
                        context,
                        Icons.card_membership,
                        'License Number',
                        _isEditing
                            ? TextFormField(
                                initialValue: _licenseNumber,
                                decoration: const InputDecoration(
                                  hintText: 'Enter license number',
                                  border: InputBorder.none,
                                ),
                                onSaved: (value) => _licenseNumber = value!,
                              )
                            : Text(_licenseNumber, style: theme.textTheme.bodyMedium),
                      ),
                      const Divider(),
                      _buildInfoRow(
                        context,
                        Icons.directions_car,
                        'Vehicle Number',
                        _isEditing
                            ? TextFormField(
                                initialValue: _vehicleNumber,
                                decoration: const InputDecoration(
                                  hintText: 'Enter vehicle number',
                                  border: InputBorder.none,
                                ),
                                onSaved: (value) => _vehicleNumber = value!,
                              )
                            : Text(_vehicleNumber, style: theme.textTheme.bodyMedium),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Stats Section
              const Text(
                'Driving Stats',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatCard('2,450', 'km Driven', Icons.directions_car, Colors.blue),
                  _buildStatCard('98%', 'Safety Score', Icons.verified_user, Colors.green),
                  _buildStatCard('24', 'Trips', Icons.flag, Colors.orange),
                ],
              ),
              const SizedBox(height: 24),
              
              // Emergency Contacts
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Emergency Contacts',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  if (_isEditing)
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () {
                        // TODO: Add emergency contact
                      },
                    ),
                ],
              ),
              const SizedBox(height: 8),
              ...List.generate(2, (index) => _buildEmergencyContact(context, index)),
              
              if (_isEditing) ...[
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _toggleEdit,
                    icon: const Icon(Icons.close),
                    label: const Text('Cancel'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[300],
                      foregroundColor: Colors.black87,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
              
              const SizedBox(height: 40), // Extra padding at the bottom
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, Widget value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).primaryColor),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                value,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon, Color color) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyContact(BuildContext context, int index) {
    final contacts = [
      {'name': 'Emergency Services', 'number': '999', 'type': 'Emergency'},
      {'name': 'Road Safety', 'number': '191', 'type': 'Road Safety'},
    ];
    
    final contact = contacts[index];
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.red[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.emergency, color: Colors.red),
        ),
        title: Text(
          contact['name']!,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(contact['number']!),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.red[100],
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Text(
                'Driver Name',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Account Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.email),
              title: const Text('Email'),
              subtitle: const Text('driver@example.com'),
              onTap: () {
                // TODO: Implement email update
              },
            ),
            ListTile(
              leading: const Icon(Icons.phone),
              title: const Text('Phone'),
              subtitle: const Text('+123 456 7890'),
              onTap: () {
                // TODO: Implement phone update
              },
            ),
            ListTile(
              leading: const Icon(Icons.badge),
              title: const Text('Driver ID'),
              subtitle: const Text('DRV-12345'),
              onTap: () {
                // TODO: Show driver ID details
              },
            ),
          ],
        ),
      ),
    );
  }
}
