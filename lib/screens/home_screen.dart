import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../utils/constants.dart';
import '../widgets/deadline_summary.dart';
import '../widgets/task_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final tasks = context.watch<TaskProvider>();
    final user = auth.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {},
          child: CustomScrollView(
            slivers: [
              _buildAppBar(context, user?.displayName ?? ''),
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    DeadlineSummaryCard(
                      overdueCount: tasks.overdueTasks.length,
                      todayCount: tasks.todayTasks.length,
                      upcomingCount: tasks.upcomingTasks.length,
                      completedCount: tasks.completedTasks.length,
                    ),
                    const SizedBox(height: 20),
                    if (tasks.overdueTasks.isNotEmpty)
                      _buildSection(
                        context: context,
                        title: 'Overdue',
                        icon: Icons.warning_rounded,
                        iconColor: AppColors.priorityHigh,
                        children: tasks.overdueTasks
                            .take(3)
                            .map((t) => TaskCard(
                                  task: t,
                                  onTap: () =>
                                      context.push('/tasks/${t.taskId}'),
                                  onToggleComplete: () => context
                                      .read<TaskProvider>()
                                      .toggleComplete(
                                          auth.user!.userId, t),
                                  onDelete: () => context
                                      .read<TaskProvider>()
                                      .deleteTask(auth.user!.userId, t),
                                ))
                            .toList(),
                        seeAllFilter: 'overdue',
                      ),
                    if (tasks.todayTasks.isNotEmpty)
                      _buildSection(
                        context: context,
                        title: 'Due Today',
                        icon: Icons.today_rounded,
                        iconColor: AppColors.accent,
                        children: tasks.todayTasks
                            .map((t) => TaskCard(
                                  task: t,
                                  onTap: () =>
                                      context.push('/tasks/${t.taskId}'),
                                  onToggleComplete: () => context
                                      .read<TaskProvider>()
                                      .toggleComplete(
                                          auth.user!.userId, t),
                                  onDelete: () => context
                                      .read<TaskProvider>()
                                      .deleteTask(auth.user!.userId, t),
                                ))
                            .toList(),
                        seeAllFilter: 'today',
                      ),
                    if (tasks.upcomingTasks.isNotEmpty)
                      _buildSection(
                        context: context,
                        title: 'Upcoming (7 days)',
                        icon: Icons.upcoming_rounded,
                        iconColor: AppColors.priorityLow,
                        children: tasks.upcomingTasks
                            .take(5)
                            .map((t) => TaskCard(
                                  task: t,
                                  onTap: () =>
                                      context.push('/tasks/${t.taskId}'),
                                  onToggleComplete: () => context
                                      .read<TaskProvider>()
                                      .toggleComplete(
                                          auth.user!.userId, t),
                                  onDelete: () => context
                                      .read<TaskProvider>()
                                      .deleteTask(auth.user!.userId, t),
                                ))
                            .toList(),
                        seeAllFilter: null,
                      ),
                    if (tasks.overdueTasks.isEmpty &&
                        tasks.todayTasks.isEmpty &&
                        tasks.upcomingTasks.isEmpty)
                      _buildEmptyState(),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/tasks/add'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Deadline',
            style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  SliverAppBar _buildAppBar(BuildContext context, String name) {
    return SliverAppBar(
      floating: true,
      backgroundColor: AppColors.background,
      elevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _greeting(),
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.normal,
            ),
          ),
          Text(
            name.isNotEmpty ? name : 'Student',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.list_alt_rounded, color: AppColors.textPrimary),
          onPressed: () => context.push('/tasks'),
          tooltip: 'All Tasks',
        ),
        IconButton(
          icon: const Icon(Icons.person_outline_rounded,
              color: AppColors.textPrimary),
          onPressed: () => context.push('/profile'),
          tooltip: 'Profile',
        ),
      ],
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<Widget> children,
    String? seeAllFilter,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppDimens.paddingM, 0, AppDimens.paddingM, 8),
          child: Row(
            children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              if (seeAllFilter != null)
                TextButton(
                  onPressed: () => context.push('/tasks'),
                  child: const Text('See all',
                      style: TextStyle(
                          color: AppColors.primary, fontSize: 13)),
                ),
            ],
          ),
        ),
        ...children,
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.check_circle_outline_rounded,
                size: 72, color: AppColors.priorityLow.withValues(alpha: 0.7)),
            const SizedBox(height: 16),
            const Text(
              'All caught up!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'No pending deadlines. Tap the button below to add one.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }
}
