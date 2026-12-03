# Installs trapscript.exe for the current user: no administrator rights needed.
#   .\install\install.ps1                  install dist\trapscript.exe and add it to your PATH
#   .\install\install.ps1 -NoPath          install without touching PATH
#   .\install\install.ps1 -To C:\somewhere install somewhere else
param(
    [string]$From = (Join-Path (Split-Path -Parent $PSScriptRoot) 'dist\trapscript.exe'),
    [string]$To = (Join-Path $env:LOCALAPPDATA 'Programs\TrapScript'),
    [switch]$NoPath
)
$ErrorActionPreference = 'Stop'

if (-not (Test-Path $From)) {
    throw "No trapscript.exe at $From. Build it first with .\scripts\build.ps1."
}

$bin = Join-Path $To 'bin'
New-Item -ItemType Directory -Force $bin | Out-Null
Copy-Item $From (Join-Path $bin 'trapscript.exe') -Force
Write-Host "Installed trapscript.exe to $bin"

if ($NoPath) {
    Write-Host 'PATH was left alone (-NoPath).'
    return
}

# the user PATH, not the system one, so no administrator rights are needed
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$entries = @($userPath -split ';' | Where-Object { $_ -ne '' })
if ($entries -contains $bin) {
    Write-Host "$bin is already on your PATH."
} else {
    [Environment]::SetEnvironmentVariable('Path', (($entries + $bin) -join ';'), 'User')
    Write-Host "Added $bin to your user PATH."
}
Write-Host 'Open a new terminal, then run: trapscript your-program.trap'
