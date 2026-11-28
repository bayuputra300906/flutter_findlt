# PRODUCT REQUIREMENTS DOCUMENT (PRD) — FindIt
**Versi:** 1.0.0 (MVP) | **Platform:** Flutter & Supabase | **Tahap:** Perancangan Spesifikasi Sistem

---

## 1. Masalah dan Tujuan yang Bisa Diukur

### 1.1 Latar Belakang Masalah
Informasi kehilangan dan penemuan barang di lingkungan kampus saat ini terfragmentasi di berbagai kanal tidak resmi (grup WhatsApp, Instagram Story, dan mading fisik). Hal ini menyebabkan:
1. Informasi cepat tertimbun dan hilang dalam waktu < 24 jam.
2. Tidak adanya fitur pencarian terpusat berbasis kategori atau lokasi kampus.
3. Status barang tidak transparan (apakah sudah ditemukan/diambil atau masih hilang).
4. Tingginya risiko salah klaim akibat ketiadaan kontak langsung dan dokumentasi ciri khusus.

### 1.2 Tujuan yang Dapat Diukur (Measurable Objectives)
* **Efisiensi Pencarian:** Pengguna dapat menemukan atau memfilter laporan barang relevan dalam waktu **< 10 detik**.
* **Aksesibilitas Tanpa Hambatan:** **100% pengguna umum** dapat meninjau feed, detail barang, dan kontak pelapor tanpa kewajiban registrasi/login.
* **Integritas & Keamanan Data:** **0% insiden modifikasi tidak sah** (pelanggaran hak edit/hapus antar-pengguna) dengan proteksi Row Level Security (RLS) di backend Supabase.
* **Ketahanan Sistem (Resilience):** **0% aplikasi crash** saat kondisi jaringan terputus (*offline*) atau data kosong, dibuktikan dengan tampilnya pesan penanganan yang ramah pengguna.
* **Kecepatan Respons:** Waktu pemuatan daftar laporan dan pencarian lokal/remote berada di bawah **2,0 detik** pada koneksi internet stabil (4G/Wi-Fi).

---

## 2. Pengguna (User Persona)

| Atribut | Persona 1: Mahasiswa (Pelapor Kehilangan) | Persona 2: Petugas Keamanan / Civitas (Pelapor Temuan) | Persona 3: Mahasiswa / Pengunjung Umum (Pencari Informasi) |
| :--- | :--- | :--- | :--- |
| **Nama & Profil** | **Rian (20 th)**, Mahasiswa aktif dengan mobilitas kelas tinggi. | **Pak Joko (45 th)**, Petugas pos jaga / staf kampus yang mengamankan barang tertinggal. | **Siti (21 th)**, Mahasiswi yang melihat barang tertinggal atau sedang mencari barang miliknya. |
| **Kebutuhan** | Memposting laporan barang hilang lengkap dengan foto dan kontak WA secara cepat. | Mempublikasikan barang temuan agar pemilik sah segera datang mengambil. | Meninjau feed barang hilang/ditemukan dan mencari nama barang tanpa harus membuat akun. |
| **Frustrasi** | Pesan di grup WA angkatan cepat tertimbun obrolan lain; tidak ada yang merespons. | Bingung mengumumkan barang temuan fisik yang menumpuk di pos satpam. | Malas mendownload aplikasi jika dipaksa registrasi akun hanya untuk melihat sekilas. |

---

## 3. Scope Versi 1 (Cakupan Fitur)

### 3.1 Yang MASUK (In-Scope)
1. **Akses Publik (Tanpa Login):**
   - Melihat feed daftar laporan barang hilang (*Lost*) dan barang ditemukan (*Found*).
   - Melihat detail lengkap laporan (foto, nama barang, tipe, kategori, deskripsi ciri khusus, lokasi kampus, tanggal kejadian, status, dan nomor kontak pelapor).
   - Pencarian berdasarkan nama barang serta filter kategori dan lokasi kampus.
2. **Autentikasi Pengguna (Supabase Auth):**
   - Registrasi dan Login akun civitas akademika menggunakan Email dan Kata Sandi.
   - Sesi terproteksi untuk otorisasi aksi pelaporan.
3. **Manajemen Laporan (Pelapor Terotentikasi):**
   - Membuat laporan baru dengan data wajib: Tipe laporan (Hilang/Ditemukan), Nama barang, Kategori, Deskripsi ciri khusus, Lokasi di kampus, Tanggal kejadian, Unggah foto barang (Supabase Storage), dan Nomor kontak (WhatsApp/HP).
   - Melihat daftar laporan pribadi (*My Reports*).
   - Mengubah (edit) data laporan milik sendiri.
   - Menghapus (delete) laporan milik sendiri.
   - Mengubah status laporan dari **"Aktif"** menjadi **"Selesai"** (barang sudah kembali ke pemilik).
4. **Backend Security:** Penerapan Row Level Security (RLS) PostgreSQL pada Supabase.
5. **Penanganan Kasus Negatif:** Pesan informatif "Laporan tidak ditemukan" saat data/pencarian kosong dan penanganan status koneksi internet terputus secara anggun tanpa crash.

