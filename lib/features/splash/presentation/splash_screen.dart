import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    Timer(const Duration(seconds: 4), () {
      if (mounted) {
        context.go('/welcome');
      }
    });
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final loaderSize = size.width * 0.14;
    final topGradientHeight = size.height * 0.18;
    final bottomGradientHeight = size.height * 0.22;
    final bottomSpacing = size.height * 0.09;

    return Scaffold(
      body: Stack(
        children: [
          /// Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/splash_bg.png',
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),

          /// Soft Overlay
          Positioned.fill(
            child: Container(
              color: AppColors.background.withAlpha((0.72 * 255).round()),
            ),
          ),

          /// Top Gradient
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: topGradientHeight,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xCCFDF9F4), Colors.transparent],
                ),
              ),
            ),
          ),

          /// Bottom Gradient
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: bottomGradientHeight,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Color(0xFFFDF9F4), Colors.transparent],
                ),
              ),
            ),
          ),

          /// Main Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox.expand(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(),

                    /// Brand
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('CafeQ', style: AppTextStyles.logo),

                        const SizedBox(height: 8),

                        Text(
                          'Digital Hospitality',
                          style: AppTextStyles.tagline,
                        ),
                      ],
                    ),

                    /// Loader
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RotationTransition(
                          turns: _rotationController,
                          child: Container(
                            width: loaderSize.clamp(56.0, 80.0),
                            height: loaderSize.clamp(56.0, 80.0),
                            decoration: BoxDecoration(
                              color: AppColors.background.withAlpha(
                                (0.08 * 255).round(),
                              ),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primary.withAlpha(
                                  (0.12 * 255).round(),
                                ),
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              Icons.coffee_maker_outlined,
                              color: AppColors.primary,
                              size: loaderSize * 0.45,
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        Text('WARMING UP', style: AppTextStyles.warmingUp),

                        const SizedBox(height: 10),

                        Container(
                          width: size.width * 0.12,
                          height: 1,
                          color: AppColors.primary.withAlpha(
                            (0.3 * 255).round(),
                          ),
                        ),

                        SizedBox(height: bottomSpacing * 0.4),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
