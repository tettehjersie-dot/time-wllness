import 'package:hive/hive.dart';

class FocusSession extends HiveObject {
  DateTime completedAt;
  int durationSeconds;

  FocusSession({
    required this.completedAt,
    required this.durationSeconds,
  });
}

class FocusSessionAdapter extends TypeAdapter<FocusSession> {
  @override
  final int typeId = 1;

  @override
  FocusSession read(BinaryReader reader) {
    return FocusSession(
      completedAt: reader.read(),
      durationSeconds: reader.read(),
    );
  }

  @override
  void write(BinaryWriter writer, FocusSession obj) {
    writer.write(obj.completedAt);
    writer.write(obj.durationSeconds);
  }
}
