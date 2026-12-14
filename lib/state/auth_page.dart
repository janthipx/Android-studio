import 'package:activity_weather/screens/auth_actions.dart';
import 'package:activity_weather/screens/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:activity_weather/rls_probe_page.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final AuthActions _authActions = AuthActions(Supabase.instance.client);

  bool _isAuthenticated = Supabase.instance.client.auth.currentSession != null;

  String? _statusMessage;

  final TextEditingController _emailController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;

  String? _errorMessage;

  // สมัครสมาชิก
  Future<void> _signUp() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _statusMessage = null;
    });

    try {
      final response = await _authActions.signUp(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      setState(() {
        _isAuthenticated = response.session != null;
        _statusMessage = response.session != null
            ? 'สมัครสมาชิกสำเร็จ'
            : 'สมัครสำเร็จ กรุณาตรวจสอบอีเมล';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // เข้าสู่ระบบ
  Future<void> _signIn() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _statusMessage = null;
    });

    try {
      await _authActions.signIn(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      setState(() {
        _isAuthenticated = true;
        _statusMessage = 'เข้าสู่ระบบสำเร็จ';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ออกจากระบบ
  Future<void> _signOut() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _statusMessage = null;
    });

    try {
      await _authActions.signOut();

      if (!mounted) return;

      setState(() {
        _isAuthenticated = false;
        _statusMessage = 'ออกจากระบบสำเร็จ';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // เปิดหน้า Profile
  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfilePage()),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account Login')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isAuthenticated) ...[
              const Text(
                'Authenticated',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),

              Text(
                'Email: ${Supabase.instance.client.auth.currentUser?.email ?? ""}',
              ),

              const SizedBox(height: 20),

              // ปุ่มเปิดหน้า Profile
              ElevatedButton(
                onPressed: _openProfile,
                child: const Text('My Profile'),
              ),

              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RlsProbePage()),
                  );
                },
                child: const Text('เปิดหน้าทดสอบ RLS'),
              ),

              const SizedBox(height: 8),

              ElevatedButton(
                onPressed: _isLoading ? null : _signOut,
                child: const Text('Sign Out'),
              ),
            ] else ...[
              const Text(
                'Welcome',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 24),

              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              if (_errorMessage != null)
                Text(_errorMessage!, style: const TextStyle(color: Colors.red)),

              if (_statusMessage != null)
                Text(
                  _statusMessage!,
                  style: const TextStyle(color: Colors.green),
                ),

              const SizedBox(height: 16),

              if (_isLoading)
                const CircularProgressIndicator()
              else ...[
                ElevatedButton(
                  onPressed: _signUp,
                  child: const Text('Sign Up'),
                ),

                const SizedBox(height: 8),

                ElevatedButton(
                  onPressed: _signIn,
                  child: const Text('Sign In'),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}