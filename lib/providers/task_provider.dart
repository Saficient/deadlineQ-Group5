import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/task_model.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';

enum TaskFilter { all, pending, completed, overdue, today }

class TaskProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final NotificationService _notificationService = NotificationService();

  List<TaskModel> _tasks = [];
  TaskFilter _filter = TaskFilter.all;
  String _searchQuery = '';
  String? _categoryFilter;
  String? _priorityFilter;
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription<List<TaskModel>>? _taskSubscription;

  List<TaskModel> get tasks => _applyFilters();
  List<TaskModel> get allTasks => _tasks;
  TaskFilter get filter => _filter;
  String get searchQuery => _searchQuery;
  String? get categoryFilter => _categoryFilter;
  String? get priorityFilter => _priorityFilter;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<TaskModel> get todayTasks => _tasks.where((t) {
        final now = DateTime.now();
        return !t.isCompleted &&
            t.dueDate.year == now.year &&
            t.dueDate.month == now.month &&
            t.dueDate.day == now.day;
      }).toList();

  List<TaskModel> get overdueTasks => _tasks
      .where((t) => !t.isCompleted && t.dueDate.isBefore(DateTime.now()))
      .toList();

  List<TaskModel> get upcomingTasks {
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 7));
    return _tasks
        .where((t) =>
            !t.isCompleted &&
            t.dueDate.isAfter(now) &&
            t.dueDate.isBefore(tomorrow))
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  }

  List<TaskModel> get completedTasks =>
      _tasks.where((t) => t.isCompleted).toList();

  void startListening(String uid) {
    _taskSubscription?.cancel();
    _isLoading = true;
    notifyListeners();

    _taskSubscription =
        _firestoreService.watchTasks(uid).listen((tasks) {
      _tasks = tasks;
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      _errorMessage = 'Failed to load tasks.';
      _isLoading = false;
      notifyListeners();
    });
  }

  void stopListening() {
    _taskSubscription?.cancel();
    _tasks = [];
    notifyListeners();
  }

  Future<bool> addTask(
    String uid,
    TaskModel task, {
    bool notify24h = true,
    bool notify1h = true,
  }) async {
    try {
      final created =
          await _firestoreService.createTask(uid, task);
      await _notificationService.scheduleTaskReminders(
        created,
        notify24h: notify24h,
        notify1h: notify1h,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add task.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTask(
    String uid,
    TaskModel task, {
    bool notify24h = true,
    bool notify1h = true,
  }) async {
    try {
      await _firestoreService.updateTask(uid, task);
      await _notificationService.scheduleTaskReminders(
        task,
        notify24h: notify24h,
        notify1h: notify1h,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update task.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTask(String uid, TaskModel task) async {
    try {
      await _firestoreService.deleteTask(uid, task.taskId);
      await _notificationService.cancelTaskNotifications(task.taskId);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete task.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleComplete(String uid, TaskModel task) async {
    try {
      if (task.isCompleted) {
        await _firestoreService.markIncomplete(uid, task.taskId);
      } else {
        await _firestoreService.markComplete(uid, task);
        await _notificationService.cancelTaskNotifications(task.taskId);
      }
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update task.';
      notifyListeners();
      return false;
    }
  }

  void setFilter(TaskFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(String? category) {
    _categoryFilter = category;
    notifyListeners();
  }

  void setPriorityFilter(String? priority) {
    _priorityFilter = priority;
    notifyListeners();
  }

  void clearFilters() {
    _filter = TaskFilter.all;
    _searchQuery = '';
    _categoryFilter = null;
    _priorityFilter = null;
    notifyListeners();
  }

  List<TaskModel> _applyFilters() {
    var result = List<TaskModel>.from(_tasks);
    final now = DateTime.now();

    switch (_filter) {
      case TaskFilter.pending:
        result = result.where((t) => !t.isCompleted).toList();
        break;
      case TaskFilter.completed:
        result = result.where((t) => t.isCompleted).toList();
        break;
      case TaskFilter.overdue:
        result = result
            .where((t) => !t.isCompleted && t.dueDate.isBefore(now))
            .toList();
        break;
      case TaskFilter.today:
        result = result
            .where((t) =>
                !t.isCompleted &&
                t.dueDate.year == now.year &&
                t.dueDate.month == now.month &&
                t.dueDate.day == now.day)
            .toList();
        break;
      case TaskFilter.all:
        break;
    }

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where((t) =>
              t.title.toLowerCase().contains(q) ||
              t.description.toLowerCase().contains(q))
          .toList();
    }

    if (_categoryFilter != null) {
      result = result.where((t) => t.category == _categoryFilter).toList();
    }

    if (_priorityFilter != null) {
      result = result.where((t) => t.priority == _priorityFilter).toList();
    }

    result.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      final priorityCompare =
          a.prioritySortOrder.compareTo(b.prioritySortOrder);
      if (priorityCompare != 0) return priorityCompare;
      return a.dueDate.compareTo(b.dueDate);
    });

    return result;
  }

  void clearError() {
    _errorMessage = null;
  }

  @override
  void dispose() {
    _taskSubscription?.cancel();
    super.dispose();
  }
}
