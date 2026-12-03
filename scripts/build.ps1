# Builds the interpreter pinned in interpreter\ and names it trapscript.exe, in dist\.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
cargo build --release --manifest-path (Join-Path $root 'interpreter\Cargo.toml')
if ($LASTEXITCODE -ne 0) { throw 'cargo build failed.' }
$dist = Join-Path $root 'dist'
New-Item -ItemType Directory -Force $dist | Out-Null
Copy-Item (Join-Path $root 'interpreter\target\release\cmsc-124-rust.exe') (Join-Path $dist 'trapscript.exe') -Force
Write-Host "Built $dist\trapscript.exe"
if ($env:OS -eq 'Windows_NT') { & (Join-Path $PSScriptRoot 'set-icon.ps1') }
