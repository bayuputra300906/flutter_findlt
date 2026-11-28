# Dokumen Ide dan Bahan Awal — FindIt
**Aplikasi Pelaporan Barang Hilang & Ditemukan di Lingkungan Kampus**

---

| Informasi Proyek | Keterangan |
| :--- | :--- |
| **Nama Aplikasi** | **FindIt** |
| **Tahapan Proyek** | Tahap 1: Tulis Ide dan Bahan Awal (Worksheet 11b) |
| **Kategori Aplikasi** | Utilitas Kampus / Sosial Kolaboratif |
| **Arsitektur Utama** | Frontend: Flutter (Mobile/Cross-Platform) <br> Backend & Database: Supabase (BaaS) |
| **Target Rilis** | Versi 1.0.0 (Minimum Viable Product - MVP) |

---

## 1. Siapa Pengguna (Target User & Stakeholder)

Target pengguna sistem **FindIt** mencakup seluruh civitas akademika dan staf di lingkungan kampus, antara lain:

1. **Mahasiswa:** 
   - Pengguna dengan mobilitas tinggi antar ruang kelas, laboratorium, perpustakaan, kantin, dan area parkir.
   - Paling sering mengalami insiden kehilangan barang bawaan (seperti kartu mahasiswa, tumbler, jaket, charger, laptop, kunci motor).
2. **Dosen:**
   - Beraktivitas di ruang dosen, ruang sidang, dan kelas kuliah.
   - Berpotensi tertinggal barang perlengkapan mengajar atau menemukan barang milik mahasiswa.
3. **Petugas Keamanan (Satpam / Security Kampus):**
   - Menjadi posko sentral pengamanan fisik barang temuan di gerbang, gedung, atau pos jaga.
   - Berperan mencatat dan memverifikasi pemilik barang yang sah.
4. **Staf Kebersihan (Cleaning Service) & Tenaga Kependidikan:**
   - Pihak yang secara berkala membersihkan fasilitas kampus dan paling sering menemukan barang tertinggal setelah jam perkuliahan selesai.

---

## 2. Masalah yang Dihadapi (Problem Statement)

Saat ini, mekanisme pelaporan dan pengembalian barang hilang di lingkungan kampus masih bersifat manual dan konvensional, menimbulkan kendala-kendala berikut:

* **Informasi Terfragmentasi & Tercecer:** Pengumuman barang hilang tersebar tanpa sentralisasi (grup WhatsApp angkatan/organisasi, Instagram Story, Twitter/X kampus, hingga tempelan kertas di mading fisik).
* **Cepat Tertimbun (Ephemeral Info):** Postingan di media sosial (misal Instagram Story) hilang dalam 24 jam, sementara pesan di grup obrolan tertimbun percakapan lain dalam hitungan jam.
* **Sulit Dicari Kembali:** Tidak ada mekanisme penyaringan (*filter*) dan pencarian (*search*) terstruktur berdasarkan tanggal, lokasi temuan, atau kategori barang.
* **Tinggi Risiko Salah Klaim & Penipuan:** Tidak adanya standarisasi bukti kepemilikan dan verifikasi kontak membuat barang berharga rawan diklaim oleh pihak yang tidak berhak.
* **Status Tidak Jelas:** Sering kali barang yang sudah kembali tidak diperbarui informasinya, sehingga pencarian yang sudah usai masih terus ditanyakan.

---

## 3. Apa yang Diharapkan Bisa Dilakukan (Ekspektasi Solusi & Fitur)

Sistem **FindIt** dirancang sebagai platform terpusat dengan fitur-fitur utama sebagai berikut:

