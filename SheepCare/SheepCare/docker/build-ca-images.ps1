# Solo para redes que inspeccionan TLS (cortafuegos corporativo).
# Exporta la raiz que firma https://pypi.org, tal como la ve y valida Windows, y crea
# imagenes base que confian en ella. Despues:
#   docker compose -f docker-compose.yml -f docker-compose.corp-ca.yml up -d --build
$ErrorActionPreference = "Stop"
$caDir = Join-Path $PSScriptRoot "ca"
New-Item -ItemType Directory -Force $caDir | Out-Null

$tcp = [System.Net.Sockets.TcpClient]::new("pypi.org", 443)
$ssl = [System.Net.Security.SslStream]::new($tcp.GetStream())
$ssl.AuthenticateAsClient("pypi.org")   # falla si Windows no confia en la cadena
$chain = [System.Security.Cryptography.X509Certificates.X509Chain]::new()
$chain.ChainPolicy.RevocationMode = "NoCheck"
[void]$chain.Build([System.Security.Cryptography.X509Certificates.X509Certificate2]::new($ssl.RemoteCertificate))
$root = $chain.ChainElements[$chain.ChainElements.Count - 1].Certificate
$tcp.Close()
Write-Host "Raiz usada: $($root.Subject)"
$pem = "-----BEGIN CERTIFICATE-----`n" + [Convert]::ToBase64String($root.RawData, "InsertLineBreaks").Replace("`r", "") + "`n-----END CERTIFICATE-----`n"
Set-Content -Path (Join-Path $caDir "corp.crt") -Value $pem -NoNewline -Encoding ascii

foreach ($image in "python:3.13-slim", "python:3.12", "python:3.12-slim") {
    @"
FROM $image
COPY corp.crt /usr/local/share/ca-certificates/corp.crt
RUN update-ca-certificates
ENV PIP_CERT=/etc/ssl/certs/ca-certificates.crt SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt REQUESTS_CA_BUNDLE=/etc/ssl/certs/ca-certificates.crt
"@ | docker build -t "sheepcare-ca/$image" -f - $caDir
    if ($LASTEXITCODE) { exit 1 }
}
@"
FROM node:22-alpine
COPY corp.crt /etc/corp.crt
ENV NODE_EXTRA_CA_CERTS=/etc/corp.crt
"@ | docker build -t "sheepcare-ca/node:22-alpine" -f - $caDir
exit $LASTEXITCODE
