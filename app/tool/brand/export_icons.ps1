<#
.SYNOPSIS
    Exports GastroGit brand master PNGs from the source SVGs in `app/assets/brand/`
    and regenerates platform launcher icons and splash screens.

.DESCRIPTION
    SVG is the single source of truth (ADR-017). Rasters are never edited by hand.
    Tool used:
      1. `flutter test tool/brand/export_rasters_test.dart` (headless Flutter + `flutter_svg`
         Impeller/Skia rasterizer — zero external native binary dependencies required,
         though `rsvg-convert` or `inkscape` can also be used if installed).
      2. `dart run flutter_launcher_icons`
      3. `dart run flutter_native_splash:create`
#>

$ErrorActionPreference = 'Stop'

$AppRoot = Resolve-Path (Join-Path $PSScriptRoot '..\..')
Push-Location $AppRoot

try {
    Write-Host "==> [1/3] Exporting master PNGs and preview sheet from SVGs via Flutter + flutter_svg..." -ForegroundColor Cyan
    flutter test tool/brand/export_rasters_test.dart

    Write-Host "==> [2/3] Generating platform launcher icons (Android, iOS, Web)..." -ForegroundColor Cyan
    dart run flutter_launcher_icons

    Write-Host "==> [3/3] Generating native splash screens (Android, Android 12+, iOS, Web)..." -ForegroundColor Cyan
    dart run flutter_native_splash:create

    Write-Host "==> Done! Generated assets in assets/generated/ and assets/brand/preview.png." -ForegroundColor Green
}
finally {
    Pop-Location
}
