import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/custom_header.dart'; // For bottomNavProvider
import '../../../queue/providers/queue_provider.dart'; // For selecting branch
import '../../providers/activity_provider.dart';

class QueueStatusCard extends ConsumerWidget {
  const QueueStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activityState = ref.watch(activityProvider);

    if (activityState.isLoading) {
      return Container(
        height: 160,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: const CircularProgressIndicator(color: Color(0xff1A3628)),
      );
    }

    final model = activityState.model;
    final type = model?.type ?? 'NONE';
    final activity = model?.activity;

    if (type == 'QUEUE' && activity != null) {
      return _buildQueueCard(context, ref, activity);
    } else if (type == 'BOOKING' && activity != null) {
      return _buildBookingCard(context, ref, activity);
    } else if (type == 'ORDER' && activity != null) {
      return _buildOrderCard(context, ref, activity);
    } else {
      return _buildNoneCard(context, ref);
    }
  }

  // 1. ACTIVE QUEUE CARD
  Widget _buildQueueCard(BuildContext context, WidgetRef ref, Map<String, dynamic> activity) {
    final status = activity['status'] ?? 'WAITING';
    final isReady = status == 'READY';
    final queueNumber = activity['queueNumber'] ?? 'A-000';
    final currentServing = activity['currentServing'] ?? 'None';
    final estimatedWait = activity['estimatedWait'] ?? '5 Minutes';
    final seating = activity['seating'] ?? '0% Full';
    final area = activity['area'] ?? 'Indoor';

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xffEAF2EC), // Smooth light green background
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.green.shade200, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0xff1A3628),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.hourglass_bottom, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CURRENT QUEUE STATUS • ${activity['branchName'] ?? 'CafeQ'}',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54, letterSpacing: 0.8),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isReady ? 'Your Table is Ready!' : 'Queue Ticket: $queueNumber',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xff1A3628)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('NOW SERVING', style: TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('#$currentServing', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xff1A3628))),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('ESTIMATED WAIT', style: TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(estimatedWait, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xffA87B6D))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.room_service_outlined, size: 14, color: Colors.black54),
              const SizedBox(width: 4),
              Text('$area Area • $seating', style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _bar(true), // Waiting
              _bar(isReady), // Assigned / Ready
              _bar(false), // Completed
            ],
          ),
        ],
      ),
    );
  }

  // 2. ACTIVE RESERVATION CARD
  Widget _buildBookingCard(BuildContext context, WidgetRef ref, Map<String, dynamic> activity) {
    final tableNumber = activity['tableNumber'] ?? 'Auto';
    final people = activity['people'] ?? 2;
    final status = activity['status'] ?? 'pending';
    final branchName = activity['branchName'] ?? 'CafeQ';

    DateTime bookingDate = DateTime.now();
    try {
      bookingDate = DateTime.parse(activity['date']).toLocal();
    } catch (_) {}
    
    final formattedDate = DateFormat('EEEE, MMM dd • hh:mm a').format(bookingDate);

    Color badgeColor = const Color(0xffFFF2CC);
    Color badgeText = const Color(0xffD6B656);
    if (status == 'confirmed' || status == 'upcoming') {
      badgeColor = const Color(0xffD5E8D4);
      badgeText = const Color(0xff1A3628);
    }

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xffFEF7EB), // Soft amber background
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.amber.shade200, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0xffA87B6D),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.event_seat, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'UPCOMING TABLE BOOKING • $branchName',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54, letterSpacing: 0.8),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Reserved: Meja $tableNumber',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xff1A3628)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('DATE & TIME', style: TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(formattedDate, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xff1A3628))),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: badgeText, letterSpacing: 0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.people_outline, size: 14, color: Colors.black54),
              const SizedBox(width: 4),
              Text('$people Guests • Area ${activity['area'] ?? 'Indoor'}', style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _bar(true), // Pending
              _bar(status == 'confirmed' || status == 'upcoming' || status == 'arrived'), // Confirmed
              _bar(status == 'arrived'), // Seated
            ],
          ),
        ],
      ),
    );
  }

  // 3. LIVE ORDER TRACKING CARD
  Widget _buildOrderCard(BuildContext context, WidgetRef ref, Map<String, dynamic> activity) {
    final orderId = activity['id'] ?? 0;
    final status = activity['status'] ?? 'pending';
    final itemCount = activity['itemCount'] ?? 1;
    final tableNumber = activity['tableNumber'] ?? 'Auto';
    final branchName = activity['branchName'] ?? 'CafeQ';

    String stepTitle = 'Your order is pending';
    Color themeColor = const Color(0xffA87B6D);
    if (status == 'preparing') {
      stepTitle = 'Delicious brews are being prepared!';
      themeColor = const Color(0xff8D5E50);
    } else if (status == 'ready') {
      stepTitle = 'Your order is ready to serve! ☕';
      themeColor = const Color(0xff1A3628);
    }

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xffF9F5F0), // Warm coffee cream background
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xffE6DED5), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: themeColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.local_cafe, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LIVE ORDER TRACKING • $branchName',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54, letterSpacing: 0.8),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stepTitle,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xff1A3628)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('ORDER ID', style: TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('#ORD-$orderId', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xff1A3628))),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('ORDER DETAIL', style: TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('$itemCount Item(s) • Meja $tableNumber', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xffA87B6D))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _bar(true), // Pending (active)
              _bar(status == 'preparing' || status == 'ready'), // Preparing
              _bar(status == 'ready'), // Ready
            ],
          ),
        ],
      ),
    );
  }

  // 4. DEFAULT NONE ACTIVE CARD
  Widget _buildNoneCard(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xff1A3628).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.coffee, color: Color(0xff1A3628)),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WELCOME TO CAFEQ',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black45, letterSpacing: 0.8),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ready for fresh coffee?',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xff1A3628)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Join our waitlist queue, reserve a premium table, or scan a menu to place your quick order instantly.',
            style: TextStyle(color: Colors.black54, fontSize: 13, height: 1.4, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Navigate to Join Queue (Tab 1)
                    ref.read(bottomNavProvider.notifier).state = 1;
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff1A3628),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.group_add, size: 16),
                  label: const Text('Join Queue', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    // Navigate to Booking (Tab 2)
                    ref.read(bottomNavProvider.notifier).state = 2;
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xff1A3628)),
                    foregroundColor: const Color(0xff1A3628),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.calendar_month, size: 16),
                  label: const Text('Book Table', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bar(bool active) {
    return Expanded(
      child: Container(
        height: 6,
        margin: const EdgeInsets.only(right: 6),
        decoration: BoxDecoration(
          color: active ? const Color(0xff1A3628) : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}
