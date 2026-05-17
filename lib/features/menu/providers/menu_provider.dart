import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/menu_model.dart';
import '../data/services/menu_service.dart';

final menuServiceProvider = Provider<MenuService>((ref) {
  return MenuService();
});

final menuProvider = StateNotifierProvider<MenuNotifier, List<MenuModel>>((
  ref,
) {
  return MenuNotifier(ref.read(menuServiceProvider));
});

class MenuNotifier extends StateNotifier<List<MenuModel>> {
  final MenuService _service;

  MenuNotifier(this._service) : super([]);

  bool isLoading = false;

  Future<void> fetchMenus() async {
    try {
      isLoading = true;

      final menus = await _service.getMenus();

      state = menus;
    } catch (e) {
      print(e);
    } finally {
      isLoading = false;
    }
  }
}
