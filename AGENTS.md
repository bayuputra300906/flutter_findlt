# ATURAN KERJA AGEN AI (AI AGENT GOVERNANCE & PROTOCOLS)
**Proyek:** FindIt — Aplikasi Barang Hilang & Ditemukan  
**Status Dokumen:** Mengikat dan Wajib Dipatuhi oleh Seluruh Agen AI  
**Versi Dokumen:** 1.0.0 (Tahap 3A - Worksheet 11b)

---

## 1. Konteks Proyek & Dokumen Acuan

Agen AI wajib bekerja secara disiplin dengan berpijak pada hierarki dokumen acuan (*Single Source of Truth*) yang telah disepakati bersama Software Engineer (SE):

1. **`docs/PRD.md` (Product Requirements Document):** Acuan mutlak untuk batasan ruang lingkup (*scope*), kebutuhan fungsional (User Stories & Acceptance Criteria), dan NFR. Agen dilarang berinisiatif menambah fitur di luar PRD tanpa persetujuan eksplisit SE.
2. **`docs/ARCHITECTURE.md`:** Acuan struktur direktori, pola desain arsitektur (Clean / Feature-First Architecture), aliran data, dan integrasi backend.
3. **`docs/TASKS.md`:** Acuan urutan eksekusi tugas teknis, dependensi antar-modul, dan status penyelesaian tugas.

---

## 2. Protokol dan Cara Kerja Agen AI

Setiap instruksi dan eksekusi yang dijalankan oleh Agen AI wajib mengikuti prinsip-prinsip operasional berikut:

* **Satu Task Per Perintah (Atomic Task Execution):** Kerjakan satu tugas teknis terisolasi dalam satu waktu sesuai ID tugas yang diinstruksikan. Jangan menggabungkan beberapa tugas yang tidak saling terkait.
* **Disiplin Batas File (*Scope Boundary*):** Dilarang keras memodifikasi file di luar lingkup tugas yang sedang dikerjakan. Setiap modifikasi harus dapat dipertanggungjawabkan keterkaitannya dengan task aktif.
* **Perencanaan Sebelum Eksekusi Besar (*Plan-Before-Code*):** Untuk perubahan arsitektural atau pembuatan modul baru, agen wajib menyusun ringkasan rencana perubahan dan meminta konfirmasi SE sebelum menulis kode.
* **Prinsip Kesederhanaan (*KISS & YAGNI*):** Pilih solusi implementasi yang paling sederhana, mudah dibaca, dan mudah dirawat. Hindari *over-engineering* atau abstraksi berlebihan yang belum dibutuhkan pada Versi 1.
* **Kontrol Dependensi Ketat:** Dilarang menambah package atau library Flutter (`pubspec.yaml`) baru tanpa izin tertulis dari Software Engineer.

---

## 3. Standar Tumpukan Teknologi (Tech Stack)

Aplikasi **FindIt** dibangun secara konsisten menggunakan standar teknologi resmi berikut:

* **Framework Utama:** Flutter (Dart SDK sesuai batas `pubspec.yaml`).
* **State Management:** **`Provider`** (ChangeNotifierProvider, Consumer) sebagai arsitektur manajemen state reaktif yang teruji dan ringan.
* **Backend as a Service (BaaS):** **`Supabase`**
  * **Database:** PostgreSQL (Relational schema).
  * **Authentication:** Supabase Auth (Email & Password).
  * **Media Storage:** Supabase Storage Bucket (Penyimpanan foto barang).

---

## 4. Aturan Keamanan Mutlak (Zero-Tolerance Security Rules)

Kegagalan mematuhi aspek keamanan akan membatalkan status kelulusan tugas secara langsung:

1. **Anti-Leakage Kredensial:** Dilarang keras menuliskan API Key, token otentikasi, kata sandi, atau URL privat di dalam kode sumber (*hardcoded*) maupun riwayat *commit* Git. Seluruh variabel sensitif wajib dibaca via environment variables (`.env`) yang telah diabaikan oleh `.gitignore`.
2. **Larangan `service_role` Key:** Kunci `service_role` Supabase memiliki akses *bypass* keamanan database dan **TIDAK PERNAH boleh dimasukkan ke dalam kode aplikasi client (Flutter)**. Client hanya boleh menggunakan `anon key` publik.
3. **Penegakan Hak Akses di Backend (Row Level Security / RLS):**
   * Isolasi data dan hak akses antar-pengguna wajib ditegakkan secara mutlak melalui **RLS** di level PostgreSQL Supabase, bukan sekadar validasi tampilan *frontend*.
   * Pengguna B dilarang dapat mengubah (*update*) atau menghapus (*delete*) data milik Pengguna A dalam kondisi apa pun.

---

## 5. Konvensi dan Tata Kelola Git

* **Satu Task, Satu Commit (*Atomic Commit*):** Setiap penyelesaian satu task ID wajib diiringi dengan satu *commit* Git yang rapi.
* **Format Pesan Commit:** Pesan commit wajib mencantumkan ID task yang bersangkutan:
  ```text
  T<ID>: <deskripsi singkat tindakan imperatif>
  ```
  *Contoh:*
  * `T01: setup initial feature structure and theme configuration`
  * `T02: implement feed screen with lost and found toggle`
  * `T03: integrate supabase auth login and register flow`

---

## 6. Kriteria Selesai (Definition of Done - DoD)

Suatu tugas teknis baru dinyatakan selesai (*DONE*) jika dan hanya jika memenuhi empat pilar checklist berikut:

- [ ] **Clean Analysis:** Perintah `flutter analyze` dieksekusi dan menghasilkan **0 issues / warnings** (bebas error kompilasi dan linting).
- [ ] **Passing Tests:** Perintah `flutter test` dijalankan dan seluruh unit/widget test yang relevan **100% lulus (passed)**.
- [ ] **Runtime Verification:** Kode terverifikasi dapat dikompilasi dan dijalankan tanpa terjadi *runtime crash*.
- [ ] **Laporan Pengujian Terbuka (Transparency Report):** Agen AI wajib secara jujur melaporkan skenario apa saja yang telah berhasil diuji dan **apa saja yang belum sempat diuji** (misalnya pengujian pada perangkat fisik tertentu, kasus koneksi *throttling*, dsb.).

---

## 7. Identitas Pengembang (Wajib Tercantum pada Aplikasi)

Sebagai pemenuhan standar portofolio akademik dan orisinalitas karya, Agen AI wajib memastikan identitas pengembang tercantum secara permanen dan jelas pada antarmuka aplikasi di **Halaman Info / About / Profil**:

* **NIM:** `2415051105`
* **Nama Lengkap:** `Gede Bayu Putra Darmawan`
* **Peran:** Lead Developer / Software Engineer Proyek FindIt

---
*Dokumen ini berlaku efektif sejak tanggal diterbitkan dan menjadi acuan operasional bagi setiap interaksi agen AI pada repositori FindIt.*
