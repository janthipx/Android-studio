
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/activity_database.dart';
import '../data/activity_session_repository.dart';
import 'activity_detail_page.dart';
import 'activity_form_page.dart';

class ActivityListPage extends StatefulWidget {
  const ActivityListPage({super.key});

  @override
  State<ActivityListPage> createState() => _ActivityListPageState();
}

class _ActivityListPageState extends State<ActivityListPage> {
  late final Future<ActivitySessionRepository> _repositoryFuture;

  List<Map<String, Object?>> _activities = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _repositoryFuture = _initializeRepository();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadActivities();
      }
    });
  }

  Future<ActivitySessionRepository> _initializeRepository() async {
    final db = await openActivityDatabase();

    return ActivitySessionRepository(
      db: db,
      client: Supabase.instance.client,
    );
  }

  Future<void> _loadActivities() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repository = await _repositoryFuture;
      final activities = await repository.list();

      if (!mounted) return;

      setState(() {
        _activities = activities;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _openAddActivityForm() async {
    try {
      final repository = await _repositoryFuture;

      if (!mounted) return;

      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) => ActivityFormPage(
            repository: repository,
          ),
        ),
      );

      if (result == true && mounted) {
        await _loadActivities();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('เพิ่มกิจกรรมสำเร็จ'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('เปิดแบบฟอร์มไม่สำเร็จ: $e'),
        ),
      );
    }
  }

  Future<void> _openActivityDetail(
    Map<String, Object?> activity,
  ) async {
    try {
      final repository = await _repositoryFuture;

      if (!mounted) return;

      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) => ActivityDetailPage(
            activity: activity,
            repository: repository,
          ),
        ),
      );

      if (result == true && mounted) {
        await _loadActivities();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('อัปเดตรายการกิจกรรมแล้ว'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('เปิดรายละเอียดไม่สำเร็จ: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('กิจกรรม'),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadActivities,
            icon: const Icon(Icons.refresh),
            tooltip: 'โหลดข้อมูลใหม่',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _loadActivities,
                          child: const Text('ลองอีกครั้ง'),
                        ),
                      ],
                    ),
                  ),
                )
              : _activities.isEmpty
                  ? const Center(
                      child: Text('ยังไม่มีกิจกรรม'),
                    )
                  : ListView.builder(
                      itemCount: _activities.length,
                      itemBuilder: (context, index) {
                        final activity = _activities[index];

                        final title =
                            activity['title']?.toString() ?? '';
                        final category =
                            activity['category']?.toString() ?? '';
                        final startedAt =
                            activity['started_at']?.toString() ?? '';

                        return InkWell(
                          onTap: () => _openActivityDetail(activity),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(category),
                                Text(startedAt),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isLoading ? null : _openAddActivityForm,
        child: const Icon(Icons.add),
      ),
    );
  }
}
