[CmdletBinding()]
param(
    [string]$AvdName = "Medium_Phone_API_36.1"
)

$ErrorActionPreference = "Stop"

$EmulatorExe = "C:\Users\User\AppData\Local\Android\Sdk\emulator\emulator.exe"

if (-not (Test-Path $EmulatorExe)) {
    throw "Emulator executable not found: $EmulatorExe"
}

Start-Process `
    -FilePath $EmulatorExe `
    -ArgumentList @(
        "-avd", $AvdName,
        "-gpu", "host",
        "-no-snapshot-load"
    ) | Out-Null

Write-Host "AVD start requested: $AvdName"
