import 'package:flutter/material.dart';
import 'activity_detail_page.dart';
import 'activity_form_page.dart';

class ActivityListPage extends StatefulWidget {
  const ActivityListPage({super.key});

  @override
  State<ActivityListPage> createState() => _ActivityListPageState();
}

class _ActivityListPageState extends State<ActivityListPage> {
  final List<Map<String, String>> activities = [
    {
      'title': 'ไปเที่ยวทะเล ภูเขา รอบโลกแบบคนเหงา',
      'date': '31 ต.ค. 2026',
      'detail': 'ไปเที่ยวทะเล ภูเขา รอบโลกแบบคนเหงา',
    },
    {
      'title': 'กินข้าวเช้ากับโจ๊กกุ้งแบบพิเศษ',
      'date': '30 ต.ค. 2026',
      'detail': 'กินข้าวเช้ากับโจ๊กกุ้งแบบพิเศษ',
    },
    {
      'title': 'นอนหลับพักผ่อน นอนอืด นอนอ้วน ปิ้วๆๆๆๆๆๆ',
      'date': '29 ต.ค. 2026',
      'detail': 'นอนหลับ 8 ชั่วโมง',
    },
    {
      'title': 'ตากผ้า',
      'date': '28 ต.ค. 2026',
      'detail': 'ตากผ้า',
    },
    {
      'title': 'ซักผ้า',
      'date': '27 ต.ค. 2026',
      'detail': 'ซักผ้า',
    },
    {
      'title': 'เล่นเกมส์',
      'date': '26 ต.ค. 2026',
      'detail': 'เล่นเกมส์ 1 ชั่วโมง',
    },
    {
      'title': 'ดูหนัง',
      'date': '25 ต.ค. 2026',
      'detail': 'ดูหนัง 1 ชั่วโมง',
    },
    {
      'title': 'เดินเล่นชมธรรมชาติในสวนสาธารณะแบบคนกรุงเทพNative',
      'date': '24 ต.ค. 2026',
      'detail': 'เดินในสวน',
    },
    {
      'title': 'อ่านหนังสือ',
      'date': '23 ต.ค. 2026',
      'detail': 'อ่าน 20 นาที',
    },
    {
      'title': 'ออกกำลัง',
      'date': '22 ต.ค. 2026',
      'detail': 'ยืดกล้ามเนื้อ',
    },
  ];

  Future<void> _openAddActivityForm() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute<Map<String, String>>(
        builder: (context) => const ActivityFormPage(),
      ),
    );

    // ถ้ากด Back ก่อนบันทึก result จะเป็น null
    if (result == null) {
      return;
    }

    // เพิ่มกิจกรรมใหม่เมื่อได้รับข้อมูลกลับจากฟอร์มเท่านั้น
    setState(() {
      activities.insert(0, result);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('กิจกรรม'),
      ),
      body: activities.isEmpty
          ? const Center(
              child: Text('ยังไม่มีกิจกรรม'),
            )
          : ListView.builder(
              itemCount: activities.length,
              itemBuilder: (context, index) {
                final activity = activities[index];

                return ListTile(
                  title: Text(activity['title']!),
                  subtitle: Text(activity['date']!),
                  onTap: () {
                    Navigator.push<void>(
                      context,
                      MaterialPageRoute<void>(
                        builder: (context) => ActivityDetailPage(
                          activity: activity,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddActivityForm,
        icon: const Icon(Icons.add),
        label: const Text('เพิ่มกิจกรรม'),
      ),
    );
  }
}