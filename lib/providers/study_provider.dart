import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';
import '../services/notification_service.dart';

class StudyProvider extends ChangeNotifier {
  late Box<Task> _tasksBox;

  StudyProvider() {
    _tasksBox = Hive.box<Task>('tasks');
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    try {
      await notificationService.initialize();
    } catch (_) {}
  }

  List<Task> get tasks => _tasksBox.values.toList();

  double get progress => tasks.isEmpty ? 0.0 : tasks.where((t) => t.isDone).length / tasks.length;

  Future<void> addTask(Task task) async {
    final int key = await _tasksBox.add(task);
    await _scheduleNotificationIfNeeded(task, key);
    notifyListeners();
  }

  Future<void> toggleTaskAt(int index) async {
    final task = _tasksBox.getAt(index);
    if (task == null) return;
    task.isDone = !task.isDone;
    await _tasksBox.putAt(index, task);
    notifyListeners();
  }

  Future<void> _scheduleNotificationIfNeeded(Task task, int id) async {
    if (kIsWeb) return;
    if (task.dueDate == null) return;
    final scheduledDate = task.dueDate!;
    if (scheduledDate.isBefore(DateTime.now())) return;

    try {
      await notificationService.schedule(id, 'Study Reminder', '${task.subject} — ${task.description}', scheduledDate);
    } catch (_) {}
  }

  Future<void> removeTaskAt(int index) async {
    final task = _tasksBox.getAt(index);
    if (task == null) return;
    final key = _tasksBox.keyAt(index) as int?;
    if (key != null) {
      try {
        await notificationService.cancel(key);
      } catch (_) {}
    }
    await _tasksBox.deleteAt(index);
    notifyListeners();
  }
}
