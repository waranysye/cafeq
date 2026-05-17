import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../shared/models/notification_model.dart';

class NotificationService {
  final String baseUrl = 'http://10.0.2.2:3000/api/notifications';

  Future<List<NotificationModel>> getNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId') ?? '';
      final response = await http.get(Uri.parse('$baseUrl?userId=$userId'));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success'] == true && json['data'] != null) {
          final List<dynamic> list = json['data'];
          return list.map((item) => NotificationModel.fromJson(item)).toList();
        }
      }
    } catch (e) {
      print('Error fetching notifications: $e');
    }
    return [];
  }

  Future<void> markAllAsRead() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId') ?? '';
      await http.put(
        Uri.parse('$baseUrl/read-all'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userId': userId}),
      );
    } catch (e) {
      print('Error marking all notifications as read: $e');
    }
  }

  Future<void> markAsRead(int id) async {
    try {
      await http.put(Uri.parse('$baseUrl/$id/read'));
    } catch (e) {
      print('Error marking notification as read: $e');
    }
  }
}
