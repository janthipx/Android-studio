
import 'package:activity_weather/screens/auth_actions.dart';
import 'package:activity_weather/screens/activity_list_page.dart';
import 'package:activity_weather/screens/profile_page.dart';
import 'package:activity_weather/rls_probe_page.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final AuthActions _authActions = AuthActions(Supabase.instance.client);

  bool _isAuthenticated =
      Supabase.instance.client.auth.currentSession != null;

  String? _statusMessage;
  String? _errorMessage;

  final TextEditingController _emailController =
      TextEditingController();

  final TextEditingController _passwordController =
      TextEditingController();

  bool _isLoading = false;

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

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfilePage(),
      ),
    );
  }

  void _openRlsProbe() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RlsProbePage(),
      ),
    );
  }

  void _openActivities() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ActivityListPage(),
      ),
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
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Account Login'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 420,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (_isAuthenticated) ...[
                    const Text(
                      'Authenticated',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Email: ${Supabase.instance.client.auth.currentUser?.email ?? ""}',
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 28),

                    SizedBox(
                      width: 200,
                      child: ElevatedButton(
                        onPressed: _openProfile,
                        child: const Text('My Profile'),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: 200,
                      child: ElevatedButton(
                        onPressed: _openRlsProbe,
                        child: const Text('เปิดหน้าทดสอบ RLS'),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: 200,
                      child: ElevatedButton(
                        onPressed: _openActivities,
                        child: const Text('Activities'),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: 200,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _signOut,
                        child: const Text('Sign Out'),
                      ),
                    ),
                  ] else ...[
                    const Text(
                      'Welcome',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 28),

                    TextField(
                      controller: _emailController,
                      textAlign: TextAlign.left,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    TextField(
                      controller: _passwordController,
                      textAlign: TextAlign.left,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    if (_errorMessage != null)
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),

                    if (_statusMessage != null)
                      Text(
                        _statusMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.green),
                      ),

                    const SizedBox(height: 20),

                    if (_isLoading)
                      const CircularProgressIndicator()
                    else ...[
                      SizedBox(
                        width: 200,
                        child: ElevatedButton(
                          onPressed: _signUp,
                          child: const Text('Sign Up'),
                        ),
                      ),

                      const SizedBox(height: 12),

                      SizedBox(
                        width: 200,
                        child: ElevatedButton(
                          onPressed: _signIn,
                          child: const Text('Sign In'),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
