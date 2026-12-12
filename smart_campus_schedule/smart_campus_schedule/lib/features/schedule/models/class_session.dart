import 'package:hive/hive.dart';

class ClassSession {
  final String id;
  final String courseName;
  final String day;
  final String time;
  final String room;

  const ClassSession({
    required this.id,
    required this.courseName,
    required this.day,
    required this.time,
    required this.room,
  });

  ClassSession copyWith({
    String? courseName,
    String? day,
    String? time,
    String? room,
  }) {
    return ClassSession(
      id: id,
      courseName: courseName ?? this.courseName,
      day: day ?? this.day,
      time: time ?? this.time,
      room: room ?? this.room,
    );
  }
}

class ClassSessionAdapter extends TypeAdapter<ClassSession> {
  @override
  final int typeId = 1;

  @override
  ClassSession read(BinaryReader reader) {
    return ClassSession(
      id: reader.readString(),
      courseName: reader.readString(),
      day: reader.readString(),
      time: reader.readString(),
      room: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, ClassSession obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.courseName)
      ..writeString(obj.day)
      ..writeString(obj.time)
      ..writeString(obj.room);
  }
}
