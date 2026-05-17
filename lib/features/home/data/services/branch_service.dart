import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../shared/models/branch_model.dart';

class BranchService {
  final String baseUrl = 'http://10.0.2.2:3000/api/branches';

  Future<List<BranchModel>> getBranches() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      final json = jsonDecode(response.body);

      if (json['success'] == true) {
        final List data = json['data'];
        return data.map((e) => BranchModel.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching branches: $e');
      return [];
    }
  }
}
