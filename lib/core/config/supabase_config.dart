import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Konfigurasi aman untuk inisialisasi Supabase SDK.
/// Nilai kredensial dibaca dari flag kompilasi --dart-define,
/// dilarang keras menuliskan kunci sensitif secara hardcoded.
class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  /// Memeriksa apakah kredensial telah diberikan via --dart-define
  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  /// Inisialisasi Supabase jika konfigurasi tersedia
  static Future<void> initialize() async {
    if (isConfigured) {
      try {
        await Supabase.initialize(
          url: url,
          // ignore: deprecated_member_use
          anonKey: anonKey,
        );
        debugPrint('Supabase initialized successfully.');
      } catch (e) {
        debugPrint('Supabase initialization error: $e');
      }
    } else {
      debugPrint(
        'PERINGATAN: Supabase URL atau Anon Key belum dikonfigurasi via --dart-define. '
        'Aplikasi berjalan dalam mode offline / demo.',
      );
    }
  }

  /// Client Supabase aktif
  static SupabaseClient? get client {
    if (isConfigured) {
      try {
        return Supabase.instance.client;
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}
