import 'package:flutter/material.dart';

import '../state/activity_store.dart';
import 'activity_detail_page.dart';
import 'activity_form_page.dart';

class ActivityListPage extends StatefulWidget {
  const ActivityListPage({super.key});

  @override
  State<ActivityListPage> createState() => _ActivityListPageState();
}

class _ActivityListPageState extends State<ActivityListPage> {
  final ActivityStore _store = ActivityStore();

  // เพิ่มกิจกรรม
  Future<void> _openAddActivityForm() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => ActivityFormPage(store: _store)),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('เพิ่มกิจกรรมสำเร็จ'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('กิจกรรม')),

      body: ListenableBuilder(
        listenable: _store,
        builder: (context, child) {
          final activities = _store.activities;

          if (activities.isEmpty) {
            return const Center(child: Text('ยังไม่มีกิจกรรม'));
          }

          return ListView.builder(
            itemCount: activities.length,
            itemBuilder: (context, index) {
              final activity = activities[index];

              return InkWell(
                onTap: () {
                  Navigator.push<void>(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => ActivityDetailPage(
                        activity: {
                          'title': activity.title,
                          'date': activity.date,
                          'detail': activity.detail,
                        },
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text(activity.title), Text(activity.date)],
                  ),
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _openAddActivityForm,
        child: const Icon(Icons.add),
      ),
    );
  }
}