### 3.2 Yang TIDAK MASUK (Out-of-Scope)
* Obrolan langsung dalam aplikasi (*In-App Chat / Messaging*).
* Sistem pembayaran, transfer donasi, atau reward uang tebusan online.
* Pelacakan koordinat satelit GPS secara langsung (*Live Tracking GPS / Geofencing*).
* Verifikasi kecerdasan buatan otomatis (*AI Image Recognition / Auto-Matching*).

---

## 4. Non-Functional Requirements (NFR)

* **NFR-SEC (Keamanan & RLS):**
  - Seluruh operasi modifikasi tabel (INSERT, UPDATE, DELETE) dikontrol melalui PostgreSQL Row Level Security (RLS).
  - Kebijakan UPDATE dan DELETE hanya mengizinkan eksekusi jika `auth.uid() == user_id`. Pengguna lain atau pengguna tanpa token ditolak otomatis oleh backend (HTTP 403 / RLS policy violation).
* **NFR-REL (Keandalan / Reliability):**
  - Aplikasi menerapkan *global error boundary* dan pengecekan *network state*.
  - Jika internet terputus, aplikasi tidak boleh keluar paksa (*force close*), melainkan menampilkan banner/layar informatif koneksi terputus.
* **NFR-USE (Kemudahan Pakai / Usability):**
  - Alur akses publik tanpa halangan (0-click untuk melihat feed utama).
  - Formulir laporan memiliki validasi *client-side* instan pada seluruh field wajib sebelum pengiriman data.
* **NFR-PER (Performa):**
  - Waktu muat inisial (*initial load*) feed dan eksekusi query pencarian/filter di bawah **2 detik** pada jaringan 4G/Wi-Fi standar.
  - Kompresi gambar sisi klien sebelum pengunggahan foto ke storage untuk menghemat *bandwidth*.
* **NFR-PRI (Privasi):**
  - Nomor kontak pelapor hanya dipublikasikan untuk keperluan klaim barang sesuai persetujuan saat submit laporan.
  - Tidak ada pelacakan data lokasi latar belakang (*background location tracking*).

---

## 5. User Stories & Acceptance Criteria

### US01: Menjelajahi Feed Laporan (Akses Publik) — *[Sumber Insight: I-03]*
> **Sebagai** Pengguna Umum (Tamu/Civitas Kampus),  
> **Saya ingin** melihat feed daftar laporan barang hilang dan ditemukan tanpa harus mendaftar atau login,  
> **Agar** saya dapat mengetahui informasi barang hilang atau temuan di kampus secara langsung.

* **US01-AC1 (Pemuatan Data Berhasil):**
  * **Given** Pengguna membuka aplikasi FindIt tanpa melakukan login,
  * **When** Halaman beranda (feed) selesai dimuat,
  * **Then** Sistem menampilkan daftar kartu laporan aktif dengan informasi: foto barang, nama barang, tipe (Hilang/Ditemukan), kategori, lokasi kampus, dan label status "Aktif".
* **US01-AC2 (Feed Data Kosong):**
  * **Given** Belum ada laporan yang terdaftar di database,
  * **When** Pengguna membuka halaman feed,
  * **Then** Sistem menampilkan ilustrasi/pesan informatif *"Laporan tidak ditemukan"* dan tidak memunculkan layar putih kosong (*blank screen*).
* **US01-AC3 (Koneksi Internet Terputus):**
  * **Given** Perangkat pengguna tidak terhubung ke jaringan internet,
  * **When** Pengguna mengakses halaman feed atau mencoba menyegarkan (*refresh*) data,
  * **Then** Sistem menampilkan pesan peringatan ramah *"Koneksi internet terputus. Periksa jaringan Anda dan coba lagi"* tanpa terjadi *crash*.

---

### US02: Pencarian dan Filter Laporan (Akses Publik) — *[Sumber Insight: I-01, I-03]*
> **Sebagai** Pengguna Umum,  
> **Saya ingin** mencari laporan berdasarkan kata kunci nama barang serta memfilter berdasarkan kategori dan lokasi kampus,  
> **Agar** saya dapat menemukan barang spesifik dengan cepat tanpa menelusuri seluruh daftar.

* **US02-AC1 (Pencarian Ditemukan < 2 Detik):**
  * **Given** Pengguna berada pada kolom pencarian dan memasukkan nama barang (misal: "KTM"),
  * **When** Tombol cari ditekan atau teks dimasukkan,
  * **Then** Sistem menampilkan daftar laporan yang cocok dalam waktu kurang dari 2 detik.
* **US02-AC2 (Pencarian Tidak Menemukan Hasil):**
  * **Given** Pengguna memasukkan kata kunci atau filter kombinasi yang datanya tidak ada di sistem,
  * **When** Proses pencarian selesai dieksekusi,
  * **Then** Sistem menampilkan pesan informatif *"Laporan tidak ditemukan"*.

---

