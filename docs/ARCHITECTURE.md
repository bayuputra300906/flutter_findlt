# ARSITEKTUR SISTEM — FindIt
**Aplikasi Pelaporan Barang Hilang & Ditemukan di Lingkungan Kampus**  
**Versi Dokumen:** 1.0.0 (Tahap Perancangan Arsitektur) | **Status:** Mengikat (Do Not Break)

---

## 1. Pola Arsitektur (Layered Clean Architecture)

Aplikasi **FindIt** menerapkan pemisahan tanggung jawab (*Separation of Concerns*) berbasis pola **Screen – Provider – Repository – Supabase Client**:

```
[ User Interaction ]
        │
        ▼
┌──────────────────┐
│   SCREEN LAYER   │ ── Menggambar UI, menangkap event gesture, observasi state.
└─────────┬────────┘
          │ (Consumer / Provider.of)
          ▼
┌──────────────────┐
│  PROVIDER LAYER  │ ── Business logic, reactive state (loading/success/error), notifyListeners().
└─────────┬────────┘
          │ (Dependency Injection / Method Call)
          ▼
┌──────────────────┐
│ REPOSITORY LAYER │ ── Abstraksi akses data, DTO/Model serialization, handling exception.
└─────────┬────────┘
          │ (Supabase Flutter SDK)
          ▼
┌──────────────────┐
│ SUPABASE BACKEND │ ── PostgreSQL (RLS), Auth Service, Storage Bucket (Media Foto).
└──────────────────┘
```

### Tugas Masing-Masing Lapisan:
1. **Screen (Presentation Layer):**
   - Bertanggung jawab murni merender widget tampilan antarmuka.
   - Tidak boleh memuat logika query database atau manipulasi data mentah.
   - Mendengarkan perubahan data melalui widget `Consumer` atau `context.watch<T>()`.
2. **Provider (State Management Layer):**
   - Mengelola kondisi reaktif antarmuka (`isLoading`, `errorMessage`, `reportsList`, `activeFilter`).
   - Menerima event dari Screen dan memanggil fungsi asynchronous pada Repository.
   - Memberitahu antarmuka untuk me-render ulang menggunakan `notifyListeners()`.
3. **Repository (Data Abstraction Layer):**
   - Mengisolasi kode pemanggilan client backend dari lapisan presentasi.
   - Mengonversi data JSON dari Supabase menjadi objek Dart terstruktur (`ReportModel`).
   - Melakukan penanganan error jaringan/koneksi (*network failure*) dan memetakannya menjadi pesan yang dapat dipahami.
4. **Supabase (Backend Layer):**
   - **PostgreSQL Database:** Menyimpan data relasional tabel `reports`.
   - **Supabase Auth:** Mengelola otentikasi JWT (Email & Password).
   - **Supabase Storage:** Menyimpan aset gambar barang pada bucket publik `report-images`.
   - **Row Level Security (RLS):** Menegakkan isolasi hak akses data langsung di level engine database.

---

## 2. Daftar Layar & Alur Navigasi

Aplikasi FindIt terdiri dari 5 layar utama yang dirancang untuk efisiensi navigasi:

1. **Feed Screen (Beranda / Berita Kehilangan):**
   - Layar pembuka tanpa login (*public-first*).
   - Menampilkan feed kartu laporan, filter kategori, tab toggle (*Barang Hilang* vs *Barang Ditemukan*), dan tombol pencarian.
   - Memiliki drawer/tombol navigasi ke Info Pengembang & Login.
2. **Detail Report Screen:**
   - Menampilkan informasi mendalam: foto resolusi utuh, deskripsi ciri khusus, lokasi persis kampus, tanggal kejadian, badge status (*Aktif/Selesai*), dan tombol pintasan nomor kontak pelapor (WhatsApp / Dial).
3. **Auth Screen (Login & Register):**
   - Formulir pendaftaran akun dan masuk menggunakan email & kata sandi via Supabase Auth.
4. **Add / Edit Report Screen (Formulir Laporan):**
   - Layar terproteksi (wajib login).
   - Digunakan untuk membuat laporan baru atau memperbarui data laporan yang sudah ada (termasuk upload foto dari kamera/galeri).
5. **My Reports Screen (Manajemen Laporan & Profil):**
   - Menampilkan daftar riwayat laporan yang dipublikasikan oleh pengguna yang sedang login.
   - Aksi cepat: edit data, hapus laporan, dan tombol **"Tandai Selesai"**.
   - **Seksi Info Pengembang (Wajib):** Menampilkan identitas pengembang:
     - **Nama:** Gede Bayu Putra Darmawan
     - **NIM:** 2415051105
     - **Peran:** Lead Software Engineer

