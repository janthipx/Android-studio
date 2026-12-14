
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RlsProbePage extends StatefulWidget {
  const RlsProbePage({super.key});

  @override
  State<RlsProbePage> createState() => _RlsProbePageState();
}

class _RlsProbePageState extends State<RlsProbePage> {
  final _userAId = TextEditingController();

  String _result = 'ยังไม่ได้ทดสอบ';
  bool _running = false;

  @override
  void dispose() {
    _userAId.dispose();
    super.dispose();
  }

  Future<void> _runProbe() async {
    final client = Supabase.instance.client;
    final currentId = client.auth.currentUser?.id;
    final targetId = _userAId.text.trim();

    if (currentId == null ||
        targetId.isEmpty ||
        currentId == targetId) {
      setState(() {
        _result = 'เข้าสู่ระบบ B และกรอก user ID ของ A';
      });
      return;
    }

    setState(() {
      _running = true;
      _result = 'กำลังทดสอบ...';
    });

    try {
      // ทดลองอ่าน Profile ของ A
      final rows = await client
          .from('profiles')
          .select('user_id')
          .eq('user_id', targetId);

      // ทดลองแก้ไข Profile ของ A
      final changed = await client
          .from('profiles')
          .update({'display_name': 'TEST'})
          .eq('user_id', targetId)
          .select('user_id');

      if (!mounted) return;

      setState(() {
        _result = 'ขออ่าน A: ${rows.length} แถว\n'
            'ขอแก้ A: ${changed.length} แถว';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _result = 'คำขอล้มเหลว ตรวจการเชื่อมต่อและสิทธิ์';
      });
    } finally {
      if (mounted) {
        setState(() {
          _running = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ทดสอบ RLS'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _userAId,
              decoration: const InputDecoration(
                labelText: 'user ID ของ A',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: _running ? null : _runProbe,
              child: const Text('ทดสอบ'),
            ),

            const SizedBox(height: 16),

            Text(_result),
          ],
        ),
      ),
    );
  }
}