-- ============================================================================
-- File        : 04_queries.sql
-- Project     : Sistem Administrasi Desa - Kelompok 3
-- Koordinator : Apostel Mangara Simatupang (41425010)
-- Deskripsi   : Query baseline per modul dan query performance baseline (Minggu 13).
--               Menggunakan penulisan eksplisit desa.<nama_tabel>.
-- ============================================================================

SET search_path = desa;

-- ============================================================================
-- BAGIAN A: QUERY BASELINE PER MODUL (1 query per anggota)
-- ============================================================================

-- 1. Modul Wilayah & KK (Grace Yulia Sidabutar)
--    Menampilkan jumlah Kartu Keluarga per dusun.
SELECT d.id_dusun,
       d.nama_dusun,
       d.kepala_dusun,
       COUNT(kk.id_kk) AS jumlah_kk
FROM desa.dusun d
LEFT JOIN desa.kartu_keluarga kk ON kk.id_dusun = d.id_dusun
GROUP BY d.id_dusun, d.nama_dusun, d.kepala_dusun
ORDER BY d.id_dusun;

-- 2. Modul Warga & Mutasi (Deanissa Margareth Sitorus)
--    Menampilkan daftar warga beserta nomor KK dan jumlah catatan mutasinya.
SELECT w.id_warga,
       w.nik,
       w.nama,
       kk.no_kk,
       w.hubungan_keluarga,
       w.status,
       COUNT(m.id_mutasi) AS jumlah_mutasi
FROM desa.warga w
JOIN desa.kartu_keluarga kk ON kk.id_kk = w.id_kk
LEFT JOIN desa.mutasi_penduduk m ON m.id_warga = w.id_warga
GROUP BY w.id_warga, w.nik, w.nama, kk.no_kk, w.hubungan_keluarga, w.status
ORDER BY w.id_warga
LIMIT 20;

-- 3. Modul Perangkat & Jenis Surat (Stefanie Nurhaini Harianja)
--    Rekap permohonan surat per jenis surat dan statusnya.
SELECT js.kode,
       js.nama_surat,
       ps.status,
       COUNT(ps.id_permohonan) AS total_permohonan
FROM desa.jenis_surat js
LEFT JOIN desa.permohonan_surat ps ON ps.id_jenis = js.id_jenis
GROUP BY js.kode, js.nama_surat, ps.status
ORDER BY js.kode, ps.status;

-- 4. Modul Layanan Surat (Apostel Mangara Simatupang)
--    Daftar permohonan surat yang masih aktif diproses beserta nama pemohon.
SELECT ps.id_permohonan,
       w.nama AS nama_pemohon,
       js.kode AS jenis_surat,
       ps.tanggal_pengajuan,
       ps.status,
       ps.data_tambahan ->> 'keperluan' AS keperluan
FROM desa.permohonan_surat ps
JOIN desa.warga w ON w.id_warga = ps.id_warga
JOIN desa.jenis_surat js ON js.id_jenis = ps.id_jenis
WHERE ps.status IN ('Diajukan', 'Diproses')
ORDER BY ps.tanggal_pengajuan, ps.id_permohonan
LIMIT 20;

-- 5. Modul Bantuan Sosial (Alusan Franciscus Simanjuntak)
--    Rekap jumlah KK penerima dan total penyaluran per program bantuan.
SELECT pb_prog.nama_program,
       pb_prog.tahun,
       pb_prog.nominal,
       COUNT(pb.id_penerima) AS jumlah_kk_penerima,
       COUNT(pb.id_penerima) * pb_prog.nominal AS total_penyaluran
FROM desa.program_bantuan pb_prog
LEFT JOIN desa.penerima_bantuan pb ON pb.id_program = pb_prog.id_program
GROUP BY pb_prog.id_program, pb_prog.nama_program, pb_prog.tahun, pb_prog.nominal
ORDER BY pb_prog.tahun DESC, pb_prog.nama_program;

-- ============================================================================
-- BAGIAN B: PERFORMANCE BASELINE (Minggu 13 - sebelum index tambahan)
-- ============================================================================

-- Q1: cari warga berdasarkan nama
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM desa.warga
WHERE nama LIKE 'Warga 5-%';

-- Q2: surat berdasarkan status dan rentang tanggal
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM desa.permohonan_surat
WHERE status = 'Diproses'
  AND tanggal_pengajuan BETWEEN '2026-03-01' AND '2026-06-30';

-- Q3: rekap penerima bantuan per dusun
EXPLAIN (ANALYZE, BUFFERS)
SELECT d.nama_dusun,
       COUNT(*) AS jml_penerima
FROM desa.penerima_bantuan pb
JOIN desa.kartu_keluarga k ON k.id_kk = pb.id_kk
JOIN desa.dusun d ON d.id_dusun = k.id_dusun
GROUP BY d.nama_dusun;
