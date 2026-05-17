import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTextStyles {
  static const logo = TextStyle(
    fontFamily: 'Literata',
    fontSize: 52,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
    letterSpacing: -1.5,
  );

  static const tagline = TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 20,
    fontStyle: FontStyle.italic,
    color: AppColors.textSecondary,
    letterSpacing: 1,
  );

  static const warmingUp = TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 4,
    color: AppColors.primary,
  );

  static const heading = TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.2,
  );

  static const headingMobile = TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.2,
  );

  static const body = TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 16,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  static const bodySmall = TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 14,
    color: AppColors.textSecondary,
  );

  static const footer = TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 12,
    color: AppColors.textSecondary,
  );

  static const cardTitle = TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
}
