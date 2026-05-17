import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/menu_model.dart';
import '../../../../core/constants/api_constants.dart';

class MenuService {
  Future<List<MenuModel>> getMenus() async {
    try {
      final response = await http.get(Uri.parse('${ApiConstants.baseUrl}/menu'));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final List menus = data['data'];
          return menus.map((json) => MenuModel.fromJson(json)).toList();
        }
      }
      return [];
    } catch (e) {
      print('Error fetching menus: $e');
      return [];
    }
  }
}
