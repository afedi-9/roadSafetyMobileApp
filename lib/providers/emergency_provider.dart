import 'package:flutter/foundation.dart';
import 'package:myfirst_app/models/emergency_contact.dart';
import 'package:myfirst_app/services/supabase_services.dart';
import 'dart:async';

class EmergencyProvider with ChangeNotifier {
  // Singleton instance
  static final EmergencyProvider _instance = EmergencyProvider._internal();
  factory EmergencyProvider() => _instance;
  EmergencyProvider._internal();

  // State
  List<EmergencyContact> _emergencyContacts = [];
  final List<Map<String, dynamic>> _emergencyHistory = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription? _contactsSubscription;
  StreamSubscription? _alertsSubscription;

  // Getters
  List<EmergencyContact> get emergencyContacts => List.unmodifiable(_emergencyContacts);
  List<Map<String, dynamic>> get emergencyHistory => List.unmodifiable(_emergencyHistory);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load contacts from Supabase
  Future<void> loadContacts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final contacts = await emergencyService.getEmergencyContacts();
      _emergencyContacts = contacts.map((data) => EmergencyContact(
        id: data['id'],
        name: data['name'],
        phoneNumber: data['phone_number'],
        email: data['email'],
        relationship: data['relationship'],
        isPrimary: data['is_primary'] ?? false,
        createdAt: DateTime.parse(data['created_at']),
      )).toList();
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ Error loading contacts: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Initialize real-time subscriptions
  void initializeRealtime() {
    // Listen to contact changes
    _contactsSubscription = emergencyService.getEmergencyContacts()
        .asStream()
        .listen((contacts) {
      _emergencyContacts = contacts.map((data) => EmergencyContact(
        id: data['id'],
        name: data['name'],
        phoneNumber: data['phone_number'],
        email: data['email'],
        relationship: data['relationship'],
        isPrimary: data['is_primary'] ?? false,
        createdAt: DateTime.parse(data['created_at']),
      )).toList();
      notifyListeners();
    });
    notifyListeners();
  }

  // Add a new emergency contact
  Future<void> addEmergencyContact(EmergencyContact contact) async {
    try {
      _setLoading(true);
      
      final id = await emergencyService.addEmergencyContact(
        name: contact.name,
        phoneNumber: contact.phoneNumber,
        relationship: contact.relationship,
        isPrimary: contact.isPrimary,
      );
      
      if (id != null) {
        await loadContacts(); // Reload to get fresh data
        _setError(null);
      }
    } catch (e) {
      _setError('Failed to add contact: $e');
      debugPrint('\u274c Error adding contact: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Update an existing emergency contact
  Future<void> updateEmergencyContact(EmergencyContact contact) async {
    try {
      _setLoading(true);
      
      await emergencyService.updateEmergencyContact(
        contactId: contact.id,
        name: contact.name,
        phoneNumber: contact.phoneNumber,
        relationship: contact.relationship,
        isPrimary: contact.isPrimary,
      );
      
      await loadContacts(); // Reload to get fresh data
      _setError(null);
    } catch (e) {
      _setError('Failed to update contact: $e');
      debugPrint('\u274c Error updating contact: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Remove an emergency contact
  Future<void> removeEmergencyContact(String contactId) async {
    try {
      _setLoading(true);
      
      await emergencyService.deleteEmergencyContact(contactId);
      await loadContacts(); // Reload to get fresh data
      _setError(null);
    } catch (e) {
      _setError('Failed to remove contact: $e');
      debugPrint('\u274c Error removing contact: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Trigger emergency alert
  Future<Map<String, dynamic>> triggerEmergency({
    String? message,
    bool shareLocation = true,
  }) async {
    try {
      _setLoading(true);
      final timestamp = DateTime.now();
      
      // In a real app, this would get the current location and send notifications
      await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
      
      final emergencyRecord = {
        'id': 'emergency_${timestamp.millisecondsSinceEpoch}',
        'timestamp': timestamp,
        'status': 'completed',
        'notifiedContacts': _emergencyContacts
            .where((contact) => contact.isPrimary)
            .map((contact) => contact.id)
            .toList(),
        'message': message ?? 'I need help! This is an emergency!',
      };

      _emergencyHistory.add(emergencyRecord);
      _setError(null);
      notifyListeners();
      
      return emergencyRecord;
    } catch (e) {
      _setError('Failed to trigger emergency: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Get emergency history (synchronous version)
  List<Map<String, dynamic>> getEmergencyHistory() {
    return List.unmodifiable(_emergencyHistory);
  }
  
  // Load emergency history (asynchronous version for future use)
  Future<void> loadEmergencyHistory() async {
    try {
      _setLoading(true);
      // In a real app, this would fetch history from an API
      await Future.delayed(const Duration(milliseconds: 300)); // Simulate network delay
      _setError(null);
      notifyListeners();
    } catch (e) {
      _setError('Failed to load history: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Clear emergency history
  Future<void> clearEmergencyHistory() async {
    try {
      _setLoading(true);
      // In a real app, this would make an API call to clear history
      await Future.delayed(const Duration(milliseconds: 300)); // Simulate network delay
      _emergencyHistory.clear();
      _setError(null);
      notifyListeners();
    } catch (e) {
      _setError('Failed to clear history: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    if (error != null) {
      debugPrint('EmergencyProvider Error: $error');
    }
  }
}
