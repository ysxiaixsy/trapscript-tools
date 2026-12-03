# Removes what install.ps1 added: the TrapScript folder and its PATH entry.
param(
    [string]$To = (Join-Path $env:LOCALAPPDATA 'Programs\TrapScript')
)
$ErrorActionPreference = 'Stop'

$bin = Join-Path $To 'bin'
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$entries = @($userPath -split ';' | Where-Object { $_ -ne '' })
if ($entries -contains $bin) {
    [Environment]::SetEnvironmentVariable('Path', (($entries | Where-Object { $_ -ne $bin }) -join ';'), 'User')
    Write-Host "Removed $bin from your user PATH."
}

if (Test-Path $To) {
    Remove-Item $To -Recurse -Force
    Write-Host "Removed $To"
} else {
    Write-Host "Nothing installed at $To"
}
