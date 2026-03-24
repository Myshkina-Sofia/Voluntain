$ErrorActionPreference = "Stop"

$runtimeDir = Join-Path $PSScriptRoot ".runtime\local-mysql"
$stateFile = Join-Path $runtimeDir "state.json"

if (!(Test-Path $stateFile)) {
  Write-Host "Local MySQL state file not found."
  exit 0
}

$state = Get-Content $stateFile | ConvertFrom-Json
$dataDir = Join-Path $PSScriptRoot ".runtime\local-mysql\data"

$killed = $false
$localProcs = Get-CimInstance Win32_Process -Filter "name='mysqld.exe'" |
  Where-Object { $_.CommandLine -like "*$dataDir*" }

foreach ($procInfo in $localProcs) {
  Stop-Process -Id $procInfo.ProcessId -Force -ErrorAction SilentlyContinue
  Write-Host "Stopped local MySQL (PID $($procInfo.ProcessId))."
  $killed = $true
}

if (-not $killed -and $state.pid) {
  $proc = Get-Process -Id $state.pid -ErrorAction SilentlyContinue
  if ($proc) {
    Stop-Process -Id $state.pid -Force
    Write-Host "Stopped local MySQL (PID $($state.pid))."
    $killed = $true
  }
}

if (-not $killed) {
  Write-Host "Local MySQL process not found."
}

Remove-Item $stateFile -Force -ErrorAction SilentlyContinue
