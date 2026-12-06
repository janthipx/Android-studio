
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../state/activity_store.dart';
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
        content: Text('ต้องการลบ "${activity.title}" หรือไม่?'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('กิจกรรม'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'ออกจากระบบ',
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
            },
          ),
        ],
      ),

      body: ListenableBuilder(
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
                      builder: (context) => ActivityDetailPage(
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
                      _deleteActivity(context, activity);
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

      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
