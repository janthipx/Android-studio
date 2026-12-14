
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../lib/data/activity_repository.dart';

void main() {
  late Database db;

  const userA = 'user-A';
  const userB = 'user-B';

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
    );

    await db.execute('''
      CREATE TABLE activities (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        started_at TEXT NOT NULL,
        note TEXT
      )
    ''');

    // ข้อมูลสมมติของ A
    await addActivity(
      db,
      userA,
      title: 'เดินออกกำลังกาย',
      category: 'สุขภาพ',
      startedAt: '2026-12-14T08:00:00',
    );

    await addActivity(
      db,
      userA,
      title: 'อ่านหนังสือ',
      category: 'การเรียน',
      startedAt: '2026-12-14T10:00:00',
    );

    // ข้อมูลสมมติของ B
    await addActivity(
      db,
      userB,
      title: 'ทำการบ้าน',
      category: 'การเรียน',
      startedAt: '2026-12-14T13:00:00',
    );

    await addActivity(
      db,
      userB,
      title: 'ทำความสะอาดห้อง',
      category: 'งานบ้าน',
      startedAt: '2026-12-14T15:00:00',
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('A อ่านได้เฉพาะกิจกรรมของ A', () async {
    final result = await listActivities(db, userA);

    expect(result.length, 2);
    expect(
      result.every((item) => item['user_id'] == userA),
      isTrue,
    );
  });

  test('B อ่านได้เฉพาะกิจกรรมของ B', () async {
    final result = await listActivities(db, userB);

    expect(result.length, 2);
    expect(
      result.every((item) => item['user_id'] == userB),
      isTrue,
    );
  });

  test('บัญชีที่ไม่มีข้อมูลต้องได้รายการว่าง', () async {
    final result = await listActivities(db, 'user-C');

    expect(result, isEmpty);
  });

  test('B ไม่สามารถแก้ไขกิจกรรมของ A', () async {
    final result = await updateActivity(
      db,
      userB,
      id: 1,
      title: 'พยายามแก้ไข',
      category: 'ทดสอบ',
      startedAt: '2026-12-14T16:00:00',
    );

    expect(result, 0);

    final activity = await db.query(
      'activities',
      where: 'id = ?',
      whereArgs: [1],
    );

    expect(activity.first['title'], 'เดินออกกำลังกาย');
  });

  test('B ไม่สามารถลบกิจกรรมของ A', () async {
    final result = await deleteActivity(db, userB, 1);

    expect(result, 0);

    final activity = await db.query(
      'activities',
      where: 'id = ?',
      whereArgs: [1],
    );

    expect(activity, hasLength(1));
  });

  test('A สามารถแก้ไขกิจกรรมของ A ได้', () async {
    final result = await updateActivity(
      db,
      userA,
      id: 1,
      title: 'เดินออกกำลังกายตอนเช้า',
      category: 'สุขภาพ',
      startedAt: '2026-12-14T08:30:00',
    );

    expect(result, 1);
  });

  test('A สามารถลบกิจกรรมของ A ได้', () async {
    final result = await deleteActivity(db, userA, 1);

    expect(result, 1);
  });
}
