
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'activity_repository.dart';

class ActivitySessionRepository {
  ActivitySessionRepository({
    required this.db,
    required this.client,
  });

  final Database db;
  final SupabaseClient client;

  // ดึง User ID จากบัญชีที่เข้าสู่ระบบจริง
  String get _currentUserId {
    final user = client.auth.currentUser;

    if (user == null) {
      throw StateError('กรุณาเข้าสู่ระบบก่อนใช้งานกิจกรรม');
    }

    return user.id;
  }

  // CREATE
  Future<int> add({
    required String title,
    required String category,
    required String startedAt,
    String? note,
  }) {
    return addActivity(
      db,
      _currentUserId,
      title: title,
      category: category,
      startedAt: startedAt,
      note: note,
    );
  }

  // READ
  Future<List<Map<String, Object?>>> list() {
    return listActivities(db, _currentUserId);
  }

  // UPDATE
  Future<int> update({
    required int id,
    required String title,
    required String category,
    required String startedAt,
    String? note,
  }) {
    return updateActivity(
      db,
      _currentUserId,
      id: id,
      title: title,
      category: category,
      startedAt: startedAt,
      note: note,
    );
  }

  // DELETE
  Future<int> delete(int id) {
    return deleteActivity(db, _currentUserId, id);
  }
}
