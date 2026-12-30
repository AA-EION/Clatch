# Development

## Building for macOS

You need **Xcode 26** or later (Swift 6.2 and the macOS 26 SDK). The app still runs on macOS 11.

```bash
swift test                    # unit tests
./scripts/build-app.sh        # → dist/Clatch.app (universal arm64 + x86_64)
./scripts/make-dmg.sh         # → dist/Clatch-<version>.dmg
open dist/Clatch.app
```

Local builds are signed ad hoc. To sign with your own certificate:

```bash
export SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)"
./scripts/build-app.sh && ./scripts/make-dmg.sh
```

## Building for Windows

You need the **.NET 10 SDK**, Visual Studio 2022 or later with the C++ build tools for x64 and ARM64
(NativeAOT), and **Inno Setup 6.3+** for the installer.

```powershell
dotnet test windows/tests/Clatch.Core.Tests    # unit tests (also run on macOS and Linux)
pwsh windows/scripts/build.ps1                 # → windows/out/Clatch-<version>-windows-setup.exe
```

## Building for Linux

You need **Swift 6.2+** for Linux and the GTK 4 and libadwaita development packages. Build on
Ubuntu 22.04 (the oldest supported system) so the package installs on everything newer.

```bash
sudo apt install libgtk-4-dev libadwaita-1-dev libcurl4-openssl-dev dpkg-dev
swift test                                   # unit tests (the same core as macOS)
swift build --product clatch && .build/debug/clatch
linux/build-deb.sh 0.1.0-dev                 # → dist/Clatch-0.1.0-dev-linux-<arch>.deb
```

`linux/tests/e2e.sh` runs the end-to-end tests against a stand-in Claude
(`linux/tests/stand-in-claude.c`, installed as `/usr/lib/claude-desktop/claude-desktop`), under
`xvfb-run -a dbus-run-session`.

These builds are for your own machine. Releases are signed by a workflow: see [releases.md](releases.md).

## Source layout

| Path | What's there |
|---|---|
| `Sources/ClatchCore` | Accounts, folder switching with journal and recovery, process scanning. No UI; unit-tested. |
| `Sources/Clatch` | The menu bar app: AppKit status item and popover, SwiftUI panel, Carbon hot key. |
| `Tests/ClatchCoreTests` | Switching, recovery after a crash, shared settings, shortcut rules. |
| `scripts/` | App bundle, DMG, icon and DMG background rendering. |
| `windows/src/Clatch.Core` | The same engine in C#: accounts, journaled switching, fail-safe. No Windows APIs; unit-tested. |
| `windows/src/Clatch` | The Windows app: WinUI 3 flyout, notification area icon, hot key, Restart Manager, Claude detection. |
| `windows/installer` | Inno Setup script: one per-user installer for x64 and ARM64. |
| `Sources/ClatchLinux` | The Linux app: GTK 4 / libadwaita window and switcher, tray (StatusNotifierItem over D-Bus), shortcut (GlobalShortcuts portal), Claude's processes. |
| `Sources/CGtk` | The C API of GTK, libadwaita and GIO, for Swift. |
| `linux/` | The .deb (desktop entry, AppStream data), CI setup, stand-in Claude and end-to-end tests. |
| `.github/workflows` | `ci.yml` tests every system without secrets; `firmar.yml` signs, notarizes and drafts a release. |

## Environment variables

Names are in capitals and English. The ones the app or its tests read start with the name of the app.

| Name | Read by | What it does |
|---|---|---|
| `SIGN_IDENTITY` | `build-app.sh`, `make-dmg.sh` | Developer ID identity for your own signed build. Without it the signature is ad hoc |
| `BUILD_NUMBER` | `build-app.sh` | `CFBundleVersion`. Without it, the version |
| `CLATCH_DMG_PLAIN` | `make-dmg.sh` | `1` skips the install window laid out by Finder |
| `CLATCH_VERSION` | Clatch for Linux | The version to show when it runs outside its package |
| `CLATCH_HTTPS_REGRESSION_URL` | The tests | An HTTPS address for the repeated update checks. Without it that test is skipped |

## Conventions

Code, comments, commits and the app's texts are in English. The two workflows come from templates shared by all the
group's projects, so their own comments are in Spanish. The app is not translated.

### Glossary

| Term | Meaning | Do not use |
|---|---|---|
| Profile | An account and its options, as Clatch keeps them | User |
| Account | The sign-in at claude.ai that a profile holds | Login |
| One at a time, side by side | The two ways to run profiles | Single mode, multi mode |
| Profile switcher | The floating panel opened with the shortcut | Overlay |
| Launcher (macOS, Linux), shortcut (Windows) | What opens one profile from outside Clatch | Alias |
