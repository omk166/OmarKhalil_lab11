# Lab 11 — Omar Khalil

Graded sections: MSI (Part 2) and DEB (Part 3). RPM is optional and omitted.

## Build and run

Windows prerequisites: .NET Framework C# compiler, .NET SDK, and internet access for WiX 4.0.6.
From the repository root in PowerShell:
```powershell
powershell -ExecutionPolicy Bypass -File scripts/build-windows.ps1
& "$env:LOCALAPPDATA\HelloWorld_Omar_Khalil\helloworld.exe"
```
The script compiles C#, builds the MSI with WiX, installs it for the current user,
checks the uninstall registry and runs the installed application.

Ubuntu 22.04 amd64 prerequisites: gcc and dpkg (sudo access for installation).
```bash
bash scripts/build-linux.sh 2>&1 | tee evidence/linux-verification.txt
helloworld
```
Create the evidence directory before using tee: `mkdir -p evidence`.
Expected output: `Hello, World from Omar_Khalil!`

## Deliverables

The GitHub Actions workflow builds and installs both packages on fresh runners.
Successful jobs upload packages and real verification logs. The final job commits
the MSI, DEB, source ZIP, metadata and evidence into the repository.
See the Actions run for the complete build output.

- `dist/helloworld_Omar_Khalil.msi`
- `dist/helloworld_Omar_Khalil.deb`
- `dist/source.zip`
- `packaging/control` and `packaging/Product.wxs`
- `evidence/`: installation logs, verification transcripts and real Windows screenshots

Real screenshots captured on Windows are included as `windows-install-real.png`,
`windows-installed-real.png` and `windows-running-real.png`. They show the MSI
configuration window, the Programs and Features entry with version 1.0.0, and
the installed application's console output. The separate verification transcript
images are generated from actual GitHub Actions runner output.

## MSI discussion

A feature is a user-facing grouping of installable functionality. MainFeature
includes the executable and both documents. Components are the installer's tracking,
repair and removal units; each file here has its own component with a per-user registry key path.
Directories describe the target filesystem layout. LocalAppDataFolder contains
HelloWorld_Omar_Khalil for a per-user installation. Embedded cabinet media carries
the payload, while the MSI database stores file, component, feature and product
metadata. Product name, version and manufacturer identify the installation.

## DEB discussion

A DEB archive contains debian-binary, control.tar and data.tar archives.
DEBIAN/control provides the package name, version, architecture, maintainer,
dependency and description used by dpkg. The data archive installs the executable
in /usr/local/bin (following the lab) and documents in /usr/share/doc/helloworld-omar-khalil.
Root ownership and executable permissions are set during packaging.
The lab's /usr/local/bin location is used here; distribution-maintained packages
normally use /usr/bin.

## Source

C# Windows application: src/windows/Program.cs.
C Linux application: src/linux/helloworld.c.
Both print the same personalized greeting.
