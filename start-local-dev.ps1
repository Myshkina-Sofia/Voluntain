$ErrorActionPreference = "Stop"

& "$PSScriptRoot\start-local-db.ps1"

$state = Get-Content "$PSScriptRoot\.runtime\local-mysql\state.json" | ConvertFrom-Json

flutter run `
  -d emulator-5554 `
  --dart-define=DB_HOST=$($state.hostForEmulator) `
  --dart-define=DB_PORT=$($state.port) `
  --dart-define=DB_NAME=$($state.dbName) `
  --dart-define=DB_USER=$($state.dbUser) `
  --dart-define=DB_PASSWORD=$($state.dbPassword)
