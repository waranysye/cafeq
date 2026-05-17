import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/branch_model.dart';
import '../data/services/branch_service.dart';

final branchServiceProvider = Provider<BranchService>((ref) {
  return BranchService();
});

final branchProvider = StateNotifierProvider<BranchNotifier, List<BranchModel>>((ref) {
  return BranchNotifier(ref.read(branchServiceProvider));
});

class BranchNotifier extends StateNotifier<List<BranchModel>> {
  final BranchService _service;

  BranchNotifier(this._service) : super([]) {
    fetchBranches();
  }

  Future<void> fetchBranches() async {
    final branches = await _service.getBranches();
    state = branches;
  }
}
