import 'package:flutter/material.dart';
import 'package:myfirst_app/config/supabase_config.dart';

class SupabaseNotificationService {
  static final SupabaseNotificationService _instance = SupabaseNotificationService._internal();
  factory SupabaseNotificationService() => _instance;
  SupabaseNotificationService._internal();

  /// Get user notifications
  Future<List<Map<String, dynamic>>> getNotifications({bool? unreadOnly}) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) return [];

      var query = supabase
          .from('notifications')
          .select()
          .eq('user_id', userId);

      if (unreadOnly == true) {
        query = query.eq('read', false);
      }

      final response = await query.order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('❌ Get notifications error: $e');
      return [];
    }
  }

  /// Get unread notification count
  Future<int> getUnreadCount() async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) return 0;

      final response = await supabase
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .eq('read', false);

      return response.length;
    } catch (e) {
      debugPrint('❌ Get unread count error: $e');
      return 0;
    }
  }

  /// Mark notification as read
  Future<bool> markAsRead(String notificationId) async {
    try {
      await supabase
          .from('notifications')
          .update({
            'read': true,
            'read_at': DateTime.now().toIso8601String(),
          })
          .eq('id', notificationId);

      debugPrint('✅ Notification marked as read: $notificationId');
      return true;
    } catch (e) {
      debugPrint('❌ Mark as read error: $e');
      return false;
    }
  }

  /// Mark all notifications as read
  Future<bool> markAllAsRead() async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) throw Exception('No user logged in');

      await supabase
          .from('notifications')
          .update({
            'read': true,
            'read_at': DateTime.now().toIso8601String(),
          })
          .eq('user_id', userId)
          .eq('read', false);

      debugPrint('✅ All notifications marked as read');
      return true;
    } catch (e) {
      debugPrint('❌ Mark all as read error: $e');
      return false;
    }
  }

  /// Delete notification
  Future<bool> deleteNotification(String notificationId) async {
    try {
      await supabase
          .from('notifications')
          .delete()
          .eq('id', notificationId);

      debugPrint('✅ Notification deleted: $notificationId');
      return true;
    } catch (e) {
      debugPrint('❌ Delete notification error: $e');
      return false;
    }
  }

  /// Delete all notifications
  Future<bool> deleteAllNotifications() async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) throw Exception('No user logged in');

      await supabase
          .from('notifications')
          .delete()
          .eq('user_id', userId);

      debugPrint('✅ All notifications deleted');
      return true;
    } catch (e) {
      debugPrint('❌ Delete all notifications error: $e');
      return false;
    }
  }

  /// Create notification (admin/system)
  Future<String?> createNotification({
    required String userId,
    required String title,
    required String message,
    required String type,
    String? relatedId,
    String? relatedType,
  }) async {
    try {
      final notificationData = {
        'user_id': userId,
        'title': title,
        'message': message,
        'type': type,
        'related_id': relatedId,
        'related_type': relatedType,
        'created_at': DateTime.now().toIso8601String(),
      };

      final response = await supabase
          .from('notifications')
          .insert(notificationData)
          .select()
          .single();

      debugPrint('✅ Notification created: ${response['id']}');
      return response['id'];
    } catch (e) {
      debugPrint('❌ Create notification error: $e');
      return null;
    }
  }

  /// Send hazard notification to nearby users
  Future<int> sendHazardNotification({
    required String hazardId,
    required String hazardType,
    required double latitude,
    required double longitude,
    int radiusMeters = 5000,
  }) async {
    try {
      // In a real app, you'd query users within radius and send notifications
      // For now, we'll just log it
      debugPrint('📢 Sending hazard notification to nearby users');
      
      // This would typically be done via a Supabase Edge Function
      // or background job that:
      // 1. Finds users within radius
      // 2. Creates notifications for each
      // 3. Sends push notifications
      
      return 0; // Return count of users notified
    } catch (e) {
      debugPrint('❌ Send hazard notification error: $e');
      return 0;
    }
  }

  /// Listen to notifications (real-time)
  Stream<List<Map<String, dynamic>>> watchNotifications() {
    final userId = getCurrentUserId();
    if (userId == null) {
      return Stream.value([]);
    }

    return supabase
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false);
  }

  /// Listen to unread count (real-time)
  Stream<int> watchUnreadCount() {
    final userId = getCurrentUserId();
    if (userId == null) {
      return Stream.value(0);
    }

    return watchNotifications()
        .map((notifications) => notifications.where((n) => n['read'] == false).length);
  }
}
