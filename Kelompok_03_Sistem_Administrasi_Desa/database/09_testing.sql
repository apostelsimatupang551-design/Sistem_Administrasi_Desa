-- ============================================================================
-- File        : 09_testing.sql
-- Project     : Sistem Administrasi Desa - Kelompok 3
-- Deskripsi   : Verifikasi 10 test case sesuai checklist bagian 10.2.
-- Prasyarat   : Jalankan setelah 02_schema.sql, 03_seed.sql, dan 08_security.sql.
-- ============================================================================

SET search_path = desa;

-- ----------------------------------------------------------------------------
-- Test 1: Insert warga valid -> Berhasil (Normal)
-- ----------------------------------------------------------------------------
DO $$
DECLARE
    v_id INT;
BEGIN
    INSERT INTO desa.warga (nik, nama, jenis_kelamin, tanggal_lahir, id_kk, hubungan_keluarga)
    VALUES ('1207999999990001', 'Warga Uji Valid', 'L', DATE '2000-01-15', 1, 'Lainnya')
    RETURNING id_warga INTO v_id;

    DELETE FROM desa.warga WHERE id_warga = v_id;
    RAISE NOTICE 'TEST 01 [Normal - Insert warga valid]: PASS (berhasil insert & cleanup id_warga=%)', v_id;
END $$;

-- ----------------------------------------------------------------------------
-- Test 2: Insert warga dengan NIK duplikat -> Ditolak UNIQUE (Duplikasi)
-- ----------------------------------------------------------------------------
DO $$
DECLARE
    v_nik VARCHAR(16);
BEGIN
    SELECT nik INTO v_nik FROM desa.warga LIMIT 1;
    BEGIN
        INSERT INTO desa.warga (nik, nama, jenis_kelamin, tanggal_lahir, id_kk, hubungan_keluarga)
        VALUES (v_nik, 'Warga Duplikat NIK', 'L', DATE '1999-05-10', 1, 'Lainnya');
        RAISE EXCEPTION 'TEST 02 GAGAL: NIK duplikat seharusnya ditolak!';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE 'TEST 02 [Duplikasi - NIK duplikat]: PASS (ditolak UNIQUE: %)', SQLERRM;
    END;
END $$;

-- ----------------------------------------------------------------------------
-- Test 3: Insert warga dengan NIK bukan 16 digit -> Ditolak CHECK (Batas)
-- ----------------------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO desa.warga (nik, nama, jenis_kelamin, tanggal_lahir, id_kk, hubungan_keluarga)
        VALUES ('120712345', 'Warga NIK Pendek', 'P', DATE '1998-03-20', 1, 'Lainnya');
        RAISE EXCEPTION 'TEST 03 GAGAL: NIK bukan 16 digit seharusnya ditolak!';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'TEST 03 [Batas - NIK bukan 16 digit]: PASS (ditolak CHECK: %)', SQLERRM;
    END;
END $$;

-- ----------------------------------------------------------------------------
-- Test 4: Dua kepala keluarga pada satu KK -> Ditolak unique index (Constraint)
-- ----------------------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO desa.warga (nik, nama, jenis_kelamin, tanggal_lahir, id_kk, hubungan_keluarga)
        VALUES ('1207999999990004', 'Kepala Keluarga Kedua', 'L', DATE '1980-01-01', 1, 'Kepala Keluarga');
        RAISE EXCEPTION 'TEST 04 GAGAL: Dua kepala keluarga dalam 1 KK seharusnya ditolak!';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE 'TEST 04 [Constraint - 2 Kepala Keluarga per KK]: PASS (ditolak uq_kepala_per_kk: %)', SQLERRM;
    END;
END $$;

-- ----------------------------------------------------------------------------
-- Test 5: Tanggal terbit lebih awal dari tanggal pengajuan -> Ditolak CHECK
-- ----------------------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO desa.permohonan_surat (nomor_surat, id_warga, id_jenis, tanggal_pengajuan, tanggal_terbit, status)
        VALUES ('TEST/TGL/005', 1, 1, DATE '2026-06-15', DATE '2026-06-10', 'Diajukan');
        RAISE EXCEPTION 'TEST 05 GAGAL: tanggal_terbit < tanggal_pengajuan seharusnya ditolak!';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'TEST 05 [Constraint - tanggal_terbit < tanggal_pengajuan]: PASS (ditolak CHECK: %)', SQLERRM;
    END;
END $$;

-- ----------------------------------------------------------------------------
-- Test 6: Nomor surat sama untuk jenis surat yang sama -> Ditolak UNIQUE
-- ----------------------------------------------------------------------------
DO $$
DECLARE
    v_jenis INT;
    v_nomor VARCHAR(30);
