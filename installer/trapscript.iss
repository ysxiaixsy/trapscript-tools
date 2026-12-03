; The Windows installer, built with Inno Setup 6:  iscc installer\trapscript.iss
; Installs trapscript.exe for the current user (no administrator rights), puts it on the user PATH,
; and takes it off again on uninstall. Build dist\trapscript.exe first with scripts\build.ps1.
#define AppVersion "0.1.2"

[Setup]
AppId={{B7A4D2E1-5C3F-4E8A-9D21-7F3C2A1B0E64}
AppName=TrapScript
AppVersion={#AppVersion}
AppPublisher=JP Salomeo and Eusef Blancada
DefaultDirName={localappdata}\Programs\TrapScript
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ChangesEnvironment=yes
OutputDir=..\dist
OutputBaseFilename=trapscript-{#AppVersion}-setup
Compression=lzma2
SolidCompression=yes
UninstallDisplayName=TrapScript
; the logo, on the installer itself and beside TrapScript in Windows' Apps list
SetupIconFile=trapscript.ico
UninstallDisplayIcon={app}\bin\trapscript.exe

[Files]
Source: "..\dist\trapscript.exe"; DestDir: "{app}\bin"; Flags: ignoreversion

[Registry]
Root: HKCU; Subkey: "Environment"; ValueType: expandsz; ValueName: "Path"; ValueData: "{olddata};{app}\bin"; Check: NeedsAddPath(ExpandConstant('{app}\bin'))

[Code]
function NeedsAddPath(Dir: string): Boolean;
var
  Path: string;
begin
  if not RegQueryStringValue(HKCU, 'Environment', 'Path', Path) then
  begin
    Result := True;
    exit;
  end;
  Result := Pos(';' + Uppercase(Dir) + ';', ';' + Uppercase(Path) + ';') = 0;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Path, Dir: string;
begin
  if CurUninstallStep = usPostUninstall then
  begin
    Dir := ExpandConstant('{app}\bin');
    if RegQueryStringValue(HKCU, 'Environment', 'Path', Path) then
    begin
      StringChangeEx(Path, ';' + Dir, '', True);
      StringChangeEx(Path, Dir + ';', '', True);
      StringChangeEx(Path, Dir, '', True);
      RegWriteExpandStringValue(HKCU, 'Environment', 'Path', Path);
    end;
  end;
end;
