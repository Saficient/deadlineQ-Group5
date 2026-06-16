import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../utils/constants.dart';
import '../utils/date_helper.dart';
import '../widgets/priority_badge.dart';
import '../widgets/category_chip.dart';

class TaskDetailScreen extends StatelessWidget {
  final String taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TaskProvider>();
    final auth = context.watch<AuthProvider>();

    final task = tasks.allTasks.firstWhere(
      (t) => t.taskId == taskId,
      orElse: () => TaskModel(
        taskId: '',
        userId: '',
        title: 'Task not found',
        dueDate: DateTime.now(),
        category: 'Other',
        priority: 'Low',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    if (task.taskId.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            onPressed: () => context.pop(),
          ),
        ),
        body: const Center(child: Text('Task not found')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Task Details',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            onPressed: () => context.push('/tasks/edit/${task.taskId}'),
            tooltip: 'Edit',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded,
                color: AppColors.error),
            onPressed: () =>
                _confirmDelete(context, auth.user!.userId, task),
            tooltip: 'Delete',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusBanner(task),
            const SizedBox(height: 16),
            _buildMainCard(task),
            const SizedBox(height: 16),
            _buildDetailCard(task),
            const SizedBox(height: 16),
            if (task.description.isNotEmpty) _buildDescriptionCard(task),
            const SizedBox(height: 16),
            _buildActionButton(context, auth.user!.userId, task),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBanner(TaskModel task) {
    Color bg;
    Color fg;
    String text;
    IconData icon;

    if (task.isCompleted) {
      bg = AppColors.completed;
      fg = AppColors.completedText;
      text = 'Completed';
      icon = Icons.check_circle_rounded;
    } else if (DateHelper.isOverdue(task.dueDate)) {
      bg = AppColors.overdue;
      fg = AppColors.overdueText;
      text = DateHelper.formatRelative(task.dueDate);
      icon = Icons.warning_rounded;
    } else if (DateHelper.isDueSoon(task.dueDate)) {
      bg = AppColors.upcoming;
      fg = AppColors.upcomingText;
      text = DateHelper.formatRelative(task.dueDate);
      icon = Icons.timer_outlined;
    } else {
      bg = AppColors.primary.withValues(alpha: 0.08);
      fg = AppColors.primary;
      text = DateHelper.formatRelative(task.dueDate);
      icon = Icons.schedule_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppDimens.radiusM),
      ),
      child: Row(
        children: [
          Icon(icon, color: fg, size: 18),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainCard(TaskModel task) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.paddingM),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: task.isCompleted
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                    decoration: task.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
              ),
              if (task.isRecurring)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Tooltip(
                    message: 'Recurring: ${task.recurrenceType}',
                    child: const Icon(Icons.repeat_rounded,
                        color: AppColors.primary, size: 20),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              PriorityBadge(priority: task.priority),
              CategoryChip(category: task.category),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard(TaskModel task) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.paddingM),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _DetailRow(
            icon: Icons.event_rounded,
            label: 'Due Date',
            value: DateHelper.formatFull(task.dueDate),
          ),
          const Divider(height: 20),
          _DetailRow(
            icon: Icons.repeat_rounded,
            label: 'Recurring',
            value: task.isRecurring
                ? (task.recurrenceType ?? 'Yes')
                : 'No',
          ),
          const Divider(height: 20),
          _DetailRow(
            icon: Icons.access_time_rounded,
            label: 'Created',
            value: DateHelper.formatShort(task.createdAt),
          ),
          const Divider(height: 20),
          _DetailRow(
            icon: Icons.update_rounded,
            label: 'Last updated',
            value: DateHelper.formatShort(task.updatedAt),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(TaskModel task) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.paddingM),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Notes',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            task.description,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textPrimary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
      BuildContext context, String uid, TaskModel task) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: () {
          context.read<TaskProvider>().toggleComplete(uid, task);
          context.pop();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor:
              task.isCompleted ? AppColors.textSecondary : AppColors.priorityLow,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusM),
          ),
          elevation: 0,
        ),
        icon: Icon(
          task.isCompleted
              ? Icons.radio_button_unchecked_rounded
              : Icons.check_circle_rounded,
        ),
        label: Text(
          task.isCompleted ? 'Mark as Pending' : 'Mark as Complete',
          style:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, String uid, TaskModel task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Task'),
        content: Text(
          'Are you sure you want to delete "${task.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style:
                TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      await context.read<TaskProvider>().deleteTask(uid, task);
      if (context.mounted) context.pop();
    }
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
