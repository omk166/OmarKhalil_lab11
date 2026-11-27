$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force build/windows,dist,evidence | Out-Null
$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
& $csc /nologo /out:build\windows\helloworld.exe src\windows\Program.cs
if ($LASTEXITCODE -ne 0) { throw 'C# compilation failed' }
& dotnet tool install --tool-path .tools wix --version 4.0.6
if ($LASTEXITCODE -ne 0) { throw 'WiX installation failed' }
& ./.tools/wix.exe build packaging/Product.wxs -arch x64 -o dist/helloworld_Omar_Khalil.msi
if ($LASTEXITCODE -ne 0) { throw 'MSI build failed' }
$msi = (Resolve-Path dist/helloworld_Omar_Khalil.msi).Path
$log = Join-Path (Resolve-Path evidence).Path 'msi-install.log'
$p = Start-Process msiexec.exe -ArgumentList @('/i', $msi, '/qn', '/norestart', '/l*v', $log) -Wait -PassThru
if ($p.ExitCode -notin 0,3010) { throw "MSI install failed: $($p.ExitCode)" }
$app = Join-Path $env:LOCALAPPDATA 'HelloWorld_Omar_Khalil\helloworld.exe'
$output = & $app
if ($output -ne 'Hello, World from Omar_Khalil!') { throw 'Installed executable output is incorrect' }
$entry = Get-ItemProperty -Path @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*') -ErrorAction SilentlyContinue |
    Where-Object DisplayName -eq 'Hello World - Omar Khalil'
if (-not $entry) { throw 'Installed application is missing from uninstall registry' }
@("WiX 4.0.6 built $msi", "msiexec installation exit code: $($p.ExitCode)", "Installed application: $app", $output,
($entry | Select-Object DisplayName,DisplayVersion,Publisher | Format-List | Out-String)) |
    Set-Content evidence/windows-verification.txt
