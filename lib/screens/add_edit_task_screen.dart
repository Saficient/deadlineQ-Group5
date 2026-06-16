import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../utils/constants.dart';
import '../utils/date_helper.dart';
import '../utils/validators.dart';
import '../widgets/priority_badge.dart';
import '../widgets/category_chip.dart';

class AddEditTaskScreen extends StatefulWidget {
  final TaskModel? existingTask;
  final String? editTaskId;

  const AddEditTaskScreen({super.key, this.existingTask, this.editTaskId});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  late DateTime _dueDate;
  late String _category;
  late String _priority;
  late bool _isRecurring;
  String? _recurrenceType;

  bool get _isEdit => widget.existingTask != null || widget.editTaskId != null;

  @override
  void initState() {
    super.initState();
    TaskModel? task = widget.existingTask;
    if (task == null && widget.editTaskId != null) {
      try {
        task = context.read<TaskProvider>().allTasks.firstWhere(
              (t) => t.taskId == widget.editTaskId,
            );
      } catch (_) {}
    }
    _titleCtrl.text = task?.title ?? '';
    _descCtrl.text = task?.description ?? '';
    _dueDate = task?.dueDate ??
        DateTime.now().add(const Duration(hours: 1)).copyWith(second: 0, microsecond: 0);
    _category = task?.category ?? kCategories.first;
    _priority = task?.priority ?? 'Medium';
    _isRecurring = task?.isRecurring ?? false;
    _recurrenceType = task?.recurrenceType ?? kRecurrenceTypes.first;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _dueDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _dueDate.hour,
          _dueDate.minute,
        );
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueDate),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _dueDate = DateTime(
          _dueDate.year,
          _dueDate.month,
          _dueDate.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final auth = context.read<AuthProvider>();
    final taskProv = context.read<TaskProvider>();
    final uid = auth.user!.userId;

    final now = DateTime.now();
    final task = TaskModel(
      taskId: widget.existingTask?.taskId ?? '',
      userId: uid,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      dueDate: _dueDate,
      category: _category,
      priority: _priority,
      isRecurring: _isRecurring,
      recurrenceType: _isRecurring ? _recurrenceType : null,
      isCompleted: widget.existingTask?.isCompleted ?? false,
      createdAt: widget.existingTask?.createdAt ?? now,
      updatedAt: now,
    );

    bool success;
    if (_isEdit) {
      success = await taskProv.updateTask(
        uid,
        task,
        notify24h: auth.user?.notifyBefore24h ?? true,
        notify1h: auth.user?.notifyBefore1h ?? true,
      );
    } else {
      success = await taskProv.addTask(
        uid,
        task,
        notify24h: auth.user?.notifyBefore24h ?? true,
        notify1h: auth.user?.notifyBefore1h ?? true,
      );
    }

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEdit ? 'Task updated!' : 'Task added!'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.priorityLow,
        ),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(taskProv.errorMessage ?? 'Something went wrong'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<TaskProvider>().isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          _isEdit ? 'Edit Task' : 'New Deadline',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: isLoading ? null : _save,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : Text(_isEdit ? 'Update' : 'Save'),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppDimens.paddingM),
          children: [
            _buildCard(children: [
              TextFormField(
                controller: _titleCtrl,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w600),
                decoration: const InputDecoration(
                  hintText: 'Task title *',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                validator: Validators.taskTitle,
              ),
              const Divider(height: 20),
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Description (optional)',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ]),
            const SizedBox(height: 16),
            _buildCard(children: [
              _buildSectionTitle('Due Date & Time'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _DateTimeButton(
                      icon: Icons.calendar_today_rounded,
                      label: DateHelper.formatShort(_dueDate),
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DateTimeButton(
                      icon: Icons.access_time_rounded,
                      label: DateHelper.formatTime(_dueDate),
                      onTap: _pickTime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  DateHelper.formatFull(_dueDate),
                  style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500),
                ),
              ),
            ]),
            const SizedBox(height: 16),
            _buildCard(children: [
              _buildSectionTitle('Category'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: kCategories
                    .map((cat) => GestureDetector(
                          onTap: () => setState(() => _category = cat),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: _category == cat
                                    ? AppColors.primary
                                    : Colors.transparent,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: CategoryChip(category: cat),
                          ),
                        ))
                    .toList(),
              ),
            ]),
            const SizedBox(height: 16),
            _buildCard(children: [
              _buildSectionTitle('Priority'),
              const SizedBox(height: 12),
              Row(
                children: kPriorityLevels.map((p) {
                  final selected = _priority == p;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _priority = p),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary.withValues(alpha: 0.1)
                              : Colors.grey.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Center(child: PriorityBadge(priority: p)),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ]),
            const SizedBox(height: 16),
            _buildCard(children: [
              Row(
                children: [
                  const Icon(Icons.repeat_rounded,
                      size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  _buildSectionTitle('Recurring Deadline'),
                  const Spacer(),
                  Switch(
                    value: _isRecurring,
                    activeThumbColor: AppColors.primary,
                    activeTrackColor: AppColors.primaryLight,
                    onChanged: (v) => setState(() => _isRecurring = v),
                  ),
                ],
              ),
              if (_isRecurring) ...[
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _recurrenceType,
                  decoration: InputDecoration(
                    labelText: 'Repeat every',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                  ),
                  items: kRecurrenceTypes
                      .map((r) => DropdownMenuItem(
                            value: r,
                            child: Text(
                              r[0].toUpperCase() + r.substring(1),
                            ),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _recurrenceType = v),
                ),
              ],
            ]),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({required List<Widget> children}) {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _DateTimeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DateTimeButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
