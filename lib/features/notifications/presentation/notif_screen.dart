import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/notification_provider.dart';
import '../../../../shared/models/notification_model.dart';

class NotificationScreen extends ConsumerWidget {
  const NotificationScreen({super.key});

  String _formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else {
      return '${dateTime.day}/${dateTime.month}';
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'queue':
        return Icons.hourglass_bottom;
      case 'booking':
        return Icons.calendar_today;
      case 'order':
        return Icons.coffee;
      case 'voucher':
        return Icons.local_offer_outlined;
      default:
        return Icons.notifications;
    }
  }

  Color _getTypeBgColor(String type) {
    switch (type) {
      case 'queue':
        return const Color(0xff2C4C3B);
      case 'booking':
        return const Color(0xff4E443F);
      case 'order':
        return const Color(0xffFFA88C);
      case 'voucher':
        return const Color(0xffD5E8D4);
      default:
        return const Color(0xffEFEBE7);
    }
  }

  Color _getTypeIconColor(String type) {
    switch (type) {
      case 'voucher':
        return const Color(0xff1A3628);
      default:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifState = ref.watch(notificationProvider);
    final allNotifs = notifState.list;

    final unreadNotifs = allNotifs.where((n) => !n.isRead).toList();
    final readNotifs = allNotifs.where((n) => n.isRead).toList();

    return Scaffold(
      backgroundColor: const Color(0xffFDFBF7),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Color(0xff1A3628)),
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Notifications',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff1A3628),
                      fontFamily: 'serif',
                    ),
                  ),
                  const Spacer(),
                  if (unreadNotifs.isNotEmpty)
                    TextButton(
                      onPressed: () => ref.read(notificationProvider.notifier).markAllAsRead(),
                      child: const Text(
                        'Mark all as read',
                        style: TextStyle(color: Color(0xffA87B6D), fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
              ),
            ),
            
            Expanded(
              child: notifState.isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xff1A3628)))
                  : allNotifs.isEmpty
                      ? _buildEmptyState()
                      : ListView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                          children: [
                            if (unreadNotifs.isNotEmpty) ...[
                              const Text(
                                'NEW',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: unreadNotifs.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final n = unreadNotifs[index];
                                  return InkWell(
                                    onTap: () => ref.read(notificationProvider.notifier).markAsRead(n.id),
                                    borderRadius: BorderRadius.circular(16),
                                    child: _buildNotificationCard(n),
                                  );
                                },
                              ),
                              const SizedBox(height: 32),
                            ],

                            if (readNotifs.isNotEmpty) ...[
                              const Text(
                                'EARLIER',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: const Color(0xffEFEBE7)),
                                ),
                                child: ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: readNotifs.length,
                                  separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xffEFEBE7)),
                                  itemBuilder: (context, index) {
                                    final n = readNotifs[index];
                                    return _buildNotificationListItem(n);
                                  },
                                ),
                              ),
                              const SizedBox(height: 32),
                            ],

                            // Promotional Banner
                            Container(
                              height: 160,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: const Color(0xff1A3628),
                                borderRadius: BorderRadius.circular(20),
                                image: const DecorationImage(
                                  image: AssetImage('assets/images/banner.png'),
                                  fit: BoxFit.cover,
                                  opacity: 0.4,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'SPECIAL EVENT',
                                      style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Artisanal Brewing\nWorkshop',
                                      style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'serif', height: 1.2),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      decoration: const BoxDecoration(
                                        color: Color(0xff0E2419),
                                        borderRadius: BorderRadius.all(Radius.circular(8)),
                                      ),
                                      child: const Text(
                                        'Learn More',
                                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 40),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xffF6F4F0),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_outlined,
                size: 64,
                color: Color(0xffA87B6D),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'All Caught Up!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xff1A3628),
                fontFamily: 'serif',
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'You have no new notifications at the moment. Real-time updates about your queue, bookings, and orders will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(NotificationModel n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xffF6F4F0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: _getTypeBgColor(n.type), shape: BoxShape.circle),
            child: Icon(_getTypeIcon(n.type), color: _getTypeIconColor(n.type), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(n.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87)),
                    Text(_formatRelativeTime(n.createdAt), style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(n.message, style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            margin: const EdgeInsets.only(top: 24),
            width: 8,
            height: 8,
            decoration: const BoxDecoration(color: Color(0xffA87B6D), shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationListItem(NotificationModel n) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: _getTypeBgColor(n.type), shape: BoxShape.circle),
            child: Icon(_getTypeIcon(n.type), color: _getTypeIconColor(n.type), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(n.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87)),
                    Text(_formatRelativeTime(n.createdAt), style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(n.message, style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
