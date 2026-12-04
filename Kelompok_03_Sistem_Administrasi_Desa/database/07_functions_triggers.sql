-- ============================================================================
-- File        : 07_functions_triggers.sql
-- Project     : Sistem Administrasi Desa - Kelompok 3
-- Deskripsi   : Placeholder untuk Functions & Triggers (dikerjakan di Minggu 14).
--               Aman dijalankan secara berurutan pada baseline Minggu 13.
-- ============================================================================

SET search_path = desa;

-- Rencana Functions & Triggers (Minggu 14):
-- 1. Aturan Bisnis 6: Trigger BEFORE INSERT pada permohonan_surat untuk
--    memastikan hanya warga berstatus 'Aktif' yang boleh mengajukan surat.
-- 2. Aturan Bisnis 7: Trigger BEFORE UPDATE pada permohonan_surat untuk
--    menjaga transisi status berurutan:
--    Diajukan -> Diproses -> Disetujui/Ditolak -> Selesai.

SELECT '07_functions_triggers.sql: baseline placeholder (implementasi penuh di Minggu 14)' AS info;
