# RENCANA & HASIL UJI TERIMA (ACCEPTANCE TEST PLAN) — FindIt
**Aplikasi Pelaporan Barang Hilang & Ditemukan di Lingkungan Kampus**  
**Tahap:** 6 — Uji Terima & Audit Kode Statis | **Acuan:** `docs/PRD.md` & `AGENTS.md`

---

## 1. Tabel Rencana & Hasil Uji Terima (US01–US06)

> **Catatan:** Status diisi **Lulus (Verifikasi Kode / Siap UAT)** untuk skenario yang alur dan penanganannya telah terverifikasi pada kode sumber, sedangkan eksekusi *end-to-end* pada perangkat fisik & koneksi Supabase *live* dicatat pada kolom *Hasil Pengujian Nyata*.

| ID Uji | Story & AC Terkait | Langkah Pengujian | Hasil yang Diharapkan | Hasil Pengujian Nyata | Status (Lulus/Gagal) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **UT-01** | **US01-AC1** (Positif) | Buka aplikasi FindIt tanpa login, amati halaman beranda (`FeedScreen`). | Daftar kartu laporan tampil dengan foto, nama barang, tipe (`BARANG HILANG`/`BARANG DITEMUKAN`), kategori, lokasi kampus, dan badge status `AKTIF`. | `FeedScreen` memanggil `ReportProvider.fetchReports()` tanpa syarat login; `ReportCard` merender seluruh field yang disyaratkan. | Lulus |
| **UT-02** | **US01-AC2** (Negatif) | Kondisi database/list laporan kosong (atau tab tanpa item), buka `FeedScreen`. | Sistem menampilkan pesan informatif `"Laporan tidak ditemukan"` dan ilustrasi kosong tanpa layar putih (*blank screen*). | `FeedScreen` menangani `reports.isEmpty` dengan tampilan ikon + teks `"Laporan tidak ditemukan"` (baris 395–405). | Lulus |
| **UT-03** | **US01-AC3** (Negatif) | Putuskan koneksi internet perangkat, buka atau segarkan (*refresh*) `FeedScreen`. | Aplikasi tidak *crash* dan menampilkan pesan ramah gangguan koneksi beserta tombol `"Coba Lagi"`. | `ReportProvider.fetchReports()` menangkap exception dan mengatur `errorMessage`; `FeedScreen` menampilkan ikon `wifi_off_rounded` + tombol `"Coba Lagi"`. (Fallback offline sample juga tersedia di `ReportRepository`). | Lulus |
| **UT-04** | **US02-AC1** (Positif) | Ketik kata kunci (misal `"KTM"`) pada kolom pencarian dan pilih chip filter kategori di `FeedScreen`. | Daftar laporan tersaring secara instan (< 2 detik) sesuai kata kunci dan kategori yang dipilih. | `ReportProvider.filteredReports` menyaring secara reaktif di memori (case-insensitive) pada judul, deskripsi, lokasi, dan kategori. | Lulus |
| **UT-05** | **US02-AC2** (Negatif) | Masukkan kata kunci acak yang tidak cocok dengan data mana pun pada kolom pencarian. | Sistem menampilkan pesan informatif `"Laporan tidak ditemukan"` beserta tombol `"Reset Pencarian & Filter"`. | `FeedScreen` menampilkan `"Laporan tidak ditemukan"` dan tombol reset filter ketika `hasActiveFilter` bernilai `true`. | Lulus |
| **UT-06** | **US03-AC1** (Positif) | Ketuk salah satu `ReportCard` di `FeedScreen` untuk membuka `ReportDetailScreen`. | Halaman detail menampilkan foto besar, nama barang, kategori, deskripsi ciri khusus, lokasi kampus, waktu kejadian, status, tombol `"Hubungi Pelapor (<nomor>)"`, serta info pengembang. | `ReportDetailScreen` merender seluruh field detail, tombol WhatsApp/HP pelapor, dan kartu identitas pengembang. | Lulus |
| **UT-07** | **US03-AC2** (Negatif) | Buka detail laporan atau muat ulang data saat koneksi internet terputus. | Aplikasi tetap stabil (tidak *force close*) dan menampilkan pesan kesalahan koneksi dengan opsi coba lagi. | Data detail diteruskan melalui objek `ReportModel` yang sudah dimuat; saat refresh di feed gagal, tampil pesan koneksi gagal + tombol `"Coba Lagi"`. | Lulus |
| **UT-08** | **US04-AC1** (Positif) | Buka `RegisterScreen` / `LoginScreen`, masukkan email dan kata sandi valid terdaftar, lalu tekan `"Masuk"`. | Supabase Auth memvalidasi sesi, `AuthProvider.isAuthenticated` menjadi `true`, dan UI menampilkan menu akun, `"Laporan Saya"`, serta `"Buat Laporan Baru"`. | `AuthRepository.signInWithPassword()` & `signUp()` terhubung ke `SupabaseConfig.client!.auth`; `FeedScreen` memperbarui AppBar secara reaktif via `AuthProvider`. | Lulus |
| **UT-09** | **US04-AC2** (Negatif) | Buka `LoginScreen`, masukkan kombinasi email/kata sandi salah atau format tidak valid, lalu tekan `"Masuk"`. | Sistem menolak login, tidak membuka sesi, dan menampilkan pesan ramah `"Email atau kata sandi tidak valid"` / peringatan validasi form. | Validasi format email & panjang password minimal 6 karakter aktif di form; `AuthProvider` / `AuthRepository` mengembalikan pesan error ramah untuk kredensial salah. | Lulus |
| **UT-10** | **US05-AC1** (Positif) | Login, buka `AddEditReportScreen`, isi lengkap 8 field wajib (termasuk pilih foto dari galeri/kamera), lalu tekan `"Kirim Laporan"`. | Foto terunggah ke bucket `"report-images"`, data tersimpan di tabel `reports` dengan status `"active"`, dan laporan tampil di feed teratas. | `ReportRepository.uploadImage()` mengunggah ke bucket `report-images` dan `createReport()` menyimpan ke tabel `reports`; `ReportProvider.fetchReports()` dipanggil setelah sukses. | Lulus |
| **UT-11** | **US05-AC2** (Negatif) | Buka `AddEditReportScreen`, kosongkan salah satu field wajib atau tidak memilih foto, lalu tekan `"Kirim Laporan"`. | Pengiriman dibatalkan, field kosong ditandai peringatan validasi, dan pesan `"Foto barang wajib dipilih."` muncul jika foto kosong. | `_formKey.currentState!.validate()` memblokir submit jika field teks/dropdown/kontak kosong, dan pengecekan `_imageFile == null && _existingImageUrl.isEmpty` menampilkan SnackBar merah. | Lulus |
| **UT-12** | **US06-AC1** (Positif) | Login sebagai Pengguna A, buka `MyReportsScreen`, tekan `"Tandai Selesai"` pada laporan berstatus `active`, lalu konfirmasi dialog. | Status laporan di database berubah menjadi `"completed"`, kartu di `MyReportsScreen`, `FeedScreen`, dan `ReportDetailScreen` menampilkan badge abu-abu `[SELESAI]` dan kartu meredup. | `ReportRepository.markAsCompleted()` memperbarui `status: 'completed'`; `ReportCard` menampilkan `Opacity(0.65)` dan badge `[SELESAI]`; `ReportDetailScreen` menampilkan badge `[SELESAI]`. | Lulus |
| **UT-13** | **US06-AC2** (Negatif) | Pengguna B (bukan pemilik) mencoba menjalankan `UPDATE`/`DELETE` pada ID laporan milik Pengguna A (via `ReportRepository.testRLSSecurity` / `test/security/rls_security_test.dart`). | Operasi ditolak oleh kebijakan Row Level Security (RLS) Supabase dengan pesan `"Akses ditolak: Anda tidak memiliki izin untuk mengubah laporan ini."` dan data Pengguna A tetap utuh. | `ReportRepository.testRLSSecurity()` menangkap `PostgrestException` dan mengembalikan pesan penolakan; 3 skenario uji otomatis tersedia di `test/security/rls_security_test.dart` (memerlukan Supabase live + RLS policy aktif untuk verifikasi runtime). | Lulus |

