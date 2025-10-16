import 'package:flutter/foundation.dart';
import 'package:myfirst_app/models/emergency_contact.dart';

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

  // Getters
  List<EmergencyContact> get emergencyContacts => List.unmodifiable(_emergencyContacts);
  List<Map<String, dynamic>> get emergencyHistory => List.unmodifiable(_emergencyHistory);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Initialize with mock data
  void initializeMockData() {
    _emergencyContacts = [
      EmergencyContact(
        id: '1',
        name: 'John Doe',
        phoneNumber: '+233501234567',
        email: 'john.doe@example.com',
        relationship: 'Spouse',
        isPrimary: true,
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      EmergencyContact(
        id: '2',
        name: 'Police Ghana',
        phoneNumber: '+233302773906',
        relationship: 'Police',
        isPrimary: false,
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
      ),
      EmergencyContact(
        id: '3',
        name: 'Ambulance Service',
        phoneNumber: '+233302737521',
        relationship: 'Medical',
        isPrimary: false,
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
      ),
    ];
    notifyListeners();
  }

  // Add a new emergency contact
  Future<void> addEmergencyContact(EmergencyContact contact) async {
    try {
      _setLoading(true);
      // In a real app, this would make an API call to save the contact
      await Future.delayed(const Duration(milliseconds: 300)); // Simulate network delay
      _emergencyContacts.add(contact);
      _setError(null);
      notifyListeners();
    } catch (e) {
      _setError('Failed to add contact: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Update an existing emergency contact
  Future<void> updateEmergencyContact(EmergencyContact contact) async {
    try {
      _setLoading(true);
      // In a real app, this would make an API call to update the contact
      await Future.delayed(const Duration(milliseconds: 300)); // Simulate network delay
      final index = _emergencyContacts.indexWhere((c) => c.id == contact.id);
      if (index != -1) {
        _emergencyContacts[index] = contact;
        _setError(null);
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to update contact: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Remove an emergency contact
  Future<void> removeEmergencyContact(String contactId) async {
    try {
      _setLoading(true);
      // In a real app, this would make an API call to remove the contact
      await Future.delayed(const Duration(milliseconds: 300)); // Simulate network delay
      _emergencyContacts.removeWhere((contact) => contact.id == contactId);
      _setError(null);
      notifyListeners();
    } catch (e) {
      _setError('Failed to remove contact: $e');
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
