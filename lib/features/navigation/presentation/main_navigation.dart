import 'package:flutter/material.dart';

import '../../home/presentation/pages/home_screen.dart';
import '../../queue/presentation/pages/queue_screen.dart';
import '../../bookings/presentation/pages/booking_screen.dart';
import '../../profile/presentation/pages/profile_screen.dart';

import '../../../../shared/widgets/custom_bottom_navbar.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/custom_header.dart'; // To get bottomNavProvider

class MainNavigation extends ConsumerStatefulWidget {
  const MainNavigation({super.key});

  @override
  ConsumerState<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends ConsumerState<MainNavigation> {
  final pages = const [
    HomeScreen(),
    QueuePage(),
    BookingScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(bottomNavProvider);
    
    return Scaffold(
      body: IndexedStack(index: currentIndex, children: pages),

      bottomNavigationBar: CustomBottomNavbar(
        currentIndex: currentIndex,
        onTap: (index) {
          ref.read(bottomNavProvider.notifier).state = index;
        },
      ),
    );
  }
}
