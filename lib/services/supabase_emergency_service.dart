import 'package:flutter/material.dart';
import 'package:myfirst_app/config/supabase_config.dart';

class SupabaseEmergencyService {
  static final SupabaseEmergencyService _instance = SupabaseEmergencyService._internal();
  factory SupabaseEmergencyService() => _instance;
  SupabaseEmergencyService._internal();

  /// Get user emergency contacts
  Future<List<Map<String, dynamic>>> getEmergencyContacts() async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) return [];

      final response = await supabase
          .from('emergency_contacts')
          .select()
          .eq('user_id', userId)
          .order('is_primary', ascending: false)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('❌ Get emergency contacts error: $e');
      return [];
    }
  }

  /// Add emergency contact
  Future<String?> addEmergencyContact({
    required String name,
    required String phoneNumber,
    required String relationship,
    bool isPrimary = false,
  }) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) throw Exception('No user logged in');

      // If setting as primary, unset other primary contacts
      if (isPrimary) {
        await supabase
            .from('emergency_contacts')
            .update({'is_primary': false})
            .eq('user_id', userId)
            .eq('is_primary', true);
      }

      final contactData = {
        'user_id': userId,
        'name': name,
        'phone_number': phoneNumber,
        'relationship': relationship,
        'is_primary': isPrimary,
        'created_at': DateTime.now().toIso8601String(),
      };

      final response = await supabase
          .from('emergency_contacts')
          .insert(contactData)
          .select()
          .single();

      debugPrint('✅ Emergency contact added: ${response['id']}');
      return response['id'];
    } catch (e) {
      debugPrint('❌ Add emergency contact error: $e');
      return null;
    }
  }

  /// Update emergency contact
  Future<bool> updateEmergencyContact({
    required String contactId,
    String? name,
    String? phoneNumber,
    String? relationship,
    bool? isPrimary,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (phoneNumber != null) updates['phone_number'] = phoneNumber;
      if (relationship != null) updates['relationship'] = relationship;
      if (isPrimary != null) updates['is_primary'] = isPrimary;

      // If setting as primary, unset other primary contacts
      if (isPrimary == true) {
        final userId = getCurrentUserId();
        if (userId != null) {
          await supabase
              .from('emergency_contacts')
              .update({'is_primary': false})
              .eq('user_id', userId)
              .eq('is_primary', true);
        }
      }

      await supabase
          .from('emergency_contacts')
          .update(updates)
          .eq('id', contactId);

      debugPrint('✅ Emergency contact updated: $contactId');
      return true;
    } catch (e) {
      debugPrint('❌ Update emergency contact error: $e');
      return false;
    }
  }

  /// Delete emergency contact
  Future<bool> deleteEmergencyContact(String contactId) async {
    try {
      await supabase
          .from('emergency_contacts')
          .delete()
          .eq('id', contactId);

      debugPrint('✅ Emergency contact deleted: $contactId');
      return true;
    } catch (e) {
      debugPrint('❌ Delete emergency contact error: $e');
      return false;
    }
  }

  /// Set primary contact
  Future<bool> setPrimaryContact(String contactId) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) throw Exception('No user logged in');

      // Unset all primary contacts
      await supabase
          .from('emergency_contacts')
          .update({'is_primary': false})
          .eq('user_id', userId);

      // Set new primary
      await supabase
          .from('emergency_contacts')
          .update({'is_primary': true})
          .eq('id', contactId);

      debugPrint('✅ Primary contact set: $contactId');
      return true;
    } catch (e) {
      debugPrint('❌ Set primary contact error: $e');
      return false;
    }
  }

  /// Send SOS alert
  Future<String?> sendSOSAlert({
    required String message,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) throw Exception('No user logged in');

      final alertData = <String, dynamic>{
        'user_id': userId,
        'message': message,
        'status': 'active',
        'created_at': DateTime.now().toIso8601String(),
      };

      if (latitude != null && longitude != null) {
        alertData['latitude'] = latitude;
        alertData['longitude'] = longitude;
        alertData['location'] = 'POINT($longitude $latitude)';
      }

      final response = await supabase
          .from('emergency_alerts')
          .insert(alertData)
          .select()
          .single();

      final alertId = response['id'];

      // Get emergency contacts
      final contacts = await getEmergencyContacts();
      
      // Send notifications (in real app, this would trigger SMS/push notifications)
      int notifiedCount = 0;
      for (final contact in contacts) {
        // Create notification record
        await supabase.from('notifications').insert({
          'user_id': userId,
          'title': 'Emergency Alert',
          'message': 'SOS alert from ${contact['name']}: $message',
          'type': 'emergency',
          'related_id': alertId,
          'related_type': 'emergency_alert',
        });
        notifiedCount++;
      }

      // Update alert with notification count
      await supabase
          .from('emergency_alerts')
          .update({'contacts_notified': notifiedCount})
          .eq('id', alertId);

      debugPrint('✅ SOS alert sent: $alertId (notified $notifiedCount contacts)');
      return alertId;
    } catch (e) {
      debugPrint('❌ Send SOS alert error: $e');
      return null;
    }
  }

  /// Get user's emergency alerts
  Future<List<Map<String, dynamic>>> getEmergencyAlerts() async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) return [];

      final response = await supabase
          .from('emergency_alerts')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('❌ Get emergency alerts error: $e');
      return [];
    }
  }

  /// Resolve emergency alert
  Future<bool> resolveEmergencyAlert(String alertId) async {
    try {
      await supabase
          .from('emergency_alerts')
          .update({
            'status': 'resolved',
            'resolved_at': DateTime.now().toIso8601String(),
          })
          .eq('id', alertId);

      debugPrint('✅ Emergency alert resolved: $alertId');
      return true;
    } catch (e) {
      debugPrint('❌ Resolve emergency alert error: $e');
      return false;
    }
  }

  /// Cancel emergency alert
  Future<bool> cancelEmergencyAlert(String alertId) async {
    try {
      await supabase
          .from('emergency_alerts')
          .update({
            'status': 'cancelled',
            'resolved_at': DateTime.now().toIso8601String(),
          })
          .eq('id', alertId);

      debugPrint('✅ Emergency alert cancelled: $alertId');
      return true;
    } catch (e) {
      debugPrint('❌ Cancel emergency alert error: $e');
      return false;
    }
  }

  /// Get all emergency alerts (admin)
  Future<List<Map<String, dynamic>>> getAllEmergencyAlerts({int limit = 50}) async {
    try {
      final response = await supabase
          .from('emergency_alerts')
          .select('*, users(full_name, email, phone_number)')
          .order('created_at', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('❌ Get all emergency alerts error: $e');
      return [];
    }
  }

  /// Listen to emergency alerts (real-time)
  Stream<List<Map<String, dynamic>>> watchEmergencyAlerts() {
    final userId = getCurrentUserId();
    if (userId == null) {
      return Stream.value([]);
    }

    return supabase
        .from('emergency_alerts')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false);
  }
}