### A. Akses Publik & Pencarian (Tanpa Wajib Login)
* **Katalog Barang Terbuka:** Pengguna umum dapat langsung melihat *feed* laporan barang hilang (*Lost*) dan barang ditemukan (*Found*) tanpa harus melakukan registrasi/login terlebih dahulu.
* **Detail Informasi Terbuka:** Melihat foto barang, waktu kejadian/ditemukan, lokasi spesifik di kampus, serta deskripsi umum barang.
* **Pencarian Terstruktur:** 
  * Pencarian berbasis kata kunci (nama barang / merek).
  * Filter berdasarkan **Kategori**:
    * Elektronik (Laptop, HP, Charger, Flashdisk, TWS).
    * Kartu & Dompet (KTM, KTP, SIM, ATM, Dompet).
    * Kunci (Kunci Motor/Mobil, Kunci Kos).
    * Berkas & Dokumen (Buku, Map Tugas, Skripsi, Sertifikat).
    * Pakaian & Aksesori (Jaket, Helm, Kacamata, Jam Tangan).
    * Lainnya.
  * Filter berdasarkan **Lokasi Kampus** (contoh: Gedung Rektorat, Gedung Kuliah Bersama, Perpustakaan, Kantin, Area Parkir).

### B. Fitur Pengguna Terdaftar (Pelapor / Otentikasi)
* **Otentikasi Aman:** Registrasi dan login menggunakan email & kata sandi (dikelola oleh Supabase Auth).
* **Buat Laporan Baru:**
  * Memilih jenis laporan: **Barang Hilang** atau **Barang Ditemukan**.
  * Input detail: Nama barang, kategori, deskripsi ciri-ciri khusus, estimasi waktu kejadian, titik lokasi di kampus.
  * Unggah foto barang asli melalui kamera atau galeri perangkat (disimpan di Supabase Storage).
  * Cantumkan nomor kontak yang dapat dihubungi (WhatsApp / No. HP).
* **Manajemen Laporan Mandiri:**
  * Melihat daftar laporan yang pernah dibuat oleh akun pelapor (*My Reports*).
  * Mengedit informasi laporan jika ada pembaruan ciri/lokasi.
  * Menghapus laporan yang tidak relevan.
  * Mengubah status laporan menjadi **"Sudah Kembali / Selesai"** ketika barang telah berhasil dikembalikan ke pemiliknya.

---

## 4. Batasan & Cakupan Versi 1 (Scope & Constraints MVP)

Untuk memastikan target pengembangan Tahap 1 hingga rilis MVP tercapai tepat waktu dan berkualitas, ditetapkan batasan teknis sebagai berikut:

### A. Batasan Teknologi
* **Frontend:** Framework Flutter (Dart) dengan arsitektur modular yang rapi.
* **Backend:** Supabase (PostgreSQL Database, Supabase Auth untuk otentikasi akun, dan Supabase Storage untuk media foto laporan).
* **State Management:** Terstruktur dan teruji (Provider / BLoC / Riverpod).

### B. Fitur di Luar Cakupan Versi 1 (Out of Scope for V1)
Sistem Versi 1 **TIDAK mencakup**:
1. **Chat Langsung Antar-Pengguna (In-App Messaging):** Komunikasi langsung dilakukan melalui nomor kontak (WhatsApp/Telepon) yang dicantumkan pelapor pada detail laporan.
2. **Sistem Pembayaran / Reward Uang Tebusan:** Tidak ada modul transaksi finansial, dompet digital, atau pembayaran imbalan.
3. **Live Tracking GPS / Geofencing Real-time:** Lokasi dicatat sebagai data tekstual/titik lokasi tetap di kampus, bukan pelacakan satelit langsung.
4. **Verifikasi AI Otomatis (Image Recognition / Face Matching):** Verifikasi kepemilikan dilakukan secara manual oleh pelapor/penemu barang melalui validasi ciri khusus atau kartu identitas fisik.

---

## 5. Ringkasan Kesiapan Tahap 1 (Worksheet 11b Gate Checklist)

- [x] **Siapa Pengguna:** Terdefinisi dengan 4 kelompok stakeholder kampus.
- [x] **Masalahnya Apa:** Teridentifikasi 5 pain points utama pada sistem konvensional.
- [x] **Ekspektasi Fitur:** Terbagi jelas antara akses publik (read-only) dan akses terautentikasi (CRUD laporan).
- [x] **Batasan Versi 1:** Batasan ruang lingkup MVP dan teknologi backend terdefinisi dengan tegas.
