
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'state/auth_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? startupError;

  try {
    await dotenv.load(fileName: '.env');

    final supabaseUrl = dotenv.env['SUPABASE_URL'];
    final supabaseKey = dotenv.env['SUPABASE_PUBLISHABLE_KEY'];

    if (supabaseUrl == null ||
        supabaseUrl.isEmpty ||
        supabaseKey == null ||
        supabaseKey.isEmpty) {
      throw StateError(
        'ตรวจสอบ SUPABASE_URL และ SUPABASE_PUBLISHABLE_KEY ใน .env',
      );
    }

    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabaseKey,
    );
  } catch (e, stackTrace) {
    debugPrint('STARTUP ERROR: $e');
    debugPrintStack(stackTrace: stackTrace);
    startupError = e.toString();
  }

  runApp(MyApp(startupError: startupError));
}

class MyApp extends StatelessWidget {
  final String? startupError;

  const MyApp({super.key, this.startupError});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: startupError == null
          ? const AuthPage()
          : StartupErrorPage(message: startupError!),
    );
  }
}

class StartupErrorPage extends StatelessWidget {
  final String message;

  const StartupErrorPage({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Startup Error')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SelectableText(message),
        ),
      ),
    );
  }
}
