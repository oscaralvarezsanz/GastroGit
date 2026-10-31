#!/usr/bin/env pwsh
$ErrorActionPreference = 'Stop'

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$appDir = Resolve-Path (Join-Path $scriptDir "..\..")
$packagesDir = Join-Path $appDir "packages\gastrogit_api"

Write-Host "==> Generating OpenAPI client..." -ForegroundColor Cyan
Push-Location $scriptDir
try {
    $npxCmd = if ($IsWindows -or $env:OS -like "*Windows*") { "npx.cmd" } else { "npx" }
    & $npxCmd --yes @openapitools/openapi-generator-cli generate -c config.yaml
    if ($LASTEXITCODE -ne 0) { throw "OpenAPI generator failed with code $LASTEXITCODE" }
} finally {
    Pop-Location
}

Write-Host "==> Resolving packages and building code in gastrogit_api..." -ForegroundColor Cyan
Push-Location $packagesDir
try {
    dart pub get
    dart run build_runner build --delete-conflicting-outputs
    dart fix --apply
    dart format .
} finally {
    Pop-Location
}

Write-Host "==> OpenAPI client generation complete." -ForegroundColor Green
