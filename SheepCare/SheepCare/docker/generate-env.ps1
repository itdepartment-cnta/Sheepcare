# Crea .env con claves aleatorias para docker compose. No sobrescribe uno existente.
$envFile = Join-Path (Split-Path $PSScriptRoot -Parent) ".env"
if (Test-Path $envFile) { Write-Host ".env ya existe, no se toca."; exit 0 }

function New-Secret {
    $bytes = [byte[]]::new(32)
    [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    -join ($bytes | ForEach-Object { $_.ToString("x2") })
}

$lines = foreach ($name in "JWT_SECRET", "WEATHER_JWT_SECRET", "REPORTING_JWT_SECRET",
    "GK_DJANGO_SECRET", "FC_DJANGO_SECRET", "FC_GK_PASSWORD",
    "POSTGRES_PASSWORD", "FC_DB_PASSWORD", "GK_DB_PASSWORD", "RP_DB_PASSWORD") {
    "$name=$(New-Secret)"
}
$lines += "ADMIN_USER=admin"
$lines += "ADMIN_EMAIL=admin@example.com"
$lines += "ADMIN_PASSWORD=$((New-Secret).Substring(0, 16))"
$lines | Set-Content -Path $envFile -Encoding ascii
Write-Host "Creado $envFile (usuario y contraseña de acceso: ADMIN_USER / ADMIN_PASSWORD)."
