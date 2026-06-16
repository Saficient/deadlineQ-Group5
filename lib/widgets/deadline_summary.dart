import 'package:flutter/material.dart';
import '../utils/constants.dart';

class DeadlineSummaryCard extends StatelessWidget {
  final int overdueCount;
  final int todayCount;
  final int upcomingCount;
  final int completedCount;

  const DeadlineSummaryCard({
    super.key,
    required this.overdueCount,
    required this.todayCount,
    required this.upcomingCount,
    required this.completedCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimens.paddingM,
        vertical: AppDimens.paddingS,
      ),
      padding: const EdgeInsets.all(AppDimens.paddingM),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimens.radiusL),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.dashboard_rounded,
                  color: Colors.white70, size: 18),
              const SizedBox(width: 6),
              Text(
                'Overview',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _SummaryTile(
                label: 'Overdue',
                count: overdueCount,
                icon: Icons.warning_rounded,
                color: const Color(0xFFFF6B6B),
              ),
              const SizedBox(width: 10),
              _SummaryTile(
                label: 'Today',
                count: todayCount,
                icon: Icons.today_rounded,
                color: const Color(0xFFFFD93D),
              ),
              const SizedBox(width: 10),
              _SummaryTile(
                label: 'Upcoming',
                count: upcomingCount,
                icon: Icons.upcoming_rounded,
                color: const Color(0xFF6BCB77),
              ),
              const SizedBox(width: 10),
              _SummaryTile(
                label: 'Done',
                count: completedCount,
                icon: Icons.check_circle_rounded,
                color: Colors.white70,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;
  final Color color;

  const _SummaryTile({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 5),
            Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.75),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
