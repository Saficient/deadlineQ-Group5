import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF1565C0);
  static const Color primaryDark = Color(0xFF003c8f);
  static const Color primaryLight = Color(0xFF5e92f3);
  static const Color accent = Color(0xFFFFB300);
  static const Color background = Color(0xFFF4F6FA);
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color divider = Color(0xFFE5E7EB);
  static const Color error = Color(0xFFD32F2F);

  static const Color priorityHigh = Color(0xFFD32F2F);
  static const Color priorityMedium = Color(0xFFF57C00);
  static const Color priorityLow = Color(0xFF388E3C);

  static const Color overdue = Color(0xFFFFEBEE);
  static const Color overdueText = Color(0xFFB71C1C);
  static const Color upcoming = Color(0xFFFFF8E1);
  static const Color upcomingText = Color(0xFFE65100);
  static const Color completed = Color(0xFFE8F5E9);
  static const Color completedText = Color(0xFF1B5E20);
}

class AppStrings {
  static const String appName = 'DeadlineQ';
  static const String tagline = 'Smart Deadline Manager';
}

class AppDimens {
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 20.0;
  static const double cardElevation = 2.0;
}

const List<String> kCategories = [
  'Academic',
  'Work',
  'Personal',
  'Islamic / Ibadah',
  'Health',
  'Finance',
  'Other',
];

const List<String> kPriorityLevels = ['High', 'Medium', 'Low'];

const List<String> kRecurrenceTypes = ['daily', 'weekly', 'monthly'];
