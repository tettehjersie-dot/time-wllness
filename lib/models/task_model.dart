import 'package:hive/hive.dart';

class Task extends HiveObject {
  String id;
  String title;
  String description;
  DateTime startTime;
  DateTime endTime;
  bool isCompleted;
  String category;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    required this.startTime,
    required this.endTime,
    this.isCompleted = false,
    this.category = 'General',
  });
}

class TaskAdapter extends TypeAdapter<Task> {
  @override
  final int typeId = 0;

  @override
  Task read(BinaryReader reader) {
    return Task(
      id: reader.read(),
      title: reader.read(),
      description: reader.read(),
      startTime: reader.read(),
      endTime: reader.read(),
      isCompleted: reader.read(),
      category: reader.read(),
    );
  }

  @override
  void write(BinaryWriter writer, Task obj) {
    writer.write(obj.id);
    writer.write(obj.title);
    writer.write(obj.description);
    writer.write(obj.startTime);
    writer.write(obj.endTime);
    writer.write(obj.isCompleted);
    writer.write(obj.category);
  }
}
