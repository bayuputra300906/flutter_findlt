# FindIt — Aplikasi Barang Hilang & Ditemukan Kampus

Aplikasi pelaporan dan pencarian barang hilang & barang ditemukan berbasis Flutter untuk civitas akademika kampus.

---

## Identitas Pengembang
* **NIM:** `2415051105`
* **Nama Lengkap:** `Gede Bayu Putra Darmawan`
* **Peran:** Lead Developer / Software Engineer

---

## Konfigurasi Aman Supabase & Menjalankan Aplikasi

Aplikasi FindIt menerapkan standar keamanan tanpa kredensial hardcoded (*Zero-Leakage Policy*). Nilai `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dibaca melalui parameter kompilasi `--dart-define`.

### 1. Menjalankan Aplikasi dalam Mode Demo / Standalone (Tanpa Koneksi Cloud)
Jika belum menghubungkan ke proyek Supabase aktif, Anda dapat langsung menjalankan aplikasi secara lokal dengan data sampel otomatis:
```bash
flutter run
```

### 2. Menjalankan Aplikasi dengan Kredensial Supabase Asli
Gunakan perintah dengan flag `--dart-define` berikut di Terminal Anda:
```bash
flutter run \
  --dart-define=SUPABASE_URL="https://YOUR_PROJECT_REF.supabase.co" \
  --dart-define=SUPABASE_ANON_KEY="YOUR_PUBLIC_ANON_KEY"
```

> [!IMPORTANT]
> **Larangan Keamanan:** Jangan pernah menggunakan `service_role` key pada client Flutter. Hanya gunakan `anon` key publik dari dashboard Supabase Anda. Kredensial sensitif telah diabaikan dari pelacakan Git melalui `.gitignore`.

---

## Panduan Perintah Build Release APK

Untuk mengompilasi binary APK release siap distribusi:
```bash
flutter build apk --release --split-per-abi \
  --dart-define=SUPABASE_URL="https://YOUR_PROJECT_REF.supabase.co" \
  --dart-define=SUPABASE_ANON_KEY="YOUR_PUBLIC_ANON_KEY"
```
Berkas APK akan berada pada direktori:
`build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk`
`build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`
