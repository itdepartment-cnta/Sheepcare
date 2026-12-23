# SHEEPCARE - OpenAgri Farm Calendar setup script
# Clones and configures the Farm Calendar service from GitHub.

$repoUrl = "https://github.com/agstack/OpenAgri-FarmCalendar.git"
$targetDir = "farmcalendar"

# Commit fijado explicitamente (main a 2026-05-08), el probado con el instalador y con
# docker compose: asi un cambio posterior en Farm Calendar no rompe el despliegue.
$pinnedCommit = "bfebfea665afc5dbdfea17eac3e216c0ab3c409b"

if (Test-Path $targetDir) {
    Write-Host "Directory '$targetDir' already exists." -ForegroundColor Green
    exit 0
}

Write-Host "Cloning OpenAgri Farm Calendar..." -ForegroundColor Cyan
git clone $repoUrl $targetDir

if ($LASTEXITCODE -ne 0) {
    Write-Host "Failed to clone repository." -ForegroundColor Red
    exit 1
}

Push-Location $targetDir
git checkout $pinnedCommit
$checkoutOk = ($LASTEXITCODE -eq 0)
Pop-Location

if (-not $checkoutOk) {
    Write-Host "Failed to checkout pinned commit $pinnedCommit." -ForegroundColor Red
    exit 1
}

# Copy default .env
Copy-Item "$targetDir/.env.sample" "$targetDir/.env" -ErrorAction SilentlyContinue

Write-Host "Farm Calendar ready!" -ForegroundColor Green
