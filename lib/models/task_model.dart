import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String taskId;
  final String userId;
  final String title;
  final String description;
  final DateTime dueDate;
  final String category;
  final String priority;
  final bool isRecurring;
  final String? recurrenceType;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  TaskModel({
    required this.taskId,
    required this.userId,
    required this.title,
    this.description = '',
    required this.dueDate,
    required this.category,
    required this.priority,
    this.isRecurring = false,
    this.recurrenceType,
    this.isCompleted = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TaskModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TaskModel(
      taskId: doc.id,
      userId: data['userId'] as String? ?? '',
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      dueDate: (data['dueDate'] as Timestamp).toDate(),
      category: data['category'] as String? ?? 'Other',
      priority: data['priority'] as String? ?? 'Medium',
      isRecurring: data['isRecurring'] as bool? ?? false,
      recurrenceType: data['recurrenceType'] as String?,
      isCompleted: data['isCompleted'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'userId': userId,
        'title': title,
        'description': description,
        'dueDate': Timestamp.fromDate(dueDate),
        'category': category,
        'priority': priority,
        'isRecurring': isRecurring,
        'recurrenceType': recurrenceType,
        'isCompleted': isCompleted,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  TaskModel copyWith({
    String? taskId,
    String? userId,
    String? title,
    String? description,
    DateTime? dueDate,
    String? category,
    String? priority,
    bool? isRecurring,
    String? recurrenceType,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaskModel(
      taskId: taskId ?? this.taskId,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      isRecurring: isRecurring ?? this.isRecurring,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  int get prioritySortOrder {
    switch (priority) {
      case 'High':
        return 0;
      case 'Medium':
        return 1;
      default:
        return 2;
    }
  }
}
