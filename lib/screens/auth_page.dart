
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isSignUp = true;
  bool isLoading = false;
  String? errorMessage;
  String? successMessage;

  Future<void> submit() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
      successMessage = null;
    });

    try {
      final auth = Supabase.instance.client.auth;

      if (isSignUp) {
        final response = await auth.signUp(
          email: emailController.text.trim(),
          password: passwordController.text,
        );

        if (response.session == null && mounted) {
          setState(() {
            successMessage =
                'สมัครสำเร็จ กรุณาตรวจสอบอีเมล';
          });
        }
      } else {
        await auth.signInWithPassword(
          email: emailController.text.trim(),
          password: passwordController.text,
        );
      }
    } on AuthException catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = e.message;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'เกิดข้อผิดพลาด';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isSignUp ? 'สมัครสมาชิก' : 'เข้าสู่ระบบ'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            if (errorMessage != null)
              Text(
                errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),

            if (successMessage != null)
              Text(
                successMessage!,
                style: const TextStyle(color: Colors.green),
              ),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : submit,
                child: isLoading
                    ? const CircularProgressIndicator()
                    : Text(isSignUp
                        ? 'สมัครสมาชิก'
                        : 'เข้าสู่ระบบ'),
              ),
            ),

            TextButton(
              onPressed: () {
                setState(() {
                  isSignUp = !isSignUp;
                  errorMessage = null;
                  successMessage = null;
                });
              },
              child: Text(
                isSignUp
                    ? 'มีบัญชีแล้ว? เข้าสู่ระบบ'
                    : 'ยังไม่มีบัญชี? สมัครสมาชิก',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
