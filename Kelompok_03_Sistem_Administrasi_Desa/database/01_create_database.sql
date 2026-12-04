-- ============================================================================
-- File        : 01_create_database.sql
-- Project     : Sistem Administrasi Desa - Kelompok 3
-- Mata Kuliah : Sistem Basis Data (4142103) - D4 TRPL - TA 2026/2027
-- Koordinator : Grace Yulia Sidabutar (41425053)
-- Deskripsi   : Membuat database awal sbd_desa.
-- Catatan     : Jalankan file ini saat terkoneksi ke database default (postgres),
--               lalu sambungkan ke database sbd_desa sebelum menjalankan 02_schema.sql.
-- ============================================================================

-- Jika ingin mengulang dari awal secara manual, jalankan perintah berikut terlebih dahulu:
-- DROP DATABASE IF EXISTS sbd_desa;

CREATE DATABASE sbd_desa
  WITH ENCODING = 'UTF8';
