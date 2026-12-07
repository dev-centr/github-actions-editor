; Inno Setup script for GitHub Actions Editor.
; Invoked by build-installer.ps1:
;   ISCC /DAppVersion=0.1.0 /DArch=x64 /DSourceDir=... github-actions-editor.iss
#ifndef AppVersion
  #define AppVersion "0.1.0"
#endif
#ifndef Arch
  #define Arch "x64"
#endif
#ifndef SourceDir
  #define SourceDir "..\..\dist\github-actions-editor-0.1.0-windows-x64"
#endif
#ifndef OutputDir
  #define OutputDir "..\..\dist"
#endif

[Setup]
AppId={{C3B8E4F2-7A1D-4E9C-B5F0-2D8E6A4C1B7E}
AppName=GitHub Actions Editor
AppVersion={#AppVersion}
AppPublisher=DevCentr
AppPublisherURL=https://github.com/dev-centr/github-actions-editor
AppSupportURL=https://github.com/dev-centr/github-actions-editor/issues
AppUpdatesURL=https://github.com/dev-centr/github-actions-editor/releases
DefaultDirName={autopf}\GitHub Actions Editor
DefaultGroupName=GitHub Actions Editor
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
OutputDir={#OutputDir}
OutputBaseFilename=github-actions-editor-{#AppVersion}-windows-{#Arch}-setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
LicenseFile=..\..\LICENSE
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
UninstallDisplayName=GitHub Actions Editor {#AppVersion}
UninstallDisplayIcon={app}\github-actions-editor.exe

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#SourceDir}\github-actions-editor.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#SourceDir}\README.adoc"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist
Source: "{#SourceDir}\CHANGELOG.adoc"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist
Source: "{#SourceDir}\LICENSE"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist

[Icons]
Name: "{autoprograms}\GitHub Actions Editor"; Filename: "{app}\github-actions-editor.exe"
Name: "{autodesktop}\GitHub Actions Editor"; Filename: "{app}\github-actions-editor.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\github-actions-editor.exe"; Description: "{cm:LaunchProgram,GitHub Actions Editor}"; Flags: nowait postinstall skipifsilent