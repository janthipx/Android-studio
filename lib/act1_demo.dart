
import 'package:flutter/material.dart';
import 'state/activity_store.dart';

void main() {
  runApp(const Act1DemoApp());
  runDemo();
}

class Act1DemoApp extends StatelessWidget {
  const Act1DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text(
            'Week 4 - Act 1 Demo\n'
            'กำลังทดลองการจำลองบันทึก',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18),
          ),
        ),
      ),
    );
  }
}

Future<void> runDemo() async {
  // กรณีที่ 1: บันทึกสำเร็จ
  print('----- กรณีสำเร็จ -----');

  try {
    await fakeSubmit(fail: false);
    print('บันทึกสำเร็จ');
  } catch (e) {
    print('เกิดข้อผิดพลาด: $e');
  }

  // กรณีที่ 2: บันทึกผิดพลาด
  print('----- กรณีผิดพลาด -----');

  try {
    await fakeSubmit(fail: true);
    print('บันทึกสำเร็จ');
  } catch (e) {
    print('เกิดข้อผิดพลาด: $e');
  }
}
