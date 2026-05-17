import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../features/notifications/providers/notification_provider.dart';

class CustomHeader extends ConsumerWidget {
  final String userName;

  const CustomHeader({super.key, required this.userName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifState = ref.watch(notificationProvider);
    final unreadCount = notifState.list.where((n) => !n.isRead).length;

    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.coffee, color: AppColors.primary),
        ),

        const SizedBox(width: 12),

        Text('CafeQ', style: AppTextStyles.logo),

        const Spacer(),

        Stack(
          children: [
            IconButton(
              onPressed: () {
                context.push('/notifications');
              },
              icon: const Icon(Icons.notifications_none),
            ),
            if (unreadCount > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: const Color(0xffA87B6D),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                ),
              ),
          ],
        ),

        GestureDetector(
          onTap: () {
            final currentPath = GoRouter.of(context).routerDelegate.currentConfiguration.fullPath;
            if (currentPath != '/app') {
              context.go('/app');
            }
            ref.read(bottomNavProvider.notifier).state = 3;
          },
          child: const CircleAvatar(
            radius: 22,
            backgroundImage: AssetImage('assets/images/profile.png'),
          ),
        ),
      ],
    );
  }
}

final bottomNavProvider = StateProvider<int>((ref) => 0);