### Diagram Alur Navigasi Sederhana:
```
[ Tamu / Pengguna ]
       │
       ▼
[ Feed Screen ] ──────────────► [ Detail Screen ] ──► [ Kontak WhatsApp / Telp ]
       │
       ├──────────────► [ Pencarian & Filter ]
       │
       ▼ (Tekan 'Buat Laporan' atau 'Profil')
[ Belum Login? ] ─────────────► [ Auth Screen (Login / Register) ]
       │ (Sudah Login)                         │ (Sukses Auth)
       ▼                                       ▼
┌───────────────────────────────┬───────────────────────────────┐
│                               │                               │
▼                               ▼                               ▼
[ Add / Edit Report Screen ]    [ My Reports Screen ]    [ Info Pengembang ]
(Upload Foto & Simpan Data)     (Edit / Hapus / Selesai) (Identitas Bayu Putra)
```

---

## 3. Rencana Skema Database (Tabel `reports`)

Penyimpanan data utama di PostgreSQL Supabase menggunakan skema relasional berikut:

| Kolom | Tipe Data | Constraint | Keterangan |
| :--- | :--- | :--- | :--- |
| `id` | `UUID` | `PRIMARY KEY, DEFAULT gen_random_uuid()` | Pengidentifikasi unik laporan |
| `user_id` | `UUID` | `NOT NULL, REFERENCES auth.users(id) ON DELETE CASCADE` | ID akun pelapor di Supabase Auth |
| `type` | `VARCHAR(20)` | `NOT NULL, CHECK (type IN ('lost', 'found'))` | Jenis laporan (Hilang / Ditemukan) |
| `title` | `VARCHAR(150)`| `NOT NULL` | Nama barang (misal: "KTM Hilang di Lab") |
| `category` | `VARCHAR(50)` | `NOT NULL` | Elektronik, Kartu/Dompet, Kunci, Berkas, dll. |
| `description` | `TEXT` | `NOT NULL` | Deskripsi ciri khusus barang |
| `campus_location` | `VARCHAR(100)`| `NOT NULL` | Titik area kampus (misal: "Gedung C Lt. 2") |
| `incident_date` | `TIMESTAMPTZ` | `NOT NULL` | Waktu perkiraan kehilangan/penemuan |
| `image_url` | `TEXT` | `NOT NULL` | URL publik foto di Supabase Storage |
| `contact_phone` | `VARCHAR(30)` | `NOT NULL` | Nomor kontak pelapor (WhatsApp/HP) |
| `status` | `VARCHAR(20)` | `NOT NULL, DEFAULT 'active', CHECK (status IN ('active', 'completed'))` | Status barang (Aktif / Selesai) |
| `created_at` | `TIMESTAMPTZ` | `NOT NULL, DEFAULT now()` | Timestamp pembuatan laporan |
| `updated_at` | `TIMESTAMPTZ` | `NOT NULL, DEFAULT now()` | Timestamp pembaruan data terakhir |

---

## 4. Aturan Akses Database (Row Level Security - RLS)

Keamanan akses data ditegakkan 100% pada level database engine Supabase:

1. **SELECT (Baca Data):**
   - **Hak Akses:** Publik (Semua orang, baik tamu tanpa login maupun user terdaftar).
   - **Aturan RLS:** `USING (true)` — Seluruh laporan aktif maupun selesai dapat diakses publik demi transparansi informasi.
2. **INSERT (Buat Laporan Baru):**
   - **Hak Akses:** Hanya pengguna yang telah login (*authenticated*).
   - **Aturan RLS:** `WITH CHECK (auth.uid() = user_id)` — Pengguna hanya diizinkan mencantumkan `user_id` miliknya sendiri.
3. **UPDATE (Ubah / Tandai Selesai):**
   - **Hak Akses:** Hanya pemilik laporan asli.
   - **Aturan RLS:** `USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id)` — Pengguna lain otomatis ditolak (403).
4. **DELETE (Hapus Laporan):**
   - **Hak Akses:** Hanya pemilik laporan asli.
   - **Aturan RLS:** `USING (auth.uid() = user_id)` — Menjamin data pengguna A tidak dapat dihapus oleh pengguna B.

---

## 5. Cara Konfigurasi Aman (Environment Variables)

