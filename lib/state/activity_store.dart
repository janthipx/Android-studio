
import 'package:flutter/foundation.dart';

// รูปแบบข้อมูลกิจกรรม
class Activity {
  final String id;
  final String title;
  final String date;
  final String detail;
  final String category;

  const Activity({
    required this.id,
    required this.title,
    required this.date,
    required this.detail,
    required this.category,
  });
}

// Store กลางสำหรับจัดการข้อมูลกิจกรรม
class ActivityStore extends ChangeNotifier {
  final List<Activity> _activities = [];

  int _nextId = 1;

  // อ่านข้อมูลได้ แต่แก้ไข List โดยตรงไม่ได้
  List<Activity> get activities =>
      List.unmodifiable(_activities);

  // เพิ่มกิจกรรม
  void add({
    required String title,
    required String date,
    required String detail,
    required String category,
  }) {
    final activity = Activity(
      id: (_nextId++).toString(),
      title: title,
      date: date,
      detail: detail,
      category: category,
    );

    _activities.insert(0, activity);
    notifyListeners();
  }

  // แก้ไขกิจกรรมโดยใช้ id
  void update({
    required String id,
    required String title,
    required String date,
    required String detail,
    required String category,
  }) {
    final index = _activities.indexWhere(
      (activity) => activity.id == id,
    );

    if (index == -1) return;

    _activities[index] = Activity(
      id: id,
      title: title,
      date: date,
      detail: detail,
      category: category,
    );

    notifyListeners();
  }

  // ลบกิจกรรมโดยใช้ id
  void removeById(String id) {
    _activities.removeWhere(
      (activity) => activity.id == id,
    );

    notifyListeners();
  }
}

// ใช้ Store ตัวเดียวร่วมกันทั้งแอป
final ActivityStore activityStore = ActivityStore();

// ฟังก์ชันจำลองการบันทึกข้อมูลจาก Act 1
Future<void> fakeSubmit({required bool fail}) async {
  await Future.delayed(const Duration(seconds: 1));

  if (fail) {
    throw Exception('เกิดข้อผิดพลาดในการบันทึก');
  }
}
