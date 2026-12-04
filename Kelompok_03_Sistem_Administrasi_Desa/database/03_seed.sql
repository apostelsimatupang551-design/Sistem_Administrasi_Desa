-- ============================================================================
-- File        : 03_seed.sql
-- Project     : Sistem Administrasi Desa - Kelompok 3
-- Koordinator : Stefanie Nurhaini Harianja (41425014)
-- Deskripsi   : Seed data awal (idempoten dengan TRUNCATE ... RESTART IDENTITY).
--               Menggunakan penulisan eksplisit desa.<nama_tabel>.
--               Jumlah data baseline: 4 dusun, 100 KK, 300 warga,
--               500 permohonan surat, 60 penerima bantuan.
-- ============================================================================

SET search_path = desa;

TRUNCATE
    desa.penerima_bantuan,
    desa.program_bantuan,
    desa.pengaduan_warga,
    desa.permohonan_surat,
    desa.jenis_surat,
    desa.perangkat_desa,
    desa.mutasi_penduduk,
    desa.warga,
    desa.kartu_keluarga,
    desa.dusun
RESTART IDENTITY CASCADE;

-- 1. Data Dusun (4 baris)
INSERT INTO desa.dusun (nama_dusun, kepala_dusun) VALUES
    ('Dusun I', 'Pak Sinaga'),
    ('Dusun II', 'Pak Siregar'),
    ('Dusun III', 'Pak Manurung'),
    ('Dusun IV', 'Pak Tambunan');

-- 2. Data Kartu Keluarga (100 baris)
INSERT INTO desa.kartu_keluarga (no_kk, id_dusun, alamat)
SELECT '1207' || lpad(i::text, 12, '0'),
       (i % 4) + 1,
       'Jl. Desa No. ' || i
FROM generate_series(1, 100) i;

-- 3. Data Warga (300 baris: 100 KK x 3 anggota)
INSERT INTO desa.warga (nik, nama, jenis_kelamin, tanggal_lahir, id_kk, hubungan_keluarga)
SELECT '1207' || lpad((i * 10 + g)::text, 12, '0'),
       'Warga ' || i || '-' || g,
       CASE
           WHEN g = 1 THEN 'L'
           WHEN g = 2 THEN 'P'
           WHEN i % 2 = 0 THEN 'L'
           ELSE 'P'
       END,
       CASE g
           WHEN 1 THEN DATE '1975-01-01'
           WHEN 2 THEN DATE '1978-01-01'
           ELSE DATE '2005-01-01'
       END + (i * 13 % 1500),
       i,
       CASE g
           WHEN 1 THEN 'Kepala Keluarga'
           WHEN 2 THEN 'Istri'
           ELSE 'Anak'
       END
FROM generate_series(1, 100) i,
     generate_series(1, 3) g;

-- 4. Data Mutasi Penduduk (100 baris kelahiran untuk Anak)
INSERT INTO desa.mutasi_penduduk (id_warga, jenis_mutasi, tanggal_mutasi)
SELECT id_warga, 'Lahir', tanggal_lahir
FROM desa.warga
WHERE hubungan_keluarga = 'Anak';

-- 5. Data Perangkat Desa (5 baris)
INSERT INTO desa.perangkat_desa (nama, jabatan) VALUES
    ('Bapak A', 'Kepala Desa'),
    ('Ibu B', 'Sekretaris Desa'),
    ('Bapak C', 'Kaur Pemerintahan'),
    ('Ibu D', 'Kaur Umum'),
    ('Bapak E', 'Kasi Pelayanan');

-- 6. Data Jenis Surat (4 baris)
INSERT INTO desa.jenis_surat (kode, nama_surat) VALUES
    ('SKD', 'Surat Keterangan Domisili'),
    ('SKTM', 'Surat Keterangan Tidak Mampu'),
    ('SKU', 'Surat Keterangan Usaha'),
    ('SPK', 'Surat Pengantar KTP');

-- 7. Data Permohonan Surat (500 baris)
INSERT INTO desa.permohonan_surat (
    nomor_surat, id_warga, id_jenis, id_perangkat,
    tanggal_pengajuan, tanggal_terbit, status, data_tambahan
)
SELECT CASE
           WHEN st IN ('Disetujui', 'Selesai')
           THEN 'S/' || ((i % 4) + 1) || '/' || i || '/2026'
       END,
       (i % 300) + 1,
       (i % 4) + 1,
       CASE
           WHEN st IN ('Disetujui', 'Selesai') THEN (i % 5) + 1
       END,
       DATE '2026-01-01' + (i % 300),
       CASE
           WHEN st IN ('Disetujui', 'Selesai')
           THEN DATE '2026-01-01' + (i % 300) + 2
       END,
       st,
       jsonb_build_object('keperluan', 'Administrasi')
FROM (
    SELECT i,
           CASE i % 5
               WHEN 0 THEN 'Diajukan'
               WHEN 1 THEN 'Diproses'
               WHEN 2 THEN 'Disetujui'
               WHEN 3 THEN 'Ditolak'
               ELSE 'Selesai'
           END AS st
    FROM generate_series(1, 500) i
) s;

-- 8. Data Pengaduan Warga (30 baris)
INSERT INTO desa.pengaduan_warga (id_warga, judul, isi)
SELECT i, 'Pengaduan ' || i, 'Isi pengaduan nomor ' || i
FROM generate_series(1, 30) i;

-- 9. Data Program Bantuan (3 baris)
INSERT INTO desa.program_bantuan (nama_program, tahun, nominal) VALUES
    ('BLT Dana Desa', 2026, 300000),
    ('Bantuan Sembako', 2026, 150000),
    ('PKH Desa', 2026, 500000);

-- 10. Data Penerima Bantuan (60 baris)
INSERT INTO desa.penerima_bantuan (id_program, id_kk)
SELECT (i % 3) + 1, i
FROM generate_series(1, 60) i;
