import 'package:flutter/material.dart';

/// Halaman About / Info Aplikasi — Identitas Pengembang Wajib (AGENTS.md §7)
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tentang Aplikasi'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Logo / Icon Aplikasi
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFF1E3A8A),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1E3A8A).withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(Icons.explore, color: Colors.white, size: 52),
            ),
            const SizedBox(height: 20),

            // Nama Aplikasi
            const Text(
              'FindIt',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A8A),
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Aplikasi Barang Hilang & Ditemukan Kampus',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF1E3A8A).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Versi 1.0.0',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF1E3A8A),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 36),

            // ── Identitas Pengembang Wajib (AGENTS.md §7) ──────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.indigo.shade50, Colors.blue.shade50],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.indigo.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.verified_user_rounded,
                          color: Colors.indigo.shade700, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        'Identitas Pengembang',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo.shade900,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  _infoRow(Icons.badge_outlined, 'NIM', '2415051105'),
                  const SizedBox(height: 10),
                  _infoRow(Icons.person_outline, 'Nama Lengkap',
                      'Gede Bayu Putra Darmawan'),
                  const SizedBox(height: 10),
                  _infoRow(Icons.engineering_outlined, 'Peran',
                      'Lead Developer / Software Engineer'),
                  const SizedBox(height: 10),
                  _infoRow(Icons.school_outlined, 'Program Studi',
                      'Informatika — Pemrograman Mobile'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Fitur Aplikasi ──────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Fitur Aplikasi',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _featureItem(Icons.list_alt, 'Feed laporan barang hilang & ditemukan'),
                  _featureItem(Icons.search, 'Pencarian & filter kategori/lokasi'),
                  _featureItem(Icons.lock_outline, 'Login & registrasi via Supabase Auth'),
                  _featureItem(Icons.add_circle_outline, 'Buat laporan baru dengan foto'),
                  _featureItem(Icons.edit_outlined, 'Edit & hapus laporan sendiri'),
                  _featureItem(Icons.check_circle_outline, 'Tandai laporan sebagai selesai'),
                  _featureItem(Icons.security, 'Keamanan RLS Supabase'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Stack Teknologi ─────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.teal.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.layers_outlined, color: Colors.teal.shade700),
                      const SizedBox(width: 8),
                      Text('Stack Teknologi',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.teal.shade900)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _techChip('Flutter / Dart'),
                      _techChip('Supabase Auth'),
                      _techChip('Supabase Storage'),
                      _techChip('PostgreSQL + RLS'),
                      _techChip('Provider (State Mgmt)'),
                      _techChip('image_picker'),
                      _techChip('Clean Architecture'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            Text(
              '© 2026 Gede Bayu Putra Darmawan\nAll rights reserved.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500, height: 1.5),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.indigo.shade600),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
            Text(value,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _featureItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF1E3A8A)),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }

  Widget _techChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.teal.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.teal.shade300),
      ),
      child: Text(
        label,
        style: TextStyle(
            fontSize: 11,
            color: Colors.teal.shade800,
            fontWeight: FontWeight.w600),
      ),
    );
  }
}