### US03: Melihat Detail Laporan dan Kontak (Akses Publik) — *[Sumber Insight: I-02, I-03]*
> **Sebagai** Pengguna Umum,  
> **Saya ingin** membuka halaman detail dari suatu laporan barang,  
> **Agar** saya dapat membaca deskripsi ciri khusus secara mendalam dan memperoleh nomor kontak pelapor untuk konfirmasi.

* **US03-AC1 (Tampilan Detail Lengkap):**
  * **Given** Pengguna memilih salah satu kartu laporan pada feed,
  * **When** Halaman detail laporan terbuka,
  * **Then** Sistem menampilkan seluruh data: foto resolusi penuh, nama barang, kategori, deskripsi ciri khusus, lokasi kampus, tanggal kejadian, status laporan, dan nomor kontak pelapor (WhatsApp/HP).
* **US03-AC2 (Penanganan Gagal Muat Detail):**
  * **Given** Pengguna membuka halaman detail saat jaringan tiba-tiba terputus,
  * **When** Data gagal ditarik dari server,
  * **Then** Sistem menampilkan notifikasi kesalahan koneksi dan menyediakan tombol *"Coba Lagi"* tanpa menutup aplikasi.

---

### US04: Autentikasi Akun Pelapor — *[Sumber Insight: I-02]*
> **Sebagai** Civitas Akademika,  
> **Saya ingin** membuat akun dan masuk menggunakan email serta kata sandi,  
> **Agar** saya memiliki hak akses resmi untuk mempublikasikan dan mengelola laporan barang.

* **US04-AC1 (Login Berhasil via Supabase Auth):**
  * **Given** Pengguna berada di layar Login dan menginputkan email serta password yang terdaftar,
  * **When** Pengguna menekan tombol "Masuk",
  * **Then** Supabase Auth memvalidasi token sesi pengguna, dan sistem mengalihkan tampilan ke halaman akun dengan status terautentikasi.
* **US04-AC2 (Validasi Kredensial Salah):**
  * **Given** Pengguna menginputkan kombinasi email atau password yang tidak cocok,
  * **When** Pengguna menekan tombol "Masuk",
  * **Then** Sistem menolak akses dan menampilkan pesan error *"Email atau kata sandi tidak valid"* secara aman.

---

### US05: Membuat Laporan Baru (Data Wajib Lengkap) — *[Sumber Insight: I-01, I-02]*
> **Sebagai** Pelapor yang telah login,  
> **Saya ingin** membuat laporan barang baru dengan mengunggah foto dan memasukkan seluruh rincian wajib,  
> **Agar** pengumuman barang hilang atau temuan saya segera terbit di feed kampus.

* **US05-AC1 (Pembuatan Laporan Berhasil):**
  * **Given** Pengguna telah login dan mengisi seluruh data wajib (Tipe: Hilang/Ditemukan, Nama Barang, Kategori, Deskripsi Ciri Khusus, Lokasi Kampus, Tanggal Kejadian, Foto Barang, dan Nomor Kontak),
  * **When** Pengguna menekan tombol "Kirim Laporan",
  * **Then** Foto terunggah ke Supabase Storage, data tersimpan di tabel database dengan status awal "Aktif", dan laporan langsung terlihat di urutan teratas feed.
* **US05-AC2 (Penolakan Form Tidak Lengkap):**
  * **Given** Pengguna mengosongkan salah satu data wajib (misalnya belum memilih foto atau nomor kontak kosong),
  * **When** Pengguna menekan tombol "Kirim Laporan",
  * **Then** Sistem membatalkan pengiriman, menandai field yang belum diisi dengan pesan peringatan *"Data wajib diisi"*, dan tidak membuat rekaman data di server.

---

### US06: Manajemen dan Otorisasi Laporan (Keamanan RLS) — *[Sumber Insight: I-01]*
> **Sebagai** Pembuat Laporan (Pengguna A),  
> **Saya ingin** mengedit, menghapus, atau mengubah status laporan saya menjadi "Selesai",  
> **Agar** status informasi barang selalu akurat dan terlindungi dari manipulasi pihak lain.

* **US06-AC1 (Pemilik Menandai Status Selesai):**
  * **Given** Pengguna A login dan membuka laporan yang dibuat oleh akunnya sendiri,
  * **When** Pengguna A menekan tombol aksi "Tandai Selesai",
  * **Then** Status laporan pada database berubah dari "Aktif" menjadi "Selesai", dan label status pada kartu laporan langsung diperbarui.
* **US06-AC2 (Penolakan Modifikasi Pengguna Lain - Uji RLS):**
  * **Given** Laporan dibuat oleh Pengguna A, dan Pengguna B login ke dalam sistem,
  * **When** Pengguna B berusaha mengirimkan request perubahan (edit/delete/update status) terhadap ID laporan milik Pengguna A,
  * **Then** Backend Supabase menolak operasi tersebut melalui aturan Row Level Security (RLS) dengan mengembalikan pesan penolakan akses (403 Forbidden), dan data asli milik Pengguna A tetap utuh tidak berubah.
