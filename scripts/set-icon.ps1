# Gives a Windows .exe the TrapScript icon, so Explorer, the taskbar, and the Apps list show it.
#   .\scripts\set-icon.ps1                         dist\trapscript.exe, with installer\trapscript.ico
#   .\scripts\set-icon.ps1 -Exe some.exe -Icon x.ico
# The icon goes in as resources, through Windows' own UpdateResource, so no other tool is needed.
# The interpreter's build is left alone: its repository has no icon of its own.
param(
    [string]$Exe = (Join-Path (Split-Path -Parent $PSScriptRoot) 'dist\trapscript.exe'),
    [string]$Icon = (Join-Path (Split-Path -Parent $PSScriptRoot) 'installer\trapscript.ico')
)
$ErrorActionPreference = 'Stop'

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class ExeResources {
    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    public static extern IntPtr BeginUpdateResource(string file, bool deleteExisting);
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool UpdateResource(IntPtr update, IntPtr type, IntPtr name, ushort language, byte[] data, uint size);
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool EndUpdateResource(IntPtr update, bool discard);
}
'@

$RT_ICON = [IntPtr]3
$RT_GROUP_ICON = [IntPtr]14

# a .ico is a 6-byte header, then a 16-byte entry per image, then the images themselves
$bytes = [IO.File]::ReadAllBytes((Resolve-Path $Icon))
$count = [BitConverter]::ToUInt16($bytes, 4)
if ([BitConverter]::ToUInt16($bytes, 2) -ne 1 -or $count -eq 0) { throw "$Icon isn't an icon file." }

$update = [ExeResources]::BeginUpdateResource((Resolve-Path $Exe), $false)
if ($update -eq [IntPtr]::Zero) { throw "Can't open $Exe for writing (error $([Runtime.InteropServices.Marshal]::GetLastWin32Error()))." }

# in an .exe each image is its own RT_ICON resource, and one RT_GROUP_ICON lists them. the group's
# entries are the .ico's, with the image's file offset replaced by its 2-byte resource id
$group = New-Object IO.MemoryStream
$group.Write($bytes, 0, 6)
for ($i = 0; $i -lt $count; $i++) {
    $entry = 6 + 16 * $i
    $size = [BitConverter]::ToUInt32($bytes, $entry + 8)
    $offset = [BitConverter]::ToUInt32($bytes, $entry + 12)
    $image = New-Object byte[] $size
    [Array]::Copy($bytes, $offset, $image, 0, $size)
    $id = $i + 1
    if (-not [ExeResources]::UpdateResource($update, $RT_ICON, [IntPtr]$id, 0, $image, $size)) {
        [ExeResources]::EndUpdateResource($update, $true) | Out-Null
        throw "Couldn't add image $id (error $([Runtime.InteropServices.Marshal]::GetLastWin32Error()))."
    }
    $group.Write($bytes, $entry, 12)
    $group.Write([BitConverter]::GetBytes([uint16]$id), 0, 2)
}
$groupBytes = $group.ToArray()
if (-not [ExeResources]::UpdateResource($update, $RT_GROUP_ICON, [IntPtr]1, 0, $groupBytes, $groupBytes.Length)) {
    [ExeResources]::EndUpdateResource($update, $true) | Out-Null
    throw "Couldn't add the icon group (error $([Runtime.InteropServices.Marshal]::GetLastWin32Error()))."
}
if (-not [ExeResources]::EndUpdateResource($update, $false)) {
    throw "Couldn't save $Exe (error $([Runtime.InteropServices.Marshal]::GetLastWin32Error()))."
}
Write-Host "Gave $Exe the icon from $Icon ($count sizes)."
