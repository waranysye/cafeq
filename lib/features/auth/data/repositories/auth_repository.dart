import '../services/auth_service.dart';

class AuthRepository {
  final AuthService _service = AuthService();

  Future<Map<String, dynamic>> login(String email, String password) async {
    return _service.login(email: email, password: password);
  }

  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    return _service.register(name: name, email: email, password: password);
  }
}
