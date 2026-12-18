import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/activity_database.dart';
import '../data/activity_session_repository.dart';
import '../data/city_catalog.dart';
import '../data/weather_api.dart';
import '../data/weather_cache_repository.dart';
import '../models/weather_snapshot.dart';
import 'activity_detail_page.dart';
import 'activity_form_page.dart';

class ActivityListPage extends StatefulWidget {
  const ActivityListPage({super.key});

  @override
  State<ActivityListPage> createState() => _ActivityListPageState();
}

class _ActivityListPageState extends State<ActivityListPage> {
  late final Future<Database> _databaseFuture;
  late final Future<ActivitySessionRepository> _repositoryFuture;
  late final Future<WeatherCacheRepository> _weatherCacheFuture;

  List<Map<String, Object?>> _activities = [];
  bool _isLoading = true;
  String? _errorMessage;

  // Weather state
  City _selectedCity = cities.first;
  bool _weatherLoading = false;
  String? _weatherError;
  String? _weatherNotice;
  WeatherSnapshot? _weatherResult;
  bool _weatherFromCache = false;
  DateTime? _weatherFetchedAtUtc;

  // ป้องกันผลการเรียกข้อมูลเมืองเก่ามาทับเมืองใหม่
  int _weatherRequestId = 0;

  @override
  void initState() {
    super.initState();

    _databaseFuture = openActivityDatabase();
    _repositoryFuture = _initializeRepository();
    _weatherCacheFuture = _initializeWeatherCache();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadActivities();
      }
    });
  }

  Future<ActivitySessionRepository> _initializeRepository() async {
    final db = await _databaseFuture;

    return ActivitySessionRepository(db: db, client: Supabase.instance.client);
  }

  Future<WeatherCacheRepository> _initializeWeatherCache() async {
    final db = await _databaseFuture;
    return WeatherCacheRepository(db);
  }

  // Load activities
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

  // Load weather from API and save to SQLite
  Future<void> _loadWeather() async {
    if (_weatherLoading) return;

    final city = _selectedCity;
    final requestId = ++_weatherRequestId;

    setState(() {
      _weatherLoading = true;
      _weatherError = null;
      _weatherNotice = null;
      _weatherResult = null;
      _weatherFromCache = false;
      _weatherFetchedAtUtc = null;
    });

    try {
      final apiKey = dotenv.env['OPENWEATHER_API_KEY'];

      if (apiKey == null || apiKey.isEmpty) {
        throw StateError('ไม่พบ OPENWEATHER_API_KEY ในไฟล์ .env');
      }

      final result = await WeatherApi().fetch(
        latitude: city.latitude,
        longitude: city.longitude,
        apiKey: apiKey,
      );

      if (!mounted || requestId != _weatherRequestId) return;

      String? saveWarning;

      // Save successful API result to SQLite
      try {
        final cache = await _weatherCacheFuture;

        await cache.save(
          cityKey: city.key,
          cityName: city.name,
          snapshot: result,
          fetchedAtUtc: DateTime.now().toUtc(),
        );
      } catch (e) {
        saveWarning = 'ได้รับข้อมูลสดแล้ว แต่บันทึกข้อมูลออฟไลน์ไม่สำเร็จ';
      }

      if (!mounted || requestId != _weatherRequestId) return;

      setState(() {
        _weatherResult = result;
        _weatherFromCache = false;
        _weatherFetchedAtUtc = DateTime.now().toUtc();
        _weatherNotice = saveWarning;
      });
    } on TimeoutException {
      await _loadCachedWeather(city, requestId, 'หมดเวลารอข้อมูลจาก API');
    } on SocketException {
      await _loadCachedWeather(
        city,
        requestId,
        'ไม่สามารถเชื่อมต่อเครือข่ายได้',
      );
    } on HttpException catch (e) {
      if (!mounted || requestId != _weatherRequestId) return;

      setState(() {
        _weatherError = 'บริการตอบกลับข้อผิดพลาด: ${e.message}';
      });
    } on FormatException {
      if (!mounted || requestId != _weatherRequestId) return;

      setState(() {
        _weatherError = 'รูปแบบข้อมูลอากาศไม่ถูกต้อง';
      });
    } catch (e) {
      if (!mounted || requestId != _weatherRequestId) return;

      setState(() {
        _weatherError = 'ไม่สามารถโหลดข้อมูลอากาศได้: $e';
      });
    } finally {
      if (mounted && requestId == _weatherRequestId) {
        setState(() {
          _weatherLoading = false;
        });
      }
    }
  }

  // Read cached weather when offline or request times out
  Future<void> _loadCachedWeather(
    City city,
    int requestId,
    String reason,
  ) async {
    try {
      final cache = await _weatherCacheFuture;
      final cached = await cache.read(city.key);

      if (!mounted || requestId != _weatherRequestId) return;

      if (cached == null ||
          cached.cityKey != city.key ||
          (cached.snapshot.latitude - city.latitude).abs() > 0.001 ||
          (cached.snapshot.longitude - city.longitude).abs() > 0.001) {
        setState(() {
          _weatherResult = null;
          _weatherFromCache = false;
          _weatherError =
              '$reason และไม่มีข้อมูลที่บันทึกไว้สำหรับ${city.name}';
        });
        return;
      }

      setState(() {
        _weatherResult = cached.snapshot;
        _weatherFromCache = true;
        _weatherFetchedAtUtc = cached.fetchedAtUtc;
        _weatherNotice = '$reason กำลังแสดงข้อมูลที่บันทึกไว้';
        _weatherError = null;
      });
    } catch (e) {
      if (!mounted || requestId != _weatherRequestId) return;

      setState(() {
        _weatherResult = null;
        _weatherFromCache = false;
        _weatherError = 'อ่านข้อมูลออฟไลน์ไม่สำเร็จ: $e';
      });
    }
  }

  // Change selected city
  void _changeCity(City? city) {
    if (city == null) return;

    // ทำให้ request ของเมืองก่อนหน้าใช้ผลไม่ได้
    _weatherRequestId++;

    setState(() {
      _selectedCity = city;
      _weatherLoading = false;
      _weatherResult = null;
      _weatherError = null;
      _weatherNotice = null;
      _weatherFromCache = false;
      _weatherFetchedAtUtc = null;
    });
  }

  // Weather panel UI
  Widget _buildWeatherPanel() {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.cloud, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'สภาพอากาศ',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<City>(
              initialValue: _selectedCity,
              decoration: const InputDecoration(
                labelText: 'เลือกเมือง',
                border: OutlineInputBorder(),
              ),
              items: cities.map((city) {
                return DropdownMenuItem<City>(
                  value: city,
                  child: Text(city.name),
                );
              }).toList(),
              onChanged: _changeCity,
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _weatherLoading ? null : _loadWeather,
                icon: const Icon(Icons.cloud_download),
                label: const Text('โหลดข้อมูลอากาศ'),
              ),
            ),

            if (_weatherLoading) ...[
              const SizedBox(height: 16),
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 8),
              const Center(child: Text('กำลังโหลดข้อมูลอากาศ...')),
            ],

            if (_weatherNotice != null) ...[
              const SizedBox(height: 12),
              Text(
                _weatherNotice!,
                style: const TextStyle(color: Colors.orange),
              ),
            ],

            if (_weatherError != null) ...[
              const SizedBox(height: 12),
              Text(_weatherError!, style: const TextStyle(color: Colors.red)),
            ],

            if (_weatherResult != null) ...[
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      _selectedCity.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Chip(
                    avatar: Icon(
                      _weatherFromCache ? Icons.storage : Icons.cloud_done,
                      size: 18,
                    ),
                    label: Text(
                      _weatherFromCache
                          ? 'ข้อมูลที่บันทึกไว้'
                          : 'ข้อมูลจาก API',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  const Icon(Icons.thermostat, size: 32, color: Colors.orange),
                  const SizedBox(width: 8),
                  Text(
                    '${_weatherResult!.temperature.toStringAsFixed(1)} °C',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 4),
              Text('สภาพอากาศ: ${_weatherResult!.description}'),
              Text(
                'พิกัด: ${_weatherResult!.latitude}, '
                '${_weatherResult!.longitude}',
              ),
              Text(
                'เวลาข้อมูลจากผู้ให้บริการ UTC: '
                '${_weatherResult!.observedAtUtc.toIso8601String()}',
              ),

              if (_weatherFetchedAtUtc != null)
                Text(
                  'เวลาดึง/บันทึกข้อมูล: '
                  '${_weatherFetchedAtUtc!.toLocal()}',
                ),
            ],
          ],
        ),
      ),
    );
  }

  // Open add activity form
  Future<void> _openAddActivityForm() async {
    try {
      final repository = await _repositoryFuture;

      if (!mounted) return;

      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) => ActivityFormPage(repository: repository),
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

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('เปิดแบบฟอร์มไม่สำเร็จ: $e')));
    }
  }

  // Open activity detail
  Future<void> _openActivityDetail(Map<String, Object?> activity) async {
    try {
      final repository = await _repositoryFuture;

      if (!mounted) return;

      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) =>
              ActivityDetailPage(activity: activity, repository: repository),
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

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('เปิดรายละเอียดไม่สำเร็จ: $e')));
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
      body: Column(
        children: [
          _buildWeatherPanel(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_errorMessage!, textAlign: TextAlign.center),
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
                ? const Center(child: Text('ยังไม่มีกิจกรรม'))
                : ListView.builder(
                    itemCount: _activities.length,
                    itemBuilder: (context, index) {
                      final activity = _activities[index];

                      final title = activity['title']?.toString() ?? '';
                      final category = activity['category']?.toString() ?? '';
                      final startedAt =
                          activity['started_at']?.toString() ?? '';

                      return InkWell(
                        onTap: () => _openActivityDetail(activity),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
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
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isLoading ? null : _openAddActivityForm,
        child: const Icon(Icons.add),
      ),
    );
  }
}
