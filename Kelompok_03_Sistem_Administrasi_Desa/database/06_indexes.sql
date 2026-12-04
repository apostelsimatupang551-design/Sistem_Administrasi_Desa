-- ============================================================================
-- File        : 06_indexes.sql
-- Project     : Sistem Administrasi Desa - Kelompok 3
-- Deskripsi   : Placeholder untuk optimasi index (dikerjakan di Minggu 14-15)
--               setelah pengukuran performance baseline Minggu 13 selesai.
--               Catatan: Partial unique index uq_kepala_per_kk sudah dibuat di
--               02_schema.sql untuk menegakkan Aturan Bisnis 2.
-- ============================================================================

SET search_path = desa;

-- Rencana Index Optimasi (Minggu 14-15, setelah baseline EXPLAIN ANALYZE):
-- 1. Index pola prefix nama warga (text_pattern_ops / trigram) untuk Q1
-- 2. Composite index permohonan_surat(status, tanggal_pengajuan) untuk Q2
-- 3. Index FK penerima_bantuan(id_kk) & kartu_keluarga(id_dusun) untuk Q3
-- 4. GIN index pada permohonan_surat(data_tambahan) untuk query JSONB

SELECT '06_indexes.sql: baseline tanpa index tambahan (optimasi di Minggu 14-15)' AS info;
