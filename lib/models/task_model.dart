import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  String subject;

  @HiveField(1)
  String topic;

  @HiveField(2)
  String description;

  @HiveField(3)
  bool isDone;

  @HiveField(4)
  DateTime? dueDate;

  Task({
    required this.subject,
    required this.topic,
    required this.description,
    this.isDone = false,
    this.dueDate,
  });
}
