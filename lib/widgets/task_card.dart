import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../utils/constants.dart';
import '../utils/date_helper.dart';
import 'priority_badge.dart';
import 'category_chip.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback? onTap;
  final VoidCallback? onToggleComplete;
  final VoidCallback? onDelete;

  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.onToggleComplete,
    this.onDelete,
  });

  Color get _cardColor {
    if (task.isCompleted) return AppColors.completed;
    if (DateHelper.isOverdue(task.dueDate)) return AppColors.overdue;
    if (DateHelper.isDueSoon(task.dueDate)) return AppColors.upcoming;
    return AppColors.surface;
  }

  Color get _borderColor {
    if (task.isCompleted) return AppColors.completedText.withValues(alpha: 0.3);
    if (DateHelper.isOverdue(task.dueDate)) {
      return AppColors.overdueText.withValues(alpha: 0.4);
    }
    if (DateHelper.isDueSoon(task.dueDate)) {
      return AppColors.upcomingText.withValues(alpha: 0.4);
    }
    return Colors.transparent;
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(task.taskId),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(AppDimens.radiusM),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        return await _confirmDelete(context);
      },
      onDismissed: (_) => onDelete?.call(),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingM,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(AppDimens.radiusM),
            border: Border.all(color: _borderColor, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCheckbox(),
                const SizedBox(width: 12),
                Expanded(child: _buildContent()),
                if (task.isRecurring)
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Icon(
                      Icons.repeat_rounded,
                      size: 14,
                      color: AppColors.textSecondary.withValues(alpha: 0.7),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckbox() {
    return GestureDetector(
      onTap: onToggleComplete,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: task.isCompleted ? AppColors.primary : Colors.transparent,
          border: Border.all(
            color: task.isCompleted
                ? AppColors.primary
                : AppColors.textSecondary.withValues(alpha: 0.5),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: task.isCompleted
            ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
            : null,
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          task.title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: task.isCompleted
                ? AppColors.textSecondary
                : AppColors.textPrimary,
            decoration:
                task.isCompleted ? TextDecoration.lineThrough : null,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (task.description.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(
            task.description,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              Icons.schedule_rounded,
              size: 12,
              color: task.isCompleted
                  ? AppColors.textSecondary
                  : DateHelper.isOverdue(task.dueDate)
                      ? AppColors.overdueText
                      : AppColors.textSecondary,
            ),
            const SizedBox(width: 3),
            Text(
              DateHelper.formatRelative(task.dueDate),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: task.isCompleted
                    ? AppColors.textSecondary
                    : DateHelper.isOverdue(task.dueDate)
                        ? AppColors.overdueText
                        : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 8),
            CategoryChip(category: task.category, small: true),
            const SizedBox(width: 6),
            PriorityBadge(priority: task.priority),
          ],
        ),
      ],
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Task'),
        content: Text('Delete "${task.title}"? This cannot be undone.'),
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
  }
}
