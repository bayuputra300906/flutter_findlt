import 'package:flutter/foundation.dart';
import '../../../../core/config/supabase_config.dart';
import '../models/report_model.dart';

class ReportRepository {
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
