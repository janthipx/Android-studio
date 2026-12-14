
import 'package:flutter/material.dart';

import '../data/activity_session_repository.dart';
import 'activity_form_page.dart';

class ActivityDetailPage extends StatelessWidget {
  final Map<String, Object?> activity;
  final ActivitySessionRepository repository;

  const ActivityDetailPage({
    super.key,
    required this.activity,
    required this.repository,
  });

  Future<void> _editActivity(BuildContext context) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => ActivityFormPage(
          repository: repository,
          activity: activity,
        ),
      ),
    );

    if (result == true && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _deleteActivity(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('ยืนยันการลบ'),
        content: const Text('ต้องการลบกิจกรรมนี้ใช่หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('ยกเลิก'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('ลบ'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final id = activity['id'] as int;

      await repository.delete(id);

      if (!context.mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ลบกิจกรรมไม่สำเร็จ: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = activity['title']?.toString() ?? '';
    final date = activity['started_at']?.toString() ?? '';
    final category = activity['category']?.toString() ?? '';
    final note = activity['note']?.toString() ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            onPressed: () => _editActivity(context),
            icon: const Icon(Icons.edit),
            tooltip: 'แก้ไขกิจกรรม',
          ),
          IconButton(
            onPressed: () => _deleteActivity(context),
            icon: const Icon(Icons.delete_outline),
            tooltip: 'ลบกิจกรรม',
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                date,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                category,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                note.isEmpty ? category : note,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
