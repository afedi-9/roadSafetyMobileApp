import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:myfirst_app/models/emergency_contact.dart';

class EmergencyService {
  // Singleton pattern
  static final EmergencyService _instance = EmergencyService._internal();
  factory EmergencyService() => _instance;
  EmergencyService._internal() {
    // Initialize with mock data
    _initializeMockData();
  }

  // Mock data storage
  final List<EmergencyContact> _emergencyContacts = [];
  final List<Map<String, dynamic>> _emergencyHistory = [];
  
  // Getters
  List<EmergencyContact> get emergencyContacts => List.unmodifiable(_emergencyContacts);
  List<Map<String, dynamic>> get emergencyHistory => List.unmodifiable(_emergencyHistory);

  // Initialize with mock data
  void _initializeMockData() {
    _emergencyContacts.addAll([
      EmergencyContact(
        id: '1',
        name: 'John Doe',
        phoneNumber: '+233501234567',
        email: 'john.doe@example.com',
        relationship: 'Spouse',
        isPrimary: true,
      ),
      EmergencyContact(
        id: '2',
        name: 'Police Ghana',
        phoneNumber: '+233302773906',
        relationship: 'Police',
      ),
      EmergencyContact(
        id: '3',
        name: 'Ambulance Service',
        phoneNumber: '+233302737521',
        relationship: 'Medical',
      ),
    ]);
  }

  // Add a new emergency contact
  Future<void> addEmergencyContact(EmergencyContact contact) async {
    _emergencyContacts.add(contact);
    // In a real app, this would make an API call to save the contact
    await Future.delayed(const Duration(milliseconds: 300)); // Simulate network delay
  }

  // Remove an emergency contact
  Future<void> removeEmergencyContact(String contactId) async {
    _emergencyContacts.removeWhere((contact) => contact.id == contactId);
    // In a real app, this would make an API call to remove the contact
    await Future.delayed(const Duration(milliseconds: 300)); // Simulate network delay
  }

  // Trigger emergency alert
  Future<Map<String, dynamic>> triggerEmergency({
    String? message,
    bool shareLocation = true,
  }) async {
    final timestamp = DateTime.now();
    Position? position;
    
    if (shareLocation) {
      try {
        position = await Geolocator.getCurrentPosition();
      } catch (e) {
        debugPrint('Error getting location: $e');
      }
    }

    // Create emergency record
    final emergencyRecord = {
      'id': 'emergency_${timestamp.millisecondsSinceEpoch}',
      'timestamp': timestamp,
      'location': position != null 
          ? {'lat': position.latitude, 'lng': position.longitude}
          : null,
      'status': 'pending',
      'notifiedContacts': _emergencyContacts
          .where((contact) => contact.isPrimary)
          .map((contact) => contact.id)
          .toList(),
      'message': message,
    };

    _emergencyHistory.add(emergencyRecord);
    
    // In a real app, this would trigger notifications to emergency contacts
    await _notifyEmergencyContacts(emergencyRecord);
    
    return emergencyRecord;
  }

  // Call emergency number directly
  Future<void> callEmergencyNumber(String number) async {
    final url = 'tel:$number';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw 'Could not launch $url';
    }
  }

  // Send SMS to emergency contacts
  Future<void> sendEmergencySMS(String message) async {
    final primaryContacts = _emergencyContacts.where((c) => c.isPrimary);
    
    for (final contact in primaryContacts) {
      final url = 'sms:${contact.phoneNumber}?body=${Uri.encodeComponent(message)}';
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
      }
    }
  }

  // Mock method to simulate notifying emergency contacts
  Future<void> _notifyEmergencyContacts(Map<String, dynamic> emergencyRecord) async {
    debugPrint('Notifying emergency contacts: ${emergencyRecord['id']}');
    // In a real app, this would send push notifications to the contacts
    await Future.delayed(const Duration(seconds: 1));
  }

  // Get emergency history
  List<Map<String, dynamic>> getEmergencyHistory() {
    return List.unmodifiable(_emergencyHistory);
  }

  // Clear emergency history (for testing)
  void clearEmergencyHistory() {
    _emergencyHistory.clear();
  }
}
