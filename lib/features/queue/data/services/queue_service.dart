import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../shared/models/queue_model.dart';

class QueueService {
  final String baseUrl = 'http://10.0.2.2:3000/api/queue';

  Future<QueueModel?> getCurrentQueue() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId') ?? '';
    final response = await http.get(Uri.parse('$baseUrl/current?userId=$userId'));

    final json = jsonDecode(response.body);

    if (json['data'] == null) return null;

    return QueueModel.fromJson(json['data']);
  }

  Future<void> joinQueue(String branch, String area, int people) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId');

    await http.post(
      Uri.parse('$baseUrl/join'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'branch': branch,
        'area': area,
        'people': people,
        'userId': userId,
      }),
    );
  }

  Future<void> cancelQueue() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId') ?? '';
    await http.post(
      Uri.parse('$baseUrl/cancel'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
      }),
    );
  }

  Future<void> readyQueue() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId') ?? '';
    await http.post(
      Uri.parse('$baseUrl/ready'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
      }),
    );
  }
}
