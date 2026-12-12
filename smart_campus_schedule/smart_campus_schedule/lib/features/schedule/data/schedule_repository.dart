import 'package:hive_flutter/hive_flutter.dart';
import '../models/class_session.dart';

class ScheduleRepository {
  static const String boxName = 'schedule_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ClassSessionAdapter());
    }
    await Hive.openBox<ClassSession>(boxName);
  }

  Box<ClassSession> get box => Hive.box<ClassSession>(boxName);

  Future<void> add(ClassSession s) => box.put(s.id, s);

  Future<void> update(ClassSession s) => box.put(s.id, s);

  Future<void> delete(String id) => box.delete(id);

  List<ClassSession> getAll() {
    final list = box.values.toList();
    const order = [
      'Saturday', 'Sunday', 'Monday', 'Tuesday',
      'Wednesday', 'Thursday', 'Friday'
    ];
    list.sort((a, b) {
      final d = order.indexOf(a.day).compareTo(order.indexOf(b.day));
      return d != 0 ? d : a.time.compareTo(b.time);
    });
    return list;
  }
}
