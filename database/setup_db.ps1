param(
    [string]$Server = "localhost",
    [switch]$StrictAll
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

function Write-LiveLog {
    param([string]$Message)
    $ts = (Get-Date).ToString("HH:mm:ss")
    [Console]::Out.WriteLine("[$ts] $Message")
    [Console]::Out.Flush()
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

$SqlFiles = @(
    "01_schema_tables.sql",
    "02_constraints_indexes.sql",
    "03_triggers.sql",
    "04_security_rbac.sql",
    "05_seed_and_reset.sql",
    "06_sp_operations.sql",
    "07_sp_concurrency_error.sql",
    "08_sp_concurrency_fixed.sql"
)

Write-LiveLog "=== [CineMaxDB] Kiem tra & nap CSDL tren instance: $Server ==="

if (-not (Get-Command "sqlcmd" -ErrorAction SilentlyContinue)) {
    throw "Khong tim thay lenh 'sqlcmd'. Vui long cai SQL Server Command Line Utilities hoac SSMS."
}

$executedCount = 0
$stepIdx = 0
$totalSteps = $SqlFiles.Count

foreach ($file in $SqlFiles) {
    $stepIdx++
    $fullPath = Join-Path $ScriptDir $file
    if (-not (Test-Path $fullPath)) {
        if ($StrictAll) {
            throw "Thieu file SQL bat buoc: $fullPath"
        }
        Write-LiveLog "[STEP $stepIdx/$totalSteps] [PENDING] Chua co file $file - bo qua."
        continue
    }
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Write-LiveLog "[STEP $stepIdx/$totalSteps] Dang nap $file ..."
    sqlcmd -S $Server -E -C -I -b -l 10 -t 60 -f 65001 -i $fullPath
    $exitCode = $LASTEXITCODE
    $sw.Stop()
    if ($exitCode -ne 0) {
        throw "Loi khi thuc thi file $file (ExitCode = $exitCode, Elapsed = $($sw.ElapsedMilliseconds)ms)."
    }
    $executedCount++
    Write-LiveLog "[STEP $stepIdx/$totalSteps] Hoan tat $file ($($sw.ElapsedMilliseconds) ms)."
}

if ($executedCount -eq 0) {
    Write-LiveLog "[INFO] Chua co file .sql nao trong thu muc database/ de nap (khung khoi tao ban dau)."
    exit 0
}

Write-LiveLog "=== [CineMaxDB] Kiem tra trang thai sau khi nap ($executedCount/$totalSteps files) ==="
$verifyQuery = @"
SELECT
    DB_NAME() AS DatabaseName,
    (SELECT is_read_committed_snapshot_on FROM sys.databases WHERE name = 'CineMaxDB') AS RCSI_Off_MustBe0,
    (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped = 0) AS TotalTables,
    (SELECT COUNT(*) FROM sys.procedures WHERE is_ms_shipped = 0) AS TotalProcs,
    (SELECT COUNT(*) FROM sys.triggers WHERE is_ms_shipped = 0) AS TotalTriggers,
    (SELECT COUNT(*) FROM sys.database_principals WHERE type = 'R' AND name LIKE 'role_%') AS TotalRoles;
"@

sqlcmd -S $Server -d CineMaxDB -E -C -I -b -l 10 -t 30 -f 65001 -Q $verifyQuery -W -s " | "
if ($LASTEXITCODE -ne 0) {
    throw "Kiem tra trang thai CSDL that bai."
}

Write-LiveLog "[OK] Hoan tat nap va kiem tra CineMaxDB thanh cong!"
