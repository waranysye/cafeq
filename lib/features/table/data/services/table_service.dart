import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../shared/models/table_model.dart';

class TableService {
  final String baseUrl = 'http://10.0.2.2:3000/api/tables';

  Future<List<TableModel>> getTables() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        if (json['success'] == true && json['data'] != null) {
          final List<dynamic> data = json['data'];
          return data.map((item) => TableModel.fromJson(item)).toList();
        }
      }
      return [];
    } catch (e) {
      print('Error fetching tables: $e');
      return [];
    }
  }
}
