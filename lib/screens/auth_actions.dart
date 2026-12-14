
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthActions {
  AuthActions(this.client);

  final SupabaseClient client;

  // สมัครสมาชิก
  Future<AuthResponse> signUp(
    String email,
    String password,
  ) async {
    return await client.auth.signUp(
      email: email,
      password: password,
    );
  }

  // เข้าสู่ระบบ
  Future<AuthResponse> signIn(
    String email,
    String password,
  ) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // ออกจากระบบ
  Future<void> signOut() async {
    await client.auth.signOut();
  }
}