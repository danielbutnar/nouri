; Nouri for Windows: a one-file installer (phase 7, round 3).
; Daniel's first test opened nouri.exe from inside the zip without extracting
; it, and Windows could not find flutter_windows.dll. The installer puts
; every file in place first, so that cannot happen.
;
; - Per user, no administrator prompt: %LOCALAPPDATA%\Programs\Nouri.
; - Start-menu shortcut (with Nouri's AppUserModelID, which Windows uses to
;   attribute reminder notifications), optional desktop shortcut, uninstaller
;   in Settings > Apps, Nouri's icon, and "Launch Nouri" on the last page.
; - The Visual C++ runtime DLLs are already next to nouri.exe (native.yml
;   copies them into the Release folder before this runs).
; - Uninstalling removes the program, not the person's data (shared
;   preferences under %APPDATA%), so a reinstall keeps it.
; - Unsigned: SmartScreen shows "Windows protected your PC" > More info >
;   Run anyway. No paid code signing (no paid services).
;
; Built in CI: ISCC /DAppVersion=x.y.z /DSourceDir=<Release folder> /DOutputDir=<dir> nouri.iss

#ifndef AppVersion
  #define AppVersion "0.1.0"
#endif
#ifndef SourceDir
  #define SourceDir "..\..\build\windows\x64\runner\Release"
#endif
#ifndef OutputDir
  #define OutputDir "..\..\build\windows\installer"
#endif

[Setup]
; A fixed id: every later installer updates the same installation.
AppId={{9C7E2B1A-5D43-4F6E-8A21-3B0D7C94E5F2}
AppName=Nouri
AppVersion={#AppVersion}
AppVerName=Nouri {#AppVersion}
AppPublisher=Nouri
DefaultDirName={localappdata}\Programs\Nouri
DefaultGroupName=Nouri
DisableProgramGroupPage=yes
DisableDirPage=yes
DisableReadyPage=yes
PrivilegesRequired=lowest
OutputDir={#OutputDir}
OutputBaseFilename=nouri-windows-setup
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\nouri.exe
UninstallDisplayName=Nouri
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
; Updating while Nouri is open: close it first, then reopen it.
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Nouri"; Filename: "{app}\nouri.exe"; AppUserModelID: "App.Nouri.Nouri"
Name: "{autodesktop}\Nouri"; Filename: "{app}\nouri.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\nouri.exe"; Description: "{cm:LaunchProgram,Nouri}"; Flags: nowait postinstall skipifsilent
