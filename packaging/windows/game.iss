[Setup]
AppId=HarborTownRollabout
AppName=Harbortown Rollabout
AppVersion={#GameVersion}
AppPublisher=Daniel Nylander
DefaultDirName={localappdata}\Programs\harbortown
DefaultGroupName=Harbortown Rollabout
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\..\dist
OutputBaseFilename=harbortown-{#GameVersion}-windows-x64
UninstallDisplayIcon={app}\harbortown.exe
SetupIconFile=harbortown.ico
WizardStyle=modern

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "sv"; MessagesFile: "compiler:Languages\Swedish.isl"
Name: "de"; MessagesFile: "compiler:Languages\German.isl"
Name: "es"; MessagesFile: "compiler:Languages\Spanish.isl"
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"
Name: "nb"; MessagesFile: "compiler:Languages\Norwegian.isl"
Name: "fi"; MessagesFile: "compiler:Languages\Finnish.isl"

[Files]
Source: "..\..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\export\windows\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{group}\Harbortown Rollabout"; Filename: "{app}\harbortown.exe"
