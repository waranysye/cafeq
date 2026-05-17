import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/queue_model.dart';
import '../data/services/queue_service.dart';

class QueueState {
  final QueueModel? model;
  final String branch;
  final String area;
  final int guests;

  bool get isInQueue => model != null && (model!.status.toUpperCase() == 'WAITING' || model!.status.toUpperCase() == 'READY');
  bool get tableReady => model != null && model!.status.toUpperCase() == 'READY';
  
  String get queueNumber => model?.queueNumber ?? '';
  String get currentServing => model?.currentServing ?? '';
  String get estimatedWait => model?.estimatedWait ?? '';

  QueueState({
    this.model,
    this.branch = 'CafeQ Dago Bandung',
    this.area = 'Indoor',
    this.guests = 0,
  });

  QueueState copyWith({
    QueueModel? Function()? model,
    String? branch,
    String? area,
    int? guests,
  }) {
    return QueueState(
      model: model != null ? model() : this.model,
      branch: branch ?? this.branch,
      area: area ?? this.area,
      guests: guests ?? this.guests,
    );
  }
}

final queueServiceProvider = Provider<QueueService>((ref) {
  return QueueService();
});

final queueProvider = StateNotifierProvider<QueueNotifier, QueueState>((ref) {
  return QueueNotifier(ref.read(queueServiceProvider));
});

class QueueNotifier extends StateNotifier<QueueState> {
  final QueueService _service;
  Timer? _pollingTimer;

  QueueNotifier(this._service) : super(QueueState()) {
    fetchQueue();
    // Periodically poll every 3 seconds to get instant seat assignments from host stand
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        fetchQueue();
      }
    });
  }

  Future<void> fetchQueue() async {
    final model = await _service.getCurrentQueue();
    if (mounted) {
      state = state.copyWith(model: () => model);
    }
  }

  Future<void> joinQueue() async {
    await _service.joinQueue(state.branch, state.area, state.guests);
    await fetchQueue();
  }

  Future<void> cancelQueue() async {
    await _service.cancelQueue();
    if (mounted) {
      state = state.copyWith(model: () => null);
    }
  }

  Future<void> readyQueue() async {
    await _service.readyQueue();
    await fetchQueue();
  }

  void selectBranch(String branch) {
    state = state.copyWith(branch: branch);
  }

  void selectArea(String area) {
    state = state.copyWith(area: area);
  }

  void increaseGuests() {
    state = state.copyWith(guests: state.guests + 1);
  }

  void decreaseGuests() {
    if (state.guests > 0) {
      state = state.copyWith(guests: state.guests - 1);
    }
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }
}
