import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/task_model.dart';
import '../utils/date_helper.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  CollectionReference<Map<String, dynamic>> _tasks(String uid) =>
      _db.collection('users').doc(uid).collection('tasks');

  Stream<List<TaskModel>> watchTasks(String uid) {
    return _tasks(uid)
        .orderBy('dueDate')
        .snapshots()
        .map((snap) => snap.docs.map(TaskModel.fromFirestore).toList());
  }

  Future<List<TaskModel>> fetchTasks(String uid) async {
    final snap = await _tasks(uid).orderBy('dueDate').get();
    return snap.docs.map(TaskModel.fromFirestore).toList();
  }

  Future<TaskModel> createTask(String uid, TaskModel task) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    final newTask = task.copyWith(
      taskId: id,
      userId: uid,
      createdAt: now,
      updatedAt: now,
    );
    await _tasks(uid).doc(id).set(newTask.toFirestore());
    return newTask;
  }

  Future<void> updateTask(String uid, TaskModel task) async {
    await _tasks(uid).doc(task.taskId).update({
      ...task.toFirestore(),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> deleteTask(String uid, String taskId) async {
    await _tasks(uid).doc(taskId).delete();
  }

  Future<void> markComplete(String uid, TaskModel task) async {
    await _tasks(uid).doc(task.taskId).update({
      'isCompleted': true,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });

    if (task.isRecurring && task.recurrenceType != null) {
      final nextDue =
          DateHelper.nextRecurrence(task.dueDate, task.recurrenceType!);
      final now = DateTime.now();
      final nextTask = task.copyWith(
        taskId: const Uuid().v4(),
        dueDate: nextDue,
        isCompleted: false,
        createdAt: now,
        updatedAt: now,
      );
      await _tasks(uid).doc(nextTask.taskId).set(nextTask.toFirestore());
    }
  }

  Future<void> markIncomplete(String uid, String taskId) async {
    await _tasks(uid).doc(taskId).update({
      'isCompleted': false,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<TaskModel?> fetchTask(String uid, String taskId) async {
    final doc = await _tasks(uid).doc(taskId).get();
    if (!doc.exists) return null;
    return TaskModel.fromFirestore(doc);
  }
}
