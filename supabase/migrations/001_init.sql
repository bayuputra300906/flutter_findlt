-- ====================================================================
-- Migration: 001_init.sql
-- Proyek: FindIt — Aplikasi Barang Hilang & Ditemukan
-- Deskripsi: Inisialisasi skema tabel reports dan penegakan Row Level Security (RLS)
-- ====================================================================

-- 1. Buat Tabel reports
CREATE TABLE IF NOT EXISTS public.reports (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    type VARCHAR(20) NOT NULL CHECK (type IN ('lost', 'found')),
    title VARCHAR(150) NOT NULL,
    category VARCHAR(50) NOT NULL,
    description TEXT NOT NULL,
    campus_location VARCHAR(100) NOT NULL,
    incident_date TIMESTAMPTZ NOT NULL,
    image_url TEXT NOT NULL,
    contact_phone VARCHAR(30) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'completed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- Indexing untuk optimasi query pencarian, filter kategori, dan riwayat laporan pengguna
CREATE INDEX IF NOT EXISTS idx_reports_status ON public.reports(status);
CREATE INDEX IF NOT EXISTS idx_reports_category ON public.reports(category);
CREATE INDEX IF NOT EXISTS idx_reports_type ON public.reports(type);
CREATE INDEX IF NOT EXISTS idx_reports_user_id ON public.reports(user_id);
CREATE INDEX IF NOT EXISTS idx_reports_created_at ON public.reports(created_at DESC);

-- 2. Aktifkan Row Level Security (RLS)
ALTER TABLE public.reports ENABLE ROW LEVEL SECURITY;

-- 3. Kebijakan Keamanan (Row Level Security Policies)

-- POLICY 1 (SELECT): Publik (semua pengunjung, baik anonim maupun login) dapat membaca seluruh laporan
CREATE POLICY "Allow public read access to all reports"
ON public.reports
FOR SELECT
USING (true);

-- POLICY 2 (INSERT): Hanya pengguna login yang dapat membuat laporan baru dengan mencantumkan UID mereka
CREATE POLICY "Allow authenticated users to insert their own reports"
ON public.reports
FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = user_id);

-- POLICY 3 (UPDATE): Hanya pemilik laporan (auth.uid() = user_id) yang dapat mengubah laporan miliknya
CREATE POLICY "Allow users to update their own reports"
ON public.reports
FOR UPDATE
TO authenticated
USING (auth.uid() = user_id)
WITH CHECK (auth.uid() = user_id);

-- POLICY 4 (DELETE): Hanya pemilik laporan (auth.uid() = user_id) yang dapat menghapus laporan miliknya
CREATE POLICY "Allow users to delete their own reports"
ON public.reports
FOR DELETE
TO authenticated
USING (auth.uid() = user_id);
