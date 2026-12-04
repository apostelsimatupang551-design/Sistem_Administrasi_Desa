<#
.SYNOPSIS
  Menjalankan seluruh script baseline Minggu 13 secara berurutan dari database kosong,
  melakukan backup & restore, serta menyimpan bukti eksekusi ke folder evidence/.
.NOTES
  Password PostgreSQL diminta secara interaktif dan tidak pernah disimpan ke file.
#>

$ErrorActionPreference = "Stop"

function Find-PgBin {
    $psqlCmd = Get-Command psql -ErrorAction SilentlyContinue
    if ($psqlCmd) {
        return Split-Path $psqlCmd.Source -Parent
    }
    $pgRoot = "C:\Program Files\PostgreSQL"
    if (Test-Path $pgRoot) {
        $latest = Get-ChildItem $pgRoot -Directory | Sort-Object Name -Descending | Select-Object -First 1
        if ($latest -and (Test-Path (Join-Path $latest.FullName "bin\psql.exe"))) {
            return Join-Path $latest.FullName "bin"
        }
    }
    throw "PostgreSQL bin folder tidak ditemukan. Pastikan PostgreSQL terinstal."
}

$pgBin     = Find-PgBin
$psql      = Join-Path $pgBin "psql.exe"
$pgDump    = Join-Path $pgBin "pg_dump.exe"
$pgRestore = Join-Path $pgBin "pg_restore.exe"
$createdb  = Join-Path $pgBin "createdb.exe"
$dropdb    = Join-Path $pgBin "dropdb.exe"

$pgHost = if ($env:PGHOST) { $env:PGHOST } else { "localhost" }
$pgPort = if ($env:PGPORT) { $env:PGPORT } else { "5432" }
$pgUser = if ($env:PGUSER) { $env:PGUSER } else { "postgres" }

$hadPgPassword = $null -ne $env:PGPASSWORD
$origPgPassword = $env:PGPASSWORD

if (-not $hadPgPassword) {
    $sec = Read-Host "Masukkan password PostgreSQL untuk user '$pgUser'" -AsSecureString
    $bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
    try {
        $env:PGPASSWORD = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
    } finally {
        [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    }
}

try {
    $root = $PSScriptRoot
    Set-Location $root

    Write-Host "[1/7] Membuat database sbd_desa dari nol..." -ForegroundColor Cyan
    & $dropdb -h $pgHost -p $pgPort -U $pgUser --if-exists sbd_desa
    & $psql   -h $pgHost -p $pgPort -U $pgUser -v ON_ERROR_STOP=1 -f "database\01_create_database.sql"

    Write-Host "[2/7] Menjalankan 02_schema.sql dan menguji idempotensi 03_seed.sql (2x)..." -ForegroundColor Cyan
    & $psql -h $pgHost -p $pgPort -U $pgUser -d sbd_desa -v ON_ERROR_STOP=1 -f "database\02_schema.sql"
    & $psql -h $pgHost -p $pgPort -U $pgUser -d sbd_desa -v ON_ERROR_STOP=1 -f "database\03_seed.sql"
    & $psql -h $pgHost -p $pgPort -U $pgUser -d sbd_desa -v ON_ERROR_STOP=1 -f "database\03_seed.sql"

    Write-Host "[3/7] Menjalankan 04_queries.sql dan menyimpan hasil ke evidence/..." -ForegroundColor Cyan
    & $psql -h $pgHost -p $pgPort -U $pgUser -d sbd_desa -v ON_ERROR_STOP=1 -f "database\04_queries.sql" *> "evidence\explain_analyze\explain_baseline_raw.txt"
    Copy-Item "evidence\explain_analyze\explain_baseline_raw.txt" "evidence\query_results\baseline_queries.txt" -Force

    Write-Host "[4/7] Menjalankan 05_views.sql, 06_indexes.sql, 07_functions_triggers.sql, 08_security.sql..." -ForegroundColor Cyan
    & $psql -h $pgHost -p $pgPort -U $pgUser -d sbd_desa -v ON_ERROR_STOP=1 -f "database\05_views.sql"
    & $psql -h $pgHost -p $pgPort -U $pgUser -d sbd_desa -v ON_ERROR_STOP=1 -f "database\06_indexes.sql"
    & $psql -h $pgHost -p $pgPort -U $pgUser -d sbd_desa -v ON_ERROR_STOP=1 -f "database\07_functions_triggers.sql"
    & $psql -h $pgHost -p $pgPort -U $pgUser -d sbd_desa -v ON_ERROR_STOP=1 -f "database\08_security.sql"

    Write-Host "[5/7] Menjalankan 09_testing.sql (10 test case)..." -ForegroundColor Cyan
    & $psql -h $pgHost -p $pgPort -U $pgUser -d sbd_desa -v ON_ERROR_STOP=1 -f "database\09_testing.sql" *> "evidence\testing\testing_baseline_log.txt"
    Get-Content "evidence\testing\testing_baseline_log.txt"

    Write-Host "[6/7] Melakukan backup (pg_dump) dan restore (pg_restore)..." -ForegroundColor Cyan
    & $pgDump -h $pgHost -p $pgPort -U $pgUser -d sbd_desa -F c -f "backup\sbd_desa_baseline.dump"
    & $dropdb   -h $pgHost -p $pgPort -U $pgUser --if-exists sbd_desa_restore
    & $createdb -h $pgHost -p $pgPort -U $pgUser sbd_desa_restore
    & $pgRestore -h $pgHost -p $pgPort -U $pgUser -d sbd_desa_restore "backup\sbd_desa_baseline.dump"

    Write-Host "[7/7] Verifikasi jumlah baris sbd_desa vs sbd_desa_restore..." -ForegroundColor Cyan
    $verifySql = @"
SELECT 'dusun' AS tabel, count(*) AS jumlah FROM desa.dusun
UNION ALL SELECT 'kartu_keluarga', count(*) FROM desa.kartu_keluarga
UNION ALL SELECT 'warga', count(*) FROM desa.warga
UNION ALL SELECT 'mutasi_penduduk', count(*) FROM desa.mutasi_penduduk
UNION ALL SELECT 'perangkat_desa', count(*) FROM desa.perangkat_desa
UNION ALL SELECT 'jenis_surat', count(*) FROM desa.jenis_surat
UNION ALL SELECT 'permohonan_surat', count(*) FROM desa.permohonan_surat
UNION ALL SELECT 'pengaduan_warga', count(*) FROM desa.pengaduan_warga
UNION ALL SELECT 'program_bantuan', count(*) FROM desa.program_bantuan
UNION ALL SELECT 'penerima_bantuan', count(*) FROM desa.penerima_bantuan
ORDER BY tabel;
"@

    $outSrc = & $psql -h $pgHost -p $pgPort -U $pgUser -d sbd_desa -c $verifySql
    $outDst = & $psql -h $pgHost -p $pgPort -U $pgUser -d sbd_desa_restore -c $verifySql

    @(
        "=== VERIFIKASI sbd_desa ===",
        $outSrc,
        "",
        "=== VERIFIKASI sbd_desa_restore ===",
        $outDst
    ) | Set-Content "evidence\restore\backup_restore_log.txt"

    Get-Content "evidence\restore\backup_restore_log.txt"
    Write-Host "SELESAI! Semua bukti tersimpan di folder evidence/ dan backup/." -ForegroundColor Green
} finally {
    if ($hadPgPassword) {
        $env:PGPASSWORD = $origPgPassword
    } else {
        Remove-Item Env:PGPASSWORD -ErrorAction SilentlyContinue
    }
}
