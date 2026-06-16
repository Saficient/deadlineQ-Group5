import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/task_model.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  static const _channelId = 'deadlineq_channel';
  static const _channelName = 'DeadlineQ Reminders';
  static const _channelDesc = 'Task deadline reminders from DeadlineQ';

  Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings =
        InitializationSettings(android: android, iOS: ios);
    await flutterLocalNotificationsPlugin.initialize(settings);

    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
  }

  void _handleForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    flutterLocalNotificationsPlugin.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  Future<void> scheduleTaskReminders(
    TaskModel task, {
    bool notify24h = true,
    bool notify1h = true,
  }) async {
    await cancelTaskNotifications(task.taskId);

    final now = DateTime.now();

    if (notify24h) {
      final time24h =
          task.dueDate.subtract(const Duration(hours: 24));
      if (time24h.isAfter(now)) {
        await _scheduleNotification(
          id: task.taskId.hashCode,
          title: 'Deadline Tomorrow',
          body: '${task.title} is due in 24 hours!',
          scheduledDate: time24h,
        );
      }
    }

    if (notify1h) {
      final time1h = task.dueDate.subtract(const Duration(hours: 1));
      if (time1h.isAfter(now)) {
        await _scheduleNotification(
          id: task.taskId.hashCode + 1,
          title: 'Deadline in 1 Hour',
          body: '${task.title} is due very soon!',
          scheduledDate: time1h,
        );
      }
    }
  }

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    await flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
          styleInformation: BigTextStyleInformation(body),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  Future<void> cancelTaskNotifications(String taskId) async {
    await flutterLocalNotificationsPlugin.cancel(taskId.hashCode);
    await flutterLocalNotificationsPlugin.cancel(taskId.hashCode + 1);
  }

  Future<void> cancelAll() =>
      flutterLocalNotificationsPlugin.cancelAll();

  Future<String?> get fcmToken => _fcm.getToken();
}
