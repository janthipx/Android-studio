
import 'package:sqflite/sqflite.dart';

// CREATE: เพิ่มกิจกรรม
Future<int> addActivity(
  Database db,
  String currentUserId, {
  required String title,
  required String category,
  required String startedAt,
  String? note,
}) async {
  return db.insert(
    'activities',
    {
      'user_id': currentUserId,
      'title': title,
      'category': category,
      'started_at': startedAt,
      'note': note,
    },
  );
}

// READ: อ่านเฉพาะกิจกรรมของผู้ใช้ที่เข้าสู่ระบบ
Future<List<Map<String, Object?>>> listActivities(
  Database db,
  String currentUserId,
) async {
  return db.query(
    'activities',
    where: 'user_id = ?',
    whereArgs: [currentUserId],
    orderBy: 'started_at DESC',
  );
}

// UPDATE: แก้ไขเฉพาะกิจกรรมของเจ้าของ
Future<int> updateActivity(
  Database db,
  String currentUserId, {
  required int id,
  required String title,
  required String category,
  required String startedAt,
  String? note,
}) async {
  return db.update(
    'activities',
    {
      'title': title,
      'category': category,
      'started_at': startedAt,
      'note': note,
    },
    where: 'id = ? AND user_id = ?',
    whereArgs: [id, currentUserId],
  );
}

// DELETE: ลบเฉพาะกิจกรรมของเจ้าของ
Future<int> deleteActivity(
  Database db,
  String currentUserId,
  int id,
) async {
  return db.delete(
    'activities',
    where: 'id = ? AND user_id = ?',
    whereArgs: [id, currentUserId],
  );
}
