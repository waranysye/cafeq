import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/notification_model.dart';
import '../data/services/notification_service.dart';

class NotificationState {
  final List<NotificationModel> list;
  final bool isLoading;

  NotificationState({
    this.list = const [],
    this.isLoading = false,
  });

  NotificationState copyWith({
    List<NotificationModel>? list,
    bool? isLoading,
  }) {
    return NotificationState(
      list: list ?? this.list,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final notificationProvider = StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  return NotificationNotifier(ref.read(notificationServiceProvider));
});

class NotificationNotifier extends StateNotifier<NotificationState> {
  final NotificationService _service;
  Timer? _pollingTimer;

  NotificationNotifier(this._service) : super(NotificationState()) {
    fetchNotifications();
    // Dynamic 3-second polling ensures notifications are 100% realtime
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        fetchNotifications(silent: true);
      }
    });
  }

  Future<void> fetchNotifications({bool silent = false}) async {
    if (!silent) {
      state = state.copyWith(isLoading: true);
    }
    final list = await _service.getNotifications();
    if (mounted) {
      state = state.copyWith(list: list, isLoading: false);
    }
  }

  Future<void> markAllAsRead() async {
    await _service.markAllAsRead();
    await fetchNotifications(silent: true);
  }

  Future<void> markAsRead(int id) async {
    await _service.markAsRead(id);
    await fetchNotifications(silent: true);
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }
}
