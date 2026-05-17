import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/services/table_service.dart';
import '../../../../shared/models/table_model.dart';

final tableServiceProvider = Provider<TableService>((ref) {
  return TableService();
});

final tableProvider = StateNotifierProvider<TableNotifier, List<TableModel>>((ref) {
  final service = ref.read(tableServiceProvider);
  return TableNotifier(service);
});

class TableNotifier extends StateNotifier<List<TableModel>> {
  final TableService _service;
  Timer? _timer;

  TableNotifier(this._service) : super([]) {
    fetchTables();
    startPolling();
  }

  Future<void> fetchTables() async {
    final tables = await _service.getTables();
    state = tables;
  }

  void startPolling() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        fetchTables();
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
