# RINGKASAN RISET & INSIGHT PENGGUNA (L1) — FindIt
**Konteks:** Studi lapangan singkat (wawancara mahasiswa, observasi pos keamanan, dan survei pengguna kampus) sebagai dasar perancangan fitur FindIt v1.0.0.

---

## Ringkasan Temuan Utama

| Kode | Insight Lapangan | Sumber Data | Implikasi Fitur (PRD) |
| :--- | :--- | :--- | :--- |
| **I-01** | **Informasi barang hilang di WhatsApp cepat tertimbun percakapan kuliah.** Mahasiswa mengeluhkan pengumuman kehilangan di grup angkatan tenggelam dalam hitungan jam dan sulit dilacak ulang statusnya. | Wawancara Mahasiswa (`W-R1`) | Feed terpusat kronologis, pencarian kata kunci & filter kategori/lokasi, serta pemisahan status *Aktif* dan *Selesai* (`US02`, `US05`, `US06`). |
| **I-02** | **Pos satpam/security kesulitan mencatat ciri khusus barang temuan fisik.** Pencatatan manual di buku tamu tidak memuat foto maupun detail visual, sehingga rawan salah klaim saat pemilik datang. | Observasi Pos Jaga (`OBS-01`) | Formulir pelaporan terstruktur 8 field wajib (foto barang, deskripsi ciri khusus, kategori, lokasi, tanggal, dan kontak WA) serta tampilan detail lengkap (`US03`, `US04`, `US05`). |
| **I-03** | **Kebutuhan melihat barang tanpa registrasi akun untuk cek sekilas.** Pengguna umum enggan memakai aplikasi jika dipaksa membuat akun hanya untuk memeriksa apakah barangnya ada di daftar temuan. | Survei Pengguna (`S-01`) | Akses publik *read-only* 0-click untuk menjelajah feed, mencari barang, dan melihat detail kontak pelapor tanpa login (`US01`, `US02`, `US03`). |

---

## Matriks Keterlacakan (*Traceability*) Insight → User Story

* **I-01** → **US02** (Pencarian & Filter), **US05** (Buat Laporan Terstruktur), **US06** (Kelola & Tandai Selesai).
* **I-02** → **US03** (Detail Ciri Khusus & Kontak), **US04** (Akun Pelapor Resmi), **US05** (Form 8 Field + Foto).
* **I-03** → **US01** (Feed Publik Tanpa Login), **US02** (Cari & Filter Publik), **US03** (Lihat Detail Publik).
