
import 'package:flutter/material.dart';

import '../state/activity_store.dart';

class ActivityFormPage extends StatefulWidget {
  final Activity? activity;

  const ActivityFormPage({
    super.key,
    this.activity,
  });

  @override
  State<ActivityFormPage> createState() =>
      _ActivityFormPageState();
}

class _ActivityFormPageState extends State<ActivityFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _noteController = TextEditingController();

  String? _selectedCategory;

  bool _isLoading = false;
  bool _simulateFailure = false;

  String _resultMessage = '';

  final List<String> _categories = const [
    'ออกกำลังกาย',
    'การเรียน',
    'พักผ่อน',
    'งานบ้าน',
    'อื่น ๆ',
  ];

  bool get _isEditing => widget.activity != null;

  @override
  void initState() {
    super.initState();

    if (_isEditing) {
      _titleController.text = widget.activity!.title;
      _noteController.text = widget.activity!.detail;
      _selectedCategory = widget.activity!.category;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveActivity() async {
    if (_isLoading) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _resultMessage = 'กำลังรอผล...';
    });

    try {
      // รอผลการจำลองบันทึกจาก Act 1
      await fakeSubmit(fail: _simulateFailure);

      final title = _titleController.text.trim();

      final detail = _noteController.text.trim().isEmpty
          ? _selectedCategory!
          : _noteController.text.trim();

      final date = _isEditing
          ? widget.activity!.date
          : DateTime.now().toString().substring(0, 10);

      // เพิ่มหรือแก้ไขข้อมูลเมื่อบันทึกสำเร็จเท่านั้น
      if (_isEditing) {
        activityStore.update(
          id: widget.activity!.id,
          title: title,
          date: date,
          detail: detail,
          category: _selectedCategory!,
        );
      } else {
        activityStore.add(
          title: title,
          date: date,
          detail: detail,
          category: _selectedCategory!,
        );
      }

      if (!mounted) return;

      setState(() {
        _resultMessage = 'บันทึกสำเร็จ';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _resultMessage = 'บันทึกไม่สำเร็จ: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'แก้ไขกิจกรรม' : 'เพิ่มกิจกรรม',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              enabled: !_isLoading,
              decoration: const InputDecoration(
                labelText: 'ชื่อกิจกรรม',
                hintText: 'เช่น อ่านหนังสือ',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final title = (value ?? '').trim();

                if (title.isEmpty) {
                  return 'กรุณาใส่ชื่อกิจกรรม';
                }

                if (title.length > 60) {
                  return 'ชื่อต้องไม่เกิน 60 ตัวอักษร';
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'หมวดหมู่',
                border: OutlineInputBorder(),
              ),
              items: _categories.map((category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: _isLoading
                  ? null
                  : (value) {
                      setState(() {
                        _selectedCategory = value;
                      });
                    },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'กรุณาเลือกหมวดหมู่';
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _noteController,
              enabled: !_isLoading,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'หมายเหตุ (ไม่บังคับ)',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if ((value ?? '').length > 240) {
                  return 'หมายเหตุต้องไม่เกิน 240 ตัวอักษร';
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

            SwitchListTile(
              title: const Text('จำลองกรณีบันทึกผิดพลาด'),
              subtitle: const Text(
                'เปิดเพื่อทดสอบ fail: true',
              ),
              value: _simulateFailure,
              onChanged: _isLoading
                  ? null
                  : (value) {
                      setState(() {
                        _simulateFailure = value;
                        _resultMessage = '';
                      });
                    },
            ),

            const SizedBox(height: 16),

            // แสดงสถานะขณะรอ
            if (_isLoading)
              const Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('กำลังรอผล...'),
                ],
              ),

            // แสดงผลสำเร็จหรือผิดพลาด
            if (!_isLoading && _resultMessage.isNotEmpty)
              Text(
                _resultMessage,
                style: TextStyle(
                  fontSize: 16,
                  color: _resultMessage == 'บันทึกสำเร็จ'
                      ? Colors.green
                      : Colors.red,
                ),
              ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: _isLoading ? null : _saveActivity,
              child: Text(
                _isLoading
                    ? 'กำลังบันทึก...'
                    : 'บันทึก',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
