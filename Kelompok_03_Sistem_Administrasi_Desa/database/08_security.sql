-- ============================================================================
-- File        : 08_security.sql
-- Project     : Sistem Administrasi Desa - Kelompok 3
-- Deskripsi   : Setup role & hak akses (RBAC) sesuai checklist keamanan 10.1.
--               Catatan: Rencana keamanan penuh disempurnakan di Minggu 15.
--               Tidak ada password atau credential yang disimpan di script ini.
-- ============================================================================

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'desa_admin') THEN
    CREATE ROLE desa_admin NOLOGIN;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'desa_petugas') THEN
    CREATE ROLE desa_petugas NOLOGIN;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'desa_viewer') THEN
    CREATE ROLE desa_viewer NOLOGIN;
  END IF;
END $$;

-- 1. desa_admin: semua hak atas schema desa
GRANT ALL PRIVILEGES ON SCHEMA desa TO desa_admin;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA desa TO desa_admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA desa TO desa_admin;

-- 2. desa_petugas: SELECT pada warga dan kartu_keluarga;
--                  SELECT, INSERT, UPDATE pada permohonan_surat dan pengaduan_warga
REVOKE ALL ON SCHEMA desa FROM desa_petugas;
REVOKE ALL ON ALL TABLES IN SCHEMA desa FROM desa_petugas;
GRANT USAGE ON SCHEMA desa TO desa_petugas;
GRANT SELECT ON desa.warga, desa.kartu_keluarga TO desa_petugas;
GRANT SELECT, INSERT, UPDATE ON desa.permohonan_surat, desa.pengaduan_warga TO desa_petugas;
GRANT USAGE, SELECT ON SEQUENCE
  desa.permohonan_surat_id_permohonan_seq,
  desa.pengaduan_warga_id_pengaduan_seq
  TO desa_petugas;

-- 3. desa_viewer: hanya SELECT pada seluruh tabel di schema desa
REVOKE ALL ON SCHEMA desa FROM desa_viewer;
REVOKE ALL ON ALL TABLES IN SCHEMA desa FROM desa_viewer;
GRANT USAGE ON SCHEMA desa TO desa_viewer;
GRANT SELECT ON ALL TABLES IN SCHEMA desa TO desa_viewer;
