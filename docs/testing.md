# Testing

```bash
swift test                                     # core, on macOS and Linux
dotnet test windows/tests/Clatch.Core.Tests    # Windows core, on any system
```

The unit tests cover switching, recovery after a crash, shared settings, shortcut rules and update checks. The scripts in
`linux/tests` and `windows/scripts` drive the real app against a stand-in Claude.

CI runs the quick tests on drafts, and everything once a pull request is ready for review. *Resultado* sums it up.

## Tested in CI

| What | Where |
|---|---|
| Unit tests, universal app, DMG, launch | macOS 26 on Apple silicon |
| Unit tests | macOS 15 on Intel |
| DMG installed and app launched | macOS 15 on Intel and Apple silicon |
| Unit tests, installer, panel, one at a time and side by side | Windows x64 and Windows 11 on ARM64 |
| Unit tests, `.deb`, end-to-end tests, GTK renderers | Ubuntu 22.04 on amd64 and arm64 |
| The same `.deb`, end-to-end tests | Ubuntu 24.04 on amd64 and arm64 |

## Not tested

- macOS 11 to 14. The build only checks that the binary targets macOS 11.
- Switching with a real Claude Desktop and real accounts: CI has neither.
- Updating from a published version on Windows and Linux. On macOS CI updates from beta 4 and checks the settings, not
  the login entry, the launchers or the `claude://` links.
- Debian, and Linux desktops with a real session.
