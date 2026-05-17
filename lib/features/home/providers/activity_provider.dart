import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ActivityModel {
  final String type; // QUEUE, BOOKING, ORDER, NONE
  final Map<String, dynamic>? activity;

  ActivityModel({required this.type, this.activity});

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      type: json['type'] ?? 'NONE',
      activity: json['activity'] as Map<String, dynamic>?,
    );
  }
}

class ActivityState {
  final ActivityModel? model;
  final bool isLoading;

  ActivityState({this.model, this.isLoading = true});

  ActivityState copyWith({
    ActivityModel? Function()? model,
    bool? isLoading,
  }) {
    return ActivityState(
      model: model != null ? model() : this.model,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final activityProvider = StateNotifierProvider<ActivityNotifier, ActivityState>((ref) {
  return ActivityNotifier();
});

class ActivityNotifier extends StateNotifier<ActivityState> {
  Timer? _pollingTimer;
  final String _baseUrl = 'http://10.0.2.2:3000/api/home/current-activity';

  ActivityNotifier() : super(ActivityState()) {
    fetchActivity();
    // Periodically poll every 3 seconds to keep widget connected to admin changes in real-time
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        fetchActivity();
      }
    });
  }

  Future<void> fetchActivity() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId') ?? '1';
      final response = await http.get(Uri.parse('$_baseUrl?userId=$userId'));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success'] == true && json['data'] != null) {
          final model = ActivityModel.fromJson(json['data']);
          if (mounted) {
            state = ActivityState(model: model, isLoading: false);
          }
          return;
        }
      }
      
      if (mounted) {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      debugPrint('Failed to fetch user current activity: $e');
      if (mounted) {
        state = state.copyWith(isLoading: false);
      }
    }
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }
}
