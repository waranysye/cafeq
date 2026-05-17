import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/welcome/presentation/welcome_screen.dart';
import '../../features/home/presentation/pages/home_screen.dart';
import '../../features/navigation/presentation/main_navigation.dart';
import '../../features/notifications/presentation/notif_screen.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
import '../../features/queue/presentation/pages/checkconfirm_screen.dart';
import '../../features/table/presentation/pages/table_map_screen.dart';
import '../../features/menu/presentation/pages/payment_screen.dart';
import '../../features/bookings/presentation/pages/booking_screen.dart';
import '../../features/bookings/presentation/pages/booking_success_screen.dart';
import '../../features/queue/presentation/pages/queue_order_status_screen.dart';
import '../../features/profile/presentation/pages/queue_history_screen.dart';
import '../../features/menu/presentation/pages/menu_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',

  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),

    GoRoute(
      path: '/welcome',
      builder: (context, state) => const WelcomeScreen(),
    ),

    GoRoute(
      path: '/login',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const AuthScreen(initialMode: AuthMode.login),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0.3, 0),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeOut),
                  ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    ),

    GoRoute(
      path: '/register',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const AuthScreen(initialMode: AuthMode.register),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0.3, 0),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeOut),
                  ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    ),

    GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),

    GoRoute(path: '/app', builder: (context, state) => const MainNavigation()),

    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationScreen(),
    ),

    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),

    GoRoute(
      path: '/checkconfirm',
      builder: (context, state) => const CheckConfirmScreen(),
    ),

    GoRoute(
      path: '/tablelocation',
      builder: (context, state) => const TableMapScreen(),
    ),

    GoRoute(
      path: '/payment',
      builder: (context, state) => const PaymentScreen(),
    ),

    GoRoute(
      path: '/timefive',
      builder: (context, state) =>
          const Scaffold(body: Center(child: Text('Need 5 Minutes Screen'))),
    ),

    GoRoute(
      path: '/bookings',
      builder: (context, state) => const BookingScreen(),
    ),

    GoRoute(
      path: '/booking-success',
      builder: (context, state) => const BookingSuccessScreen(),
    ),

    GoRoute(
      path: '/queue-order-status',
      builder: (context, state) => const QueueOrderStatusScreen(),
    ),

    GoRoute(
      path: '/queue-history',
      builder: (context, state) {
        final tabStr = state.uri.queryParameters['tab'] ?? '0';
        final initialTab = int.tryParse(tabStr) ?? 0;
        return QueueHistoryScreen(initialTab: initialTab);
      },
    ),
    GoRoute(
      path: '/menu',
      builder: (context, state) => const MenuScreen(),
    ),
  ],
);
