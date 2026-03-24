param(
  [int]$Port = 3307,
  [switch]$Reinitialize
)

$ErrorActionPreference = "Stop"

$mysqlBinDir = "C:\Program Files\MySQL\MySQL Server 8.0\bin"
$mysqldExe = Join-Path $mysqlBinDir "mysqld.exe"
$mysqlExe = Join-Path $mysqlBinDir "mysql.exe"

if (!(Test-Path $mysqldExe) -or !(Test-Path $mysqlExe)) {
  throw "MySQL binaries not found. Expected: $mysqlBinDir"
}

$runtimeDir = Join-Path $PSScriptRoot ".runtime\local-mysql"
$dataDir = Join-Path $runtimeDir "data"
$logDir = Join-Path $runtimeDir "logs"
$stateFile = Join-Path $runtimeDir "state.json"
$schemaFile = Join-Path $PSScriptRoot "database\schema.sql"

# Clean up stale local MySQL processes that use our dedicated datadir.
$existingLocal = Get-CimInstance Win32_Process -Filter "name='mysqld.exe'" |
  Where-Object { $_.CommandLine -like "*$dataDir*" }
foreach ($procInfo in $existingLocal) {
  Stop-Process -Id $procInfo.ProcessId -Force -ErrorAction SilentlyContinue
}

New-Item -ItemType Directory -Force -Path $runtimeDir | Out-Null
New-Item -ItemType Directory -Force -Path $logDir | Out-Null

if ($Reinitialize -and (Test-Path $dataDir)) {
  Remove-Item -Recurse -Force $dataDir
}

if (!(Test-Path $dataDir)) {
  New-Item -ItemType Directory -Force -Path $dataDir | Out-Null

  & $mysqldExe `
    --initialize-insecure `
    --basedir="C:\Program Files\MySQL\MySQL Server 8.0" `
    --datadir="$dataDir" `
    --console | Out-Null
}

if (Test-Path $stateFile) {
  Remove-Item $stateFile -Force -ErrorAction SilentlyContinue
}

$stdoutLog = Join-Path $logDir "mysqld.out.log"
$stderrLog = Join-Path $logDir "mysqld.err.log"

$args = @(
  "--datadir=$dataDir",
  "--port=$Port",
  "--bind-address=0.0.0.0",
  "--mysqlx=0",
  "--skip-log-bin",
  "--server-id=0",
  "--console"
)

$proc = Start-Process `
  -FilePath $mysqldExe `
  -ArgumentList $args `
  -RedirectStandardOutput $stdoutLog `
  -RedirectStandardError $stderrLog `
  -PassThru

$isReady = $false
for ($i = 0; $i -lt 60; $i++) {
  Start-Sleep -Seconds 1
  $ready = Test-NetConnection 127.0.0.1 -Port $Port -WarningAction SilentlyContinue
  if ($ready.TcpTestSucceeded) {
    $isReady = $true
    break
  }
}

if (-not $isReady) {
  Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
  throw "Local MySQL did not start on port $Port. Check $stderrLog"
}

$listenerPid = $null
$listenerLine = netstat -ano | Select-String "0.0.0.0:$Port"
if (-not $listenerLine) {
  $listenerLine = netstat -ano | Select-String "127.0.0.1:$Port"
}
if ($listenerLine) {
  $parts = ($listenerLine -split '\s+') | Where-Object { $_ -ne '' }
  if ($parts.Count -ge 5) {
    $listenerPid = [int]$parts[-1]
  }
}

if (-not $listenerPid) {
  Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
  throw "Could not determine listener PID for port $Port."
}

$dbName = "voluntain_local"
$dbUser = "voluntain_app"
$dbPassword = "voluntain_local_123"

& $mysqlExe -h 127.0.0.1 -P $Port -u root -e "CREATE DATABASE IF NOT EXISTS $dbName CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" | Out-Null
& $mysqlExe -h 127.0.0.1 -P $Port -u root -e "CREATE USER IF NOT EXISTS '$dbUser'@'%' IDENTIFIED WITH mysql_native_password BY '$dbPassword';" | Out-Null
& $mysqlExe -h 127.0.0.1 -P $Port -u root -e "ALTER USER '$dbUser'@'%' IDENTIFIED WITH mysql_native_password BY '$dbPassword';" | Out-Null
& $mysqlExe -h 127.0.0.1 -P $Port -u root -e "GRANT ALL PRIVILEGES ON $dbName.* TO '$dbUser'@'%'; FLUSH PRIVILEGES;" | Out-Null

if (!(Test-Path $schemaFile)) {
  Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
  throw "Schema file not found: $schemaFile"
}

cmd /c "`"$mysqlExe`" -h 127.0.0.1 -P $Port -u root $dbName < `"$schemaFile`""

$statePayload = @{
  pid = $listenerPid
  port = $Port
  dbName = $dbName
  dbUser = $dbUser
  dbPassword = $dbPassword
  hostForEmulator = "10.0.2.2"
  startedAt = (Get-Date).ToString("o")
}
$statePayload | ConvertTo-Json | Set-Content $stateFile

Write-Host "Local MySQL is ready."
Write-Host "Connection for Android emulator:"
Write-Host "  Host: 10.0.2.2"
Write-Host "  Port: $Port"
Write-Host "  DB:   $dbName"
Write-Host "  User: $dbUser"
Write-Host "  Pass: $dbPassword"
Write-Host ""
Write-Host "Run Flutter with:"
Write-Host "flutter run -d emulator-5554 --dart-define=DB_HOST=10.0.2.2 --dart-define=DB_PORT=$Port --dart-define=DB_NAME=$dbName --dart-define=DB_USER=$dbUser --dart-define=DB_PASSWORD=$dbPassword"
