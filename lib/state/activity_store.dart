import 'package:flutter/foundation.dart';

class Activity {
  final String id;
  final String title;
  final String date;
  final String detail;

  const Activity({
    required this.id,
    required this.title,
    required this.date,
    required this.detail,
  });
}

class ActivityStore extends ChangeNotifier {
  final List<Activity> _activities = [];

  List<Activity> get activities => List.unmodifiable(_activities);

  void add(Activity activity) {
    _activities.add(activity);
    notifyListeners();
  }

  void updateById(String id, String newTitle) {
    final index = _activities.indexWhere((activity) => activity.id == id);

    if (index == -1) return;

    final oldActivity = _activities[index];

    _activities[index] = Activity(
      id: oldActivity.id,
      title: newTitle,
      date: oldActivity.date,
      detail: oldActivity.detail,
    );

    notifyListeners();
  }

  void removeById(String id) {
    _activities.removeWhere((activity) => activity.id == id);

    notifyListeners();
  }
}

Future<void> fakeSubmit({required bool fail}) async {
  await Future.delayed(const Duration(seconds: 1));

  if (fail) {
    throw Exception('เกิดข้อผิดพลาดในการส่งข้อมูล');
  }
}