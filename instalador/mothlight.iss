; Instalador do Mothlight para Windows (Inno Setup 6). Usado pelo workflow de release.
#ifndef Versao
  #define Versao "0.0.0"
#endif

[Setup]
AppId={{6B3E2A8D-5C1F-4E7A-9B2D-4F8C1A9E3D70}
AppName=Mothlight
AppVersion={#Versao}
AppPublisher=lucaschf
AppPublisherURL=https://lucaschf.github.io/mothlight/
DefaultDirName={autopf}\Mothlight
DefaultGroupName=Mothlight
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
OutputDir=..\out
OutputBaseFilename=Mothlight-Setup
SetupIconFile=mothlight.ico
UninstallDisplayIcon={app}\Mothlight.exe
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "pt"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"
Name: "en"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "..\out\Mothlight-Portatil.exe"; DestDir: "{app}"; DestName: "Mothlight.exe"; Flags: ignoreversion

[Icons]
Name: "{group}\Mothlight"; Filename: "{app}\Mothlight.exe"
Name: "{autodesktop}\Mothlight"; Filename: "{app}\Mothlight.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\Mothlight.exe"; Description: "{cm:LaunchProgram,Mothlight}"; Flags: nowait postinstall skipifsilent
