import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/config/supabase_config.dart';
import '../models/report_model.dart';

class ReportRepository {
  // =========================================================================
  // T10: Upload foto ke Supabase Storage
  // =========================================================================

  /// Mengupload file gambar ke bucket "report-images" dan mengembalikan public URL.
  /// Jika Supabase belum dikonfigurasi, mengembalikan empty string.
  Future<String> uploadImage(File imageFile) async {
    final client = SupabaseConfig.client;
    if (client == null) {
      debugPrint('uploadImage: Supabase belum dikonfigurasi, skip upload.');
      return '';
    }

    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${imageFile.path.split(Platform.pathSeparator).last}';
      final bytes = await imageFile.readAsBytes();

      await client.storage.from('report-images').uploadBinary(
        fileName,
        bytes,
        fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: false),
      );

      final publicUrl = client.storage.from('report-images').getPublicUrl(fileName);
      debugPrint('uploadImage: berhasil → $publicUrl');
      return publicUrl;
    } catch (e) {
      debugPrint('uploadImage error: $e');
      rethrow;
    }
  }

  // =========================================================================
  // T11: Tambah laporan baru
  // =========================================================================

  /// Membuat laporan baru di tabel 'reports' (memerlukan autentikasi aktif).
  Future<ReportModel> createReport({
    required String type,
    required String title,
    required String category,
    required String description,
    required String campusLocation,
    required DateTime incidentDate,
    required String imageUrl,
    required String contactPhone,
  }) async {
    final client = SupabaseConfig.client;
    if (client == null) throw Exception('Supabase belum dikonfigurasi.');

    final userId = client.auth.currentUser?.id;
    if (userId == null) throw Exception('Pengguna belum login.');

    final payload = {
      'user_id': userId,
      'type': type,
      'title': title,
      'category': category,
      'description': description,
      'campus_location': campusLocation,
      'incident_date': incidentDate.toIso8601String(),
      'image_url': imageUrl,
      'contact_phone': contactPhone,
      'status': 'active',
    };

    final response = await client.from('reports').insert(payload).select().single();
    return ReportModel.fromJson(response as Map<String, dynamic>);
  }

  // =========================================================================
  // T12: Ambil laporan milik user, Edit, Hapus
  // =========================================================================

  /// Mengambil laporan milik akun yang sedang login.
  Future<List<ReportModel>> getMyReports() async {
    final client = SupabaseConfig.client;
    if (client == null) return [];

    final userId = client.auth.currentUser?.id;
    if (userId == null) return [];

    try {
      final response = await client
          .from('reports')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((item) => ReportModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('getMyReports error: $e');
      rethrow;
    }
  }

  /// Memperbarui laporan milik user aktif (RLS melindungi laporan user lain).
  Future<ReportModel> updateReport({
    required String reportId,
    required String type,
    required String title,
    required String category,
    required String description,
    required String campusLocation,
    required DateTime incidentDate,
    required String imageUrl,
    required String contactPhone,
  }) async {
    final client = SupabaseConfig.client;
    if (client == null) throw Exception('Supabase belum dikonfigurasi.');

    final payload = {
      'type': type,
      'title': title,
      'category': category,
      'description': description,
      'campus_location': campusLocation,
      'incident_date': incidentDate.toIso8601String(),
      'image_url': imageUrl,
      'contact_phone': contactPhone,
      'updated_at': DateTime.now().toIso8601String(),
    };

    final response = await client
        .from('reports')
        .update(payload)
        .eq('id', reportId)
        .select()
        .single();

    return ReportModel.fromJson(response as Map<String, dynamic>);
  }

  /// Menghapus laporan milik user aktif.
  Future<void> deleteReport(String reportId) async {
    final client = SupabaseConfig.client;
    if (client == null) throw Exception('Supabase belum dikonfigurasi.');

    await client.from('reports').delete().eq('id', reportId);
  }

  // =========================================================================
  // T14: Tandai laporan sebagai Selesai
  // =========================================================================

  /// Mengubah status laporan dari "active" menjadi "completed".
  /// RLS memastikan hanya pemilik laporan yang dapat melakukan ini.
  Future<ReportModel> markAsCompleted(String reportId) async {
    final client = SupabaseConfig.client;
    if (client == null) throw Exception('Supabase belum dikonfigurasi.');

    final response = await client
        .from('reports')
        .update({
          'status': 'completed',
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', reportId)
        .select()
        .single();

    return ReportModel.fromJson(response as Map<String, dynamic>);
  }

  // =========================================================================
  // T13: Pengujian keamanan RLS
  // =========================================================================

  /// Mensimulasikan Pengguna B mencoba memodifikasi/menghapus laporan milik Pengguna A.
  /// Supabase RLS akan menolak operasi ini; fungsi menangkap error dan mengembalikan
  /// pesan penolakan yang ramah.
  ///
  /// [targetReportId] adalah ID laporan milik Pengguna A.
  /// Mengembalikan pesan error jika RLS menolak, atau 'OK' jika (tidak seharusnya) berhasil.
  Future<String> testRLSSecurity({required String targetReportId}) async {
    final client = SupabaseConfig.client;
    if (client == null) return 'Supabase belum dikonfigurasi.';

    try {
      // Mencoba UPDATE laporan milik user lain — seharusnya ditolak RLS
      await client
          .from('reports')
          .update({'description': 'RLS_BREACH_ATTEMPT'})
          .eq('id', targetReportId);

      // Jika sampai sini berarti RLS TIDAK aktif / salah konfigurasi
      debugPrint('testRLSSecurity: PERINGATAN — RLS tidak memblokir operasi ini!');
      return 'PERINGATAN: RLS tidak aktif. Data berhasil diubah (konfigurasi salah).';
    } on PostgrestException catch (e) {
      debugPrint('testRLSSecurity: RLS aktif → ${e.message}');
      return 'Akses ditolak: Anda tidak memiliki izin untuk mengubah laporan ini.';
    } catch (e) {
      debugPrint('testRLSSecurity error: $e');
      return 'Akses ditolak: Anda tidak memiliki izin untuk mengubah laporan ini.';
    }
  }

  /// Mengambil daftar laporan dari Supabase dengan penanganan filter dan offline fallback
  Future<List<ReportModel>> getReports({
    String? type,
    String? category,
    String? query,
  }) async {
    final client = SupabaseConfig.client;

    // Jika Supabase telah dikonfigurasi, lakukan query langsung ke tabel 'reports'
    if (client != null) {
      try {
        var queryBuilder = client.from('reports').select();

        if (type != null && type.isNotEmpty) {
          queryBuilder = queryBuilder.eq('type', type);
        }

        if (category != null && category.isNotEmpty && category != 'Semua') {
          queryBuilder = queryBuilder.eq('category', category);
        }

        final response = await queryBuilder.order('created_at', ascending: false);

        final list = (response as List)
            .map((item) => ReportModel.fromJson(item as Map<String, dynamic>))
            .toList();

        if (query != null && query.trim().isNotEmpty) {
          final q = query.trim().toLowerCase();
          return list.where((r) =>
              r.title.toLowerCase().contains(q) ||
              r.description.toLowerCase().contains(q) ||
              r.campusLocation.toLowerCase().contains(q) ||
              r.category.toLowerCase().contains(q)).toList();
        }

        return list;
      } catch (e) {
        debugPrint('Error fetching reports from Supabase: $e');
        return _getSampleReports(type: type, category: category, query: query);
      }
    }

    // Mode Demo / Standalone jika Supabase belum terhubung
    return _getSampleReports(type: type, category: category, query: query);
  }

  /// Data sampel untuk demo offline dan pengujian antarmuka
  List<ReportModel> _getSampleReports({
    String? type,
    String? category,
    String? query,
  }) {
    final sampleReports = [
      ReportModel(
        id: '1',
        userId: 'user-001',
        type: 'lost',
        title: 'KTM dan Dompet Cokelat Hilang di Lab Komputer',
        category: 'Kartu/Dompet',
        description: 'Dompet lipat kulit warna cokelat tua berisi KTM atas nama Bayu Putra, KTP, dan kartu ATM. Tertinggal di meja Lab 2 setelah praktikum Pemrograman Mobile.',
        campusLocation: 'Gedung TI, Lab Komputer 2',
        incidentDate: DateTime.now().subtract(const Duration(hours: 3)),
        imageUrl: 'https://images.unsplash.com/photo-1627123424574-724758594e93?w=600',
        contactPhone: '081234567890',
        status: 'active',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      ReportModel(
        id: '2',
        userId: 'user-002',
        type: 'lost',
        title: 'Tumbler Minum Stainless Steel Biru Toska',
        category: 'Lainnya',
        description: 'Tumbler merk Lock&Lock warna biru toska dengan stiker logo Flutter dan Linux di bagian samping.',
        campusLocation: 'Perpustakaan Pusat, Lantai 1',
        incidentDate: DateTime.now().subtract(const Duration(hours: 8)),
        imageUrl: 'https://images.unsplash.com/photo-1602143407151-7111542de6e8?w=600',
        contactPhone: '081987654321',
        status: 'active',
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 8)),
      ),
      ReportModel(
        id: '3',
        userId: 'user-003',
        type: 'found',
        title: 'Kunci Motor Honda dengan Gantungan Karakter Naruto',
        category: 'Kunci',
        description: 'Ditemukan tergantung di stop kontak area lorong Gedung Kuliah Bersama. Kunci motor dengan remote alarm dan gantungan karet.',
        campusLocation: 'Gedung Kuliah Bersama Lt. 3',
        incidentDate: DateTime.now().subtract(const Duration(hours: 5)),
        imageUrl: 'https://images.unsplash.com/photo-1582139329536-e7284fece509?w=600',
        contactPhone: '085712345678',
        status: 'active',
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      ReportModel(
        id: '4',
        userId: 'user-004',
        type: 'found',
        title: 'Charger Laptop USB Type-C 65W Tertinggal',
        category: 'Elektronik',
        description: 'Charger laptop merk Baseus 65W warna hitam tertancap di colokan meja kantin kampus sebelah barat.',
        campusLocation: 'Kantin Pusat Barat',
        incidentDate: DateTime.now().subtract(const Duration(hours: 1)),
        imageUrl: 'https://images.unsplash.com/photo-1583863788434-e58a36330cf0?w=600',
        contactPhone: '082134567891',
        status: 'active',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      ReportModel(
        id: '5',
        userId: 'user-005',
        type: 'lost',
        title: 'Map Berkas Dokumen Biru Berisi Lembar Tugas Akhir',
        category: 'Dokumen',
        description: 'Map plastik warna biru dengan stempel jurusan Sistem Informasi, tertinggal di kursi tunggu depan Ruang Dosen.',
        campusLocation: 'Gedung Rektorat Lt. 2',
        incidentDate: DateTime.now().subtract(const Duration(hours: 12)),
        imageUrl: 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=600',
        contactPhone: '081398765432',
        status: 'active',
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 12)),
      ),
    ];

    var result = sampleReports;

    if (type != null && type.isNotEmpty) {
      result = result.where((r) => r.type == type).toList();
    }

    if (category != null && category.isNotEmpty && category != 'Semua') {
      result = result.where((r) => r.category.toLowerCase() == category.toLowerCase()).toList();
    }

    if (query != null && query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();
      result = result.where((r) =>
          r.title.toLowerCase().contains(q) ||
          r.description.toLowerCase().contains(q) ||
          r.campusLocation.toLowerCase().contains(q) ||
          r.category.toLowerCase().contains(q)).toList();
    }

    return result;
  }
}