BEGIN
    SELECT id_jenis, nomor_surat INTO v_jenis, v_nomor
    FROM desa.permohonan_surat
    WHERE nomor_surat IS NOT NULL
    LIMIT 1;

    BEGIN
        INSERT INTO desa.permohonan_surat (nomor_surat, id_warga, id_jenis, tanggal_pengajuan, status)
        VALUES (v_nomor, 1, v_jenis, DATE '2026-06-15', 'Diajukan');
        RAISE EXCEPTION 'TEST 06 GAGAL: Nomor surat duplikat pada jenis sama seharusnya ditolak!';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE 'TEST 06 [Duplikasi - Nomor surat sama per jenis]: PASS (ditolak UNIQUE: %)', SQLERRM;
    END;
END $$;

-- ----------------------------------------------------------------------------
-- Test 7: KK yang sama menerima program bantuan yang sama dua kali -> Ditolak UNIQUE
-- ----------------------------------------------------------------------------
DO $$
DECLARE
    v_prog INT;
    v_kk   INT;
BEGIN
    SELECT id_program, id_kk INTO v_prog, v_kk
    FROM desa.penerima_bantuan
    LIMIT 1;

    BEGIN
        INSERT INTO desa.penerima_bantuan (id_program, id_kk)
        VALUES (v_prog, v_kk);
        RAISE EXCEPTION 'TEST 07 GAGAL: KK menerima program sama 2x seharusnya ditolak!';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE 'TEST 07 [Duplikasi - KK penerima ganda pada program sama]: PASS (ditolak UNIQUE: %)', SQLERRM;
    END;
END $$;

-- ----------------------------------------------------------------------------
-- Test 8: Insert warga dengan id_kk yang tidak ada -> Ditolak FK (Gagal)
-- ----------------------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO desa.warga (nik, nama, jenis_kelamin, tanggal_lahir, id_kk, hubungan_keluarga)
        VALUES ('1207999999990008', 'Warga Tanpa KK', 'L', DATE '1995-07-17', 999999, 'Lainnya');
        RAISE EXCEPTION 'TEST 08 GAGAL: id_kk tidak valid seharusnya ditolak!';
    EXCEPTION WHEN foreign_key_violation THEN
        RAISE NOTICE 'TEST 08 [Gagal - FK id_kk tidak ada]: PASS (ditolak FK: %)', SQLERRM;
    END;
END $$;

-- ----------------------------------------------------------------------------
-- Test 9: Verifikasi konsistensi jumlah data seed (idempoten 03_seed.sql)
-- ----------------------------------------------------------------------------
DO $$
DECLARE
    v_dusun INT;
    v_kk    INT;
    v_warga INT;
    v_surat INT;
    v_bant  INT;
BEGIN
    SELECT count(*) INTO v_dusun FROM desa.dusun;
    SELECT count(*) INTO v_kk    FROM desa.kartu_keluarga;
    SELECT count(*) INTO v_warga FROM desa.warga;
    SELECT count(*) INTO v_surat FROM desa.permohonan_surat;
    SELECT count(*) INTO v_bant  FROM desa.penerima_bantuan;

    IF v_dusun = 4 AND v_kk = 100 AND v_warga = 300 AND v_surat = 500 AND v_bant = 60 THEN
        RAISE NOTICE 'TEST 09 [Normal - Konsistensi seed]: PASS (dusun=%, kk=%, warga=%, surat=%, penerima_bantuan=%)',
            v_dusun, v_kk, v_warga, v_surat, v_bant;
    ELSE
        RAISE EXCEPTION 'TEST 09 GAGAL: Jumlah baris seed tidak sesuai (dusun=%, kk=%, warga=%, surat=%, penerima=%)',
            v_dusun, v_kk, v_warga, v_surat, v_bant;
    END IF;
END $$;

-- ----------------------------------------------------------------------------
-- Test 10: desa_viewer mencoba INSERT -> Ditolak permission denied (Hak akses)
-- ----------------------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        SET LOCAL ROLE desa_viewer;
        INSERT INTO desa.dusun (nama_dusun, kepala_dusun) VALUES ('Dusun Uji Akses', 'Tester');
        RESET ROLE;
        RAISE EXCEPTION 'TEST 10 GAGAL: desa_viewer seharusnya tidak boleh INSERT!';
    EXCEPTION
        WHEN insufficient_privilege THEN
            RESET ROLE;
            RAISE NOTICE 'TEST 10 [Hak akses - desa_viewer INSERT ditolak]: PASS (permission denied: %)', SQLERRM;
        WHEN undefined_object THEN
            RAISE NOTICE 'TEST 10 [Hak akses]: SKIPPED (role desa_viewer belum dibuat, jalankan 08_security.sql dahulu)';
    END;
END $$;
