
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../state/activity_store.dart';
import '../data/profile_repository.dart';
import 'activity_detail_page.dart';
import 'activity_form_page.dart';

class ActivityListPage extends StatelessWidget {
  const ActivityListPage({super.key});

  Future<void> _openForm(
    BuildContext context, {
    Activity? activity,
  }) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ActivityFormPage(
          activity: activity,
        ),
      ),
    );
  }

  Future<void> _deleteActivity(
    BuildContext context,
    Activity activity,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ยืนยันการลบ'),
        content: Text(
          'ต้องการลบ "${activity.title}" หรือไม่?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ลบ'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      activityStore.removeById(activity.id);
    }
  }

  Future<void> _signOut(BuildContext context) async {
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ออกจากระบบไม่สำเร็จ'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final email = user?.email ?? 'ไม่พบอีเมล';

    return Scaffold(
      appBar: AppBar(
        title: const Text('กิจกรรม'),
        actions: [
          // ปุ่มเปิดหน้าโปรไฟล์
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'โปรไฟล์',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfilePage(),
                ),
              );
            },
          ),

          // ปุ่มออกจากระบบ
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'ออกจากระบบ',
            onPressed: () => _signOut(context),
          ),
        ],
      ),

      body: Column(
        children: [
          // สถานะการเข้าสู่ระบบ
          Card(
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.green,
                child: Icon(
                  Icons.check,
                  color: Colors.white,
                ),
              ),
              title: const Text(
                'ลงชื่อเข้าใช้สำเร็จ',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                'บัญชี: $email',
              ),
            ),
          ),

          // รายการกิจกรรม
          Expanded(
            child: ListenableBuilder(
              listenable: activityStore,
              builder: (context, child) {
                final activities = activityStore.activities;

                if (activities.isEmpty) {
                  return const Center(
                    child: Text('ยังไม่มีกิจกรรม'),
                  );
                }

                return ListView.builder(
                  itemCount: activities.length,
                  itemBuilder: (context, index) {
                    final activity = activities[index];

                    return ListTile(
                      title: Text(activity.title),
                      subtitle: Text(activity.date),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ActivityDetailPage(
                              activity: {
                                'title': activity.title,
                                'date': activity.date,
                                'detail': activity.detail,
                                'category': activity.category,
                              },
                            ),
                          ),
                        );
                      },
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') {
                            _openForm(
                              context,
                              activity: activity,
                            );
                          } else if (value == 'delete') {
                            _deleteActivity(
                              context,
                              activity,
                            );
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text('แก้ไข'),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text('ลบ'),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

// --------------------------------------------------
// หน้าโปรไฟล์
// อยู่ในไฟล์ activity_list_page.dart เดียวกัน
// --------------------------------------------------

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _repository = ProfileRepository(
    Supabase.instance.client,
  );

  final displayNameController = TextEditingController();
  final cityController = TextEditingController();

  bool isLoading = true;
  bool isSaving = false;

  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // โหลดข้อมูลโปรไฟล์
  Future<void> _loadProfile() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final profile = await _repository.readProfile();

      if (profile != null) {
        displayNameController.text =
            profile['display_name'] ?? '';

        cityController.text =
            profile['preferred_city'] ?? '';
      } else {
        displayNameController.clear();
        cityController.clear();
      }
    } catch (e) {
      errorMessage = 'โหลดข้อมูลไม่สำเร็จ: $e';
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // บันทึกข้อมูลโปรไฟล์
  Future<void> _saveProfile() async {
    setState(() {
      isSaving = true;
      errorMessage = null;
    });

    try {
      await _repository.saveProfile(
        name: displayNameController.text,
        city: cityController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('บันทึกข้อมูลโปรไฟล์สำเร็จ'),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'บันทึกข้อมูลไม่สำเร็จ: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    displayNameController.dispose();
    cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('โปรไฟล์'),
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.account_circle,
                    size: 90,
                    color: Colors.green,
                  ),

                  const SizedBox(height: 24),

                  // ชื่อที่แสดง
                  TextField(
                    controller: displayNameController,
                    decoration: const InputDecoration(
                      labelText: 'ชื่อที่แสดง',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // เมืองที่ต้องการ
                  TextField(
                    controller: cityController,
                    decoration: const InputDecoration(
                      labelText: 'เมืองที่ต้องการ',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.location_city),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // แสดงข้อผิดพลาด
                  if (errorMessage != null) ...[
                    Text(
                      errorMessage!,
                      style: const TextStyle(
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 12),

                    OutlinedButton(
                      onPressed: isSaving ? null : _loadProfile,
                      child: const Text('ลองโหลดข้อมูลอีกครั้ง'),
                    ),
                  ],

                  // ปุ่มบันทึก
                  ElevatedButton(
                    onPressed: isSaving ? null : _saveProfile,
                    child: isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('บันทึกข้อมูล'),
                  ),
                ],
              ),
            ),
    );
  }
}
