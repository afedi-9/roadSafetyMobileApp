import 'package:flutter/material.dart';
import 'package:myfirst_app/models/emergency_contact.dart';
import 'package:myfirst_app/providers/emergency_provider.dart';
import 'package:provider/provider.dart';

class ManageContactsScreen extends StatefulWidget {
  const ManageContactsScreen({super.key});

  @override
  _ManageContactsScreenState createState() => _ManageContactsScreenState();
}

class _ManageContactsScreenState extends State<ManageContactsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _relationshipController = TextEditingController();
  bool _isPrimary = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _relationshipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final emergencyProvider = Provider.of<EmergencyProvider>(context);
    final contacts = emergencyProvider.emergencyContacts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Emergency Contacts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddContactDialog(context),
          ),
        ],
      ),
      body: emergencyProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : contacts.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.contact_emergency,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'No emergency contacts',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      const Text('Tap + to add a new contact'),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: contacts.length,
                  itemBuilder: (context, index) {
                    final contact = contacts[index];
                    return _buildContactItem(context, contact);
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddContactDialog(context),
        child: const Icon(Icons.add),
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
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(contact.phoneNumber),
            if (contact.email?.isNotEmpty ?? false) Text(contact.email!),
            Text(
              contact.relationship,
              style: const TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => _showEditContactDialog(context, contact),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _confirmDeleteContact(context, contact.id),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddContactDialog(BuildContext context) {
    _clearForm();
    _showContactDialog(context, isEditing: false);
  }

  void _showEditContactDialog(BuildContext context, EmergencyContact contact) {
    _nameController.text = contact.name;
    _phoneController.text = contact.phoneNumber;
    _emailController.text = contact.email ?? '';
    _relationshipController.text = contact.relationship;
    _isPrimary = contact.isPrimary;

    _showContactDialog(context, isEditing: true, contact: contact);
  }

  void _showContactDialog(
    BuildContext context, {
    required bool isEditing,
    EmergencyContact? contact,
  }) {
    final isFormEdit = isEditing && contact != null;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isFormEdit ? 'Edit Contact' : 'Add Emergency Contact'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Name is required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon: Icon(Icons.phone),
                    hintText: '+233XXXXXXXXX',
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Phone number is required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email (Optional)',
                    prefixIcon: Icon(Icons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _relationshipController,
                  decoration: const InputDecoration(
                    labelText: 'Relationship',
                    prefixIcon: Icon(Icons.people),
                    hintText: 'e.g., Spouse, Parent, Friend',
                  ),
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Relationship is required' : null,
                ),
                const SizedBox(height: 16),
                CheckboxListTile(
                  title: const Text('Primary Contact'),
                  subtitle: const Text('This contact will be notified first in emergencies'),
                  value: _isPrimary,
                  onChanged: (value) {
                    setState(() {
                      _isPrimary = value ?? false;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_formKey.currentState?.validate() ?? false) {
                await _saveContact(context, isEditing: isFormEdit, contact: contact);
              }
            },
            child: Text(isFormEdit ? 'Update' : 'Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveContact(
    BuildContext context, {
    required bool isEditing,
    EmergencyContact? contact,
  }) async {
    if (_formKey.currentState?.validate() ?? false) {
      final provider = Provider.of<EmergencyProvider>(context, listen: false);
      final newContact = EmergencyContact(
        id: isEditing ? contact!.id : DateTime.now().toString(),
        name: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        email: _emailController.text.trim().isNotEmpty
            ? _emailController.text.trim()
            : null,
        relationship: _relationshipController.text.trim(),
        isPrimary: _isPrimary,
      );

      if (isEditing) {
        await provider.updateEmergencyContact(newContact);
      } else {
        await provider.addEmergencyContact(newContact);
      }

      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _confirmDeleteContact(BuildContext context, String contactId) async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Contact'),
            content: const Text('Are you sure you want to delete this contact?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('CANCEL'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('DELETE'),
              ),
            ],
          ),
        ) ??
        false;

    if (confirmed) {
      try {
        final provider = Provider.of<EmergencyProvider>(context, listen: false);
        await provider.removeEmergencyContact(contactId);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete contact: $e')),
          );
        }
      }
    }
  }

  void _clearForm() {
    _nameController.clear();
    _phoneController.clear();
    _emailController.clear();
    _relationshipController.clear();
    _isPrimary = false;
  }
}