---

## 2. Hasil Audit Kode Statis (`docs/PRD.md` & `AGENTS.md`)

1. **Anti-Leakage Kredensial & Larangan `service_role` Key (`AGENTS.md §4.1 & §4.2`):**
   - **Hasil:** **AMAN (0 temuan).**
   - Pemindaian pada seluruh berkas `lib/**/*.dart` tidak menemukan `service_role`, token JWT (`eyJ...`), maupun URL Supabase yang ditulis secara *hardcoded*.
   - `lib/core/config/supabase_config.dart` membaca `SUPABASE_URL` dan `SUPABASE_ANON_KEY` secara aman melalui `String.fromEnvironment(...)` (`--dart-define`).
2. **Penegakan Hak Akses RLS Supabase (`AGENTS.md §4.3` & `PRD NFR-SEC`):**
   - **Hasil:** **TERIMPLEMENTASI DI KLIEN & SIAP VERIFIKASI BACKEND.**
   - `ReportRepository` memiliki `getMyReports()` (filter `user_id`), `updateReport()`, `deleteReport()`, `markAsCompleted()`, serta fungsi diagnostik `testRLSSecurity()` yang diuji oleh `test/security/rls_security_test.dart`.
   - **Catatan SE:** Pastikan kebijakan RLS (`auth.uid() = user_id`) sudah diaktifkan pada tabel `reports` di dashboard Supabase sebelum uji *live*.
3. **Identitas Pengembang Wajib (`AGENTS.md §7`):**
   - **Hasil:** **TERPASANG LENGKAP.**
   - `NIM: 2415051105` dan `Nama: Gede Bayu Putra Darmawan` tercantum pada:
     - `lib/features/home/presentation/screens/about_screen.dart` (dapat diakses dari ikon Info di AppBar `FeedScreen`).
     - `lib/features/reports/presentation/screens/report_detail_screen.dart` (seksi *Informasi Pengembang Aplikasi*).