Kredensial proyek Supabase **dilarang keras ditulis di kode sumber (*hardcoded*)**. Aplikasi wajib mengonsumsi kredensial melalui flag kompilasi Flutter `--dart-define` atau berkas `.env` yang terabaikan oleh Git:

```dart
// Contoh Implementasi Inisialisasi Aman pada lib/core/config/supabase_config.dart
class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );
  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );
}
```

### Perintah Menjalankan Aplikasi Secara Aman:
```bash
flutter run --dart-define=SUPABASE_URL=https://xyz.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJhbGciOi...
```

---

## 6. Prosedur Rilis Aplikasi (Build Release & GitHub Releases)

Untuk menghasilkan binary produksi yang terverifikasi dan siap diinstal:

1. **Pemeriksaan Kualitas Kode Baseline:**
   ```bash
   flutter analyze
   flutter test
   ```
2. **Build APK Release Mandiri:**
   ```bash
   flutter build apk --release --split-per-abi \
     --dart-define=SUPABASE_URL="https://YOUR_PROJECT_ID.supabase.co" \
     --dart-define=SUPABASE_ANON_KEY="YOUR_PUBLIC_ANON_KEY"
   ```
3. **Publikasi ke GitHub Releases:**
   - Buat Git Tag rilis resmi (misal: `v1.0.0`):
     ```bash
     git tag -a v1.0.0 -m "Release FindIt MVP v1.0.0"
     git push origin v1.0.0
     ```
   - Unggah berkas binary `app-release.apk` hasil build di folder `build/app/outputs/flutter-apk/` ke menu **Releases** di GitHub repository `flutter_findlt` disertai catatan rilis (*changelog*).

---

## 7. Paket Dependensi yang Dibutuhkan (Minimalist Stack)

Sesuai aturan kerja efisiensi (*KISS & Minimal Dependencies*), proyek hanya mengadopsi 4 paket esensial:

| Nama Package | Versi Rekomendasi | Alasan Pemilihan & Kegunaan Teknis |
| :--- | :---: | :--- |
| **`provider`** | `^6.1.2` | State management standar resmi komunitas Flutter yang ringan, bebas boilerplate berlebih, dan mudah dipelihara. |
| **`supabase_flutter`** | `^2.8.0` | SDK resmi Supabase untuk menangani PostgreSQL client, Auth session, dan pengunggahan Storage secara terintegrasi. |
| **`intl`** | `^0.20.0` | Format tanggal & waktu kejadian (*incident_date*) sesuai lokalisasi Indonesia (misal: "28 Nov 2026, 14:30 WITA"). |
| **`image_picker`** | `^1.1.2` | Mengambil foto bukti barang secara langsung dari Kamera ponsel atau Galeri perangkat pengguna. |

---

## 8. Keputusan Teknis (ADR)

Berikut adalah 4 keputusan arsitektural utama (*Architecture Decision Records* mini) yang ditetapkan untuk menjaga keamanan, kesederhanaan, dan kemudahan pemeliharaan aplikasi FindIt:

| ID | Keputusan | Alasan | Konsekuensi |
| :--- | :--- | :--- | :--- |
| **K1** | **Otorisasi & Isolasi Data lewat RLS Supabase** | Penegakan keamanan wajib dilakukan di sisi backend PostgreSQL agar manipulasi dari luar aplikasi klien tetap tertolak. | Setiap tabel wajib memiliki policy RLS yang teruji (`auth.uid() = user_id` untuk tulis/ubah/hapus). |
| **K2** | **State Management menggunakan Provider** | Sederhana, didukung resmi oleh ekosistem Flutter, dan hemat *boilerplate* sehingga cocok untuk cakupan MVP. | Pengembang harus disiplin memisahkan logika bisnis di `Provider`/`Repository` dari widget UI. |
| **K3** | **Penyimpanan Kredensial via `--dart-define`** | Menghindari kebocoran *secret* / API Key di repositori Git publik (*zero-tolerance credential leakage*). | Aplikasi harus dijalankan dan di-*build* dengan menyertakan *environment flag* (`SUPABASE_URL` & `SUPABASE_ANON_KEY`). |
| **K4** | **Akses Publik *Read-Only* Tanpa Login** | Menurunkan *barrier to entry* bagi civitas kampus yang hanya ingin mengecek barang hilang atau temuan secara cepat. | Feed dan detail laporan dapat diakses publik tanpa token; hanya operasi tulis (`INSERT`/`UPDATE`/`DELETE`) yang mewajibkan autentikasi. |
