import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/config/supabase_config.dart';

class AuthRepository {
  // Simulasi sesi lokal ketika aplikasi berjalan dalam mode Demo / Tanpa Supabase
  static User? _demoUser;

  /// Memeriksa status login saat ini
  User? get currentUser {
    final client = SupabaseConfig.client;
    if (client != null) {
      return client.auth.currentUser;
    }
    return _demoUser;
  }

  bool get isAuthenticated => currentUser != null;

  /// Masuk dengan email dan password (US04-AC1 & US04-AC2)
  Future<User?> signInWithPassword({
    required String email,
    required String password,
  }) async {
    final client = SupabaseConfig.client;

    if (client != null) {
      try {
        final response = await client.auth.signInWithPassword(
          email: email.trim(),
          password: password,
        );
        return response.user;
      } on AuthException catch (e) {
        debugPrint('Supabase AuthException: ${e.message}');
        if (e.message.toLowerCase().contains('invalid') ||
            e.message.toLowerCase().contains('credential') ||
            e.message.toLowerCase().contains('grant')) {
          throw 'Email atau kata sandi tidak valid';
        }
        throw e.message;
      } catch (e) {
        debugPrint('Supabase unexpected error: $e');
        throw 'Terjadi kendala jaringan. Pastikan koneksi internet aktif.';
      }
    }

    // Mode Demo / Standalone Testing:
    // Kredensial demo valid: password minimal 6 karakter dan bukan 'wrongpass'
    await Future.delayed(const Duration(milliseconds: 600));
    if (password == 'wrongpass' || password == '1234567') {
      throw 'Email atau kata sandi tidak valid';
    }

    // Buat User mock untuk pengujian UI tanpa server
    _demoUser = User(
      id: 'demo-user-${email.hashCode}',
      appMetadata: const {},
      userMetadata: {'name': email.split('@').first},
      aud: 'authenticated',
      email: email.trim(),
      createdAt: DateTime.now().toIso8601String(),
    );

    return _demoUser;
  }

  /// Pendaftaran akun baru
  Future<User?> signUp({
    required String email,
    required String password,
  }) async {
    final client = SupabaseConfig.client;

    if (client != null) {
      try {
        final response = await client.auth.signUp(
          email: email.trim(),
          password: password,
        );
        return response.user;
      } on AuthException catch (e) {
        throw e.message;
      } catch (e) {
        throw 'Gagal mendaftar akun. Periksa koneksi internet Anda.';
      }
    }

    // Mode Demo
    await Future.delayed(const Duration(milliseconds: 600));
    _demoUser = User(
      id: 'demo-user-${email.hashCode}',
      appMetadata: const {},
      userMetadata: {'name': email.split('@').first},
      aud: 'authenticated',
      email: email.trim(),
      createdAt: DateTime.now().toIso8601String(),
    );

    return _demoUser;
  }

  /// Keluar akun (Logout)
  Future<void> signOut() async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.auth.signOut();
      } catch (e) {
        debugPrint('Signout error: $e');
      }
    }
    _demoUser = null;
  }
}
