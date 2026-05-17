import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: SingleChildScrollView(
        child: Column(
          children: [
            /// HERO IMAGE
            Stack(
              children: [
                SizedBox(
                  height: 520,
                  width: double.infinity,
                  child: Image.asset(
                    'assets/images/welcome_bg.jpg',
                    fit: BoxFit.cover,
                  ),
                ),

                /// Gradient Overlay
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, AppColors.background],
                        stops: [0.55, 1],
                      ),
                    ),
                  ),
                ),

                /// TOP BRAND
                Positioned(
                  top: 60,
                  left: 24,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.coffee,
                        color: AppColors.primary,
                        size: 30,
                      ),

                      const SizedBox(width: 8),

                      Text('CafeQ', style: AppTextStyles.logo),
                    ],
                  ),
                ),

                /// HERO CONTENT
                Positioned(
                  bottom: 40,
                  left: 24,
                  right: 24,
                  child: Column(
                    children: [
                      Text(
                        'Your Table Awaits',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.heading,
                      ),

                      const SizedBox(height: 16),

                      Text(
                        'Immerse yourself in the quiet comfort of our artisanal coffee experience. Skip the line, find your corner, and savor every sip.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            /// BUTTONS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton(
                      onPressed: () {
                        context.go('/register');
                      },

                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),

                      child: const Text(
                        'Get Started',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account?',
                        style: AppTextStyles.bodySmall,
                      ),

                      TextButton(
                        onPressed: () {
                          context.go('/login');
                        },

                        child: const Text(
                          'Log In',
                          style: TextStyle(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            /// FEATURES
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: const [
                  FeatureCard(
                    icon: Icons.timer_outlined,
                    title: 'Live Queue',
                    description:
                        'Real-time updates so you never wait longer than necessary.',
                  ),

                  SizedBox(height: 20),

                  FeatureCard(
                    icon: Icons.event_seat_outlined,
                    title: 'Easy Booking',
                    description:
                        'Reserve your favorite spot with just two taps.',
                  ),

                  SizedBox(height: 20),

                  FeatureCard(
                    icon: Icons.loyalty_outlined,
                    title: 'Perks',
                    description:
                        'Exclusive rewards for our community of coffee lovers.',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 60),

            /// FOOTER
            Column(
              children: [
                Container(width: 70, height: 2, color: Colors.grey.shade300),

                const SizedBox(height: 18),

                Text(
                  '© 2024 CafeQ Digital Hospitality',
                  style: AppTextStyles.footer,
                ),
              ],
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
      ),

      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha((0.08 * 255).round()),
            ),

            child: Icon(icon, color: AppColors.primary),
          ),

          const SizedBox(height: 20),

          Text(title, style: AppTextStyles.cardTitle),

          const SizedBox(height: 10),

          Text(
            description,
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),
        ],
      ),
    );
  }
}
