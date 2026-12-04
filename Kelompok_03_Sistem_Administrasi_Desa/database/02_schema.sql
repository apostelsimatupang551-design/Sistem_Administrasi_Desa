-- ============================================================================
-- File        : 02_schema.sql
-- Project     : Sistem Administrasi Desa - Kelompok 3
-- Koordinator : Deanissa Margareth Sitorus (41425011)
-- Deskripsi   : Schema awal (10 tabel) pada schema desa beserta constraint.
--               Menggunakan penulisan eksplisit desa.<nama_tabel> agar aman
--               dijalankan per blok maupun seluruh file di psql / pgAdmin.
--               Jalankan setelah terkoneksi ke database sbd_desa.
-- ============================================================================

DROP SCHEMA IF EXISTS desa CASCADE;
CREATE SCHEMA desa;
SET search_path = desa;

 
-- Modul Wilayah & KK (Grace Yulia Sidabutar - 41425053)
CREATE TABLE desa.dusun (
    id_dusun     SERIAL PRIMARY KEY,
    nama_dusun   VARCHAR(50) NOT NULL UNIQUE,
    kepala_dusun VARCHAR(100)
);

CREATE TABLE desa.kartu_keluarga (
    id_kk    SERIAL PRIMARY KEY,
    no_kk    VARCHAR(16) NOT NULL UNIQUE CHECK (no_kk ~ '^[0-9]{16}$'),
    id_dusun INT NOT NULL REFERENCES desa.dusun(id_dusun),
    alamat   TEXT NOT NULL
);

 
-- Modul Warga & Mutasi (Deanissa Margareth Sitorus - 41425011)
CREATE TABLE desa.warga (
    id_warga          SERIAL PRIMARY KEY,
    nik               VARCHAR(16) NOT NULL UNIQUE CHECK (nik ~ '^[0-9]{16}$'),
    nama              VARCHAR(100) NOT NULL,
    jenis_kelamin     CHAR(1) NOT NULL CHECK (jenis_kelamin IN ('L', 'P')),
    tanggal_lahir     DATE NOT NULL CHECK (tanggal_lahir <= CURRENT_DATE),
    id_kk             INT NOT NULL REFERENCES desa.kartu_keluarga(id_kk),
    hubungan_keluarga VARCHAR(20) NOT NULL
        CHECK (hubungan_keluarga IN ('Kepala Keluarga', 'Istri', 'Anak', 'Lainnya')),
    status            VARCHAR(10) NOT NULL DEFAULT 'Aktif'
        CHECK (status IN ('Aktif', 'Meninggal', 'Pindah'))
);

-- Aturan bisnis 2: satu kepala keluarga per KK
CREATE UNIQUE INDEX uq_kepala_per_kk
    ON desa.warga(id_kk)
    WHERE hubungan_keluarga = 'Kepala Keluarga';

CREATE TABLE desa.mutasi_penduduk (
    id_mutasi      SERIAL PRIMARY KEY,
    id_warga       INT NOT NULL REFERENCES desa.warga(id_warga),
    jenis_mutasi   VARCHAR(15) NOT NULL
        CHECK (jenis_mutasi IN ('Lahir', 'Meninggal', 'Pindah Keluar', 'Pindah Masuk')),
    tanggal_mutasi DATE NOT NULL DEFAULT CURRENT_DATE,
    keterangan     TEXT
);


-- Modul Perangkat & Jenis Surat (Stefanie Nurhaini Harianja - 41425014)
CREATE TABLE desa.perangkat_desa (
    id_perangkat SERIAL PRIMARY KEY,
    nama         VARCHAR(100) NOT NULL,
    jabatan      VARCHAR(50) NOT NULL,
    status_aktif BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE desa.jenis_surat (
    id_jenis   SERIAL PRIMARY KEY,
    kode       VARCHAR(10) NOT NULL UNIQUE,
    nama_surat VARCHAR(100) NOT NULL
);


-- Modul Layanan Surat (Apostel Mangara Simatupang - 41425010)
CREATE TABLE desa.permohonan_surat (
    id_permohonan     SERIAL PRIMARY KEY,
    nomor_surat       VARCHAR(30),
    id_warga          INT NOT NULL REFERENCES desa.warga(id_warga),
    id_jenis          INT NOT NULL REFERENCES desa.jenis_surat(id_jenis),
    id_perangkat      INT REFERENCES desa.perangkat_desa(id_perangkat),
    tanggal_pengajuan DATE NOT NULL DEFAULT CURRENT_DATE,
    tanggal_terbit    DATE,
    status            VARCHAR(10) NOT NULL DEFAULT 'Diajukan'
        CHECK (status IN ('Diajukan', 'Diproses', 'Disetujui', 'Ditolak', 'Selesai')),
    data_tambahan     JSONB NOT NULL DEFAULT '{}',
    UNIQUE (id_jenis, nomor_surat),
    CHECK (tanggal_terbit IS NULL OR tanggal_terbit >= tanggal_pengajuan)
);

CREATE TABLE desa.pengaduan_warga (
    id_pengaduan SERIAL PRIMARY KEY,
    id_warga     INT NOT NULL REFERENCES desa.warga(id_warga),
    judul        VARCHAR(150) NOT NULL,
    isi          TEXT NOT NULL,
    tanggal      DATE NOT NULL DEFAULT CURRENT_DATE,
    status       VARCHAR(10) NOT NULL DEFAULT 'Baru'
        CHECK (status IN ('Baru', 'Ditangani', 'Selesai'))
);

 
-- Modul Bantuan Sosial (Alusan Franciscus Simanjuntak - 41425040)
CREATE TABLE desa.program_bantuan (
    id_program   SERIAL PRIMARY KEY,
    nama_program VARCHAR(100) NOT NULL,
    tahun        INT NOT NULL,
    nominal      NUMERIC(12, 2) NOT NULL CHECK (nominal > 0),
    UNIQUE (nama_program, tahun)
);

CREATE TABLE desa.penerima_bantuan (
    id_penerima    SERIAL PRIMARY KEY,
    id_program     INT NOT NULL REFERENCES desa.program_bantuan(id_program),
    id_kk          INT NOT NULL REFERENCES desa.kartu_keluarga(id_kk),
    tanggal_terima DATE NOT NULL DEFAULT CURRENT_DATE,
    UNIQUE (id_program, id_kk) -- Aturan bisnis 5
);
