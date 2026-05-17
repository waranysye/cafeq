import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authProvider = StateNotifierProvider<AuthNotifier, bool>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider));
});

class AuthNotifier extends StateNotifier<bool> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(false);

  Future<bool> login({required String email, required String password}) async {
    try {
      state = true;

      final response = await _repository.login(email, password);

      if (response['success'] == true) {
        final prefs = await SharedPreferences.getInstance();

        await prefs.setString('token', response['data']['token']);

        return true;
      }

      return false;
    } catch (e) {
      return false;
    } finally {
      state = false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      state = true;

      final response = await _repository.register(name, email, password);

      return response['success'] == true;
    } catch (e) {
      return false;
    } finally {
      state = false;
    }
  }
}
