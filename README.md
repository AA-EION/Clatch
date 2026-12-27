<p align="center">
  <img src="docs/assets/icon.png" width="128" alt="Clatch icon">
</p>

<h1 align="center">Clatch</h1>

<p align="center">
  <b>Switch between Claude Desktop accounts from the menu bar (macOS) or the notification area (Windows and Linux).</b><br>
  One click or one shortcut. No signing out and back in again.
</p>

<p align="center">
  <sub>By <a href="https://issen.kurokamicorp.com/"><b>Issen Software Group</b></a></sub>
</p>

<p align="center">
  <a href="https://www.paypal.com/donate/?business=juanesgtgt2%40gmail.com&no_recurring=0&item_name=Issen+Software+Group">
    <img src="https://img.shields.io/badge/Donate-PayPal-00457C.svg?logo=paypal&logoColor=white&style=flat-square" alt="Donate with PayPal">
  </a>
  <img src="https://img.shields.io/badge/License-GPL--3.0--or--later-blue.svg?style=flat-square" alt="License: GPL-3.0-or-later">
</p>

---

## What it does

The Claude Desktop app holds one sign-in at a time. If you have a work account and a personal
one, switching means signing out, signing in again and waiting for the second sign-in email.

Clatch keeps each account's sign-in on your Mac and swaps between them for you. Every account keeps
its own sign-in and its own local data.

- **macOS**: Apple silicon and Intel, **macOS 11 Big Sur** (the first macOS for M1) through
  macOS 27. **Liquid Glass** on macOS 26 and later, a matching translucent look before.
  Lives in the **menu bar** only, no Dock icon.
- **Windows**: x64 and ARM64, **Windows 10 (1809) and 11**. A WinUI 3 app with **Acrylic**.
  Lives in the **notification area** only, no taskbar button.
- **Linux**: amd64 and arm64, for **Claude Desktop for Linux** (Anthropic's beta for Ubuntu 22.04+ and
  Debian 12+). A GTK 4 / libadwaita app that lives in the **notification area** where the desktop
  has one (KDE Plasma, Ubuntu's GNOME, Xfce, Cinnamon…), on Wayland and X11.
- **Two ways to run your accounts.** *One at a time* (the default): one Claude, and Clatch swaps
  the account. *Side by side*: each account gets its own Claude window, and several can be open
  at once. Every account keeps its sign-in in both modes.
- **A profile switcher like ⌘Tab / Alt+Tab**: hold **⌃⌥⌘** and tap **C** on macOS
  (**Ctrl+Alt+Win** and **C** on Windows, **Ctrl+Alt+Super** and **C** on Linux) to move through your profiles, let go to open the
  highlighted one. You can change the shortcut.
- **A shortcut for every profile**: launchers in `~/Applications/Clatch Profiles` on macOS, Desktop
  and Start menu shortcuts on Windows, app-grid and Desktop launchers on Linux, each with Claude's icon and the profile's own badge. Once turned on,
  they're created, renamed and removed together with the profiles.
- **Per-profile options**: badge letter or emoji, colour, environment variables and extra launch
  flags for that profile's Claude.
- **Closes Claude the polite way.** If a local session is running, Claude asks you before quitting,
  and Clatch waits for your answer.
- **Very light.** While its panel and switcher are closed, Clatch draws nothing and polls nothing.
  It's an icon, a shortcut, and the system's own notifications when a Claude starts or quits.
- **Extras**: copy Code-tab chats to another profile, sign-in backups whenever the mode changes,
  an optional daily check for new Clatch versions, and (side by side) sign-ins routed to the right
  profile and profiles reopened after Claude updates itself.
- **Fail-safe.** Before moving anything, Clatch checks that Claude's data folder still looks the way
  it expects. If Claude has changed how it stores its data, Clatch stops, tells you what's
  different and asks whether to continue anyway.
- **Nothing to sign in to.** Clatch never reads, stores or sends your credentials. It only moves
  folders on your own Mac.

---

## Install

### macOS

1. Download the latest **Clatch .dmg** from the
   [Releases page](https://github.com/AA-EION/Clatch/releases).
2. Open it and drag **Clatch** into **Applications**.
3. Open Clatch from your Applications folder. Its icon (two people) appears in the menu bar.

> **Test builds (marked "Pre-release")** aren't signed by Apple yet, so macOS will refuse to
> open them the first time. After copying the app to Applications, go to
> **System Settings › Privacy & Security** and click **Open Anyway** (on macOS 14 and older:
> right-click Clatch › **Open**). You can also run this in Terminal instead:
> `xattr -dr com.apple.quarantine /Applications/Clatch.app`

### Windows

1. Download **Clatch-…-windows-setup.exe** from the
   [Releases page](https://github.com/AA-EION/Clatch/releases) and run it. It installs for your
   user only, so no administrator password is needed. The same installer works on x64 and ARM64 PCs.
2. Clatch starts and its icon appears in the **notification area** next to the clock. (If you don't
   see it, click the **^** arrow; you can drag the icon out to keep it visible.)

> **Test builds** aren't code-signed yet, so SmartScreen may say "Windows protected your PC".
> Click **More info › Run anyway**.

### Linux

1. Download **Clatch-…-linux-amd64.deb** (Intel/AMD) or **Clatch-…-linux-arm64.deb** from the
   [Releases page](https://github.com/AA-EION/Clatch/releases).
2. Install it with your software installer, or in a terminal:

   ```bash
   sudo apt install ./Clatch-*-linux-*.deb
   ```

3. Open **Clatch** from your apps. Its icon appears in the notification area where your desktop has
   one. **Plain GNOME** (Fedora, Debian) has no notification area unless you add the
   *AppIndicator and KStatusNotifierItem Support* extension (Ubuntu ships it); without it, open
   Clatch from the app grid or with its shortcut.

The package is built on Ubuntu 22.04 and works on 22.04 and later and on Debian 12 and later, the
systems Claude Desktop for Linux supports.

### Updating

Quit Clatch (menu bar icon › **Quit Clatch**), download the new .dmg and replace the app in
Applications. Your accounts stay as they are. On Windows run the new installer; on Linux install the
new .deb the same way as the first.

### Uninstalling

Open **Settings › Uninstall Clatch…**, choose the profile that stays in Claude, and click
**Uninstall Clatch**. That profile stays signed in and Claude works as if Clatch had never been
installed. Clatch's settings, backups, shortcuts, login entry, link handling and logs are removed,
then the app itself (Linux asks for your password for the package). The other profiles go to the
Trash / Recycle Bin: empty it to delete them for good. If Claude or you say no along the way,
nothing is removed.

On Linux you can also do it from a terminal: `clatch --uninstall "Profile name"`, then
`sudo apt purge clatch`.

Removing only the app (dragging it to the Trash, Windows' *Installed apps*, `apt remove`) leaves the
other profiles in Clatch's folder: `~/Library/Application Support/Clatch` on macOS,
`%LOCALAPPDATA%\Clatch` and `%LOCALAPPDATA%\Clatch-…` on Windows, `~/.config/Clatch` on Linux.

---

## Using it

### Adding your second account

At first Clatch knows one account: the one signed in to Claude right now ("Account 1").

1. Click the Clatch icon (menu bar on macOS, notification area on Windows and Linux), then
   **Add Another Account…**.
2. Give both accounts a name (your email address works well), then click **Quit Claude & Add**.
3. Claude quits. If a local session is running, Claude asks whether to quit; choose **Quit**.
   (If you choose **Cancel**, nothing changes: click **Ask Claude Again** or **Cancel** in Clatch.)
4. Clatch puts your first account's data aside and opens Claude fresh. Sign in with the other
   account.

That's it. Both accounts now show up in the Clatch menu.

### Switching

- **Click** an account in the Clatch menu, press **⌘1…⌘9** (macOS) or **Ctrl+1…Ctrl+9** (Windows,
  Linux) while Clatch's window is open, or
- use the **profile switcher** (below), or
- open a profile's **shortcut** (below).

In *one at a time* mode, Clatch asks Claude to quit, waits until Claude and all its background processes have closed, swaps
the accounts and opens Claude again. Usually that takes a couple of seconds.

On Windows, Claude is asked to close the same way Windows asks apps to close when it shuts down,
so Claude can still ask you first. If it doesn't close, quit it from its own notification area
icon; Clatch carries on by itself.

On Linux, Clatch asks Claude to quit the way the desktop does when you log out, so Claude can ask you
first here too. If you say no, **Ask Claude Again** asks once more (up to three times). Once Claude has
agreed and saved everything, Clatch makes sure nothing of it is left running; it never forces a Claude
that hasn't agreed.

### The profile switcher

Press **⌃⌥⌘C** (macOS), **Ctrl+Alt+Win+C** (Windows) or **Ctrl+Alt+Super+C** (Linux) and keep
holding the modifier keys. A floating panel (Liquid Glass on macOS 26+, Acrylic on Windows, libadwaita
on Linux) shows your profiles with the next one highlighted.

- Tap **C** again to move forward; **Shift+C** or **←** moves back, **→** forward.
- **Let go** of the modifier keys to open the highlighted profile. **Return/Enter** opens it at once,
  **Esc** cancels, and a click works too.

What "open" means depends on the mode: *one at a time* switches Claude to that account; *side by
side* brings that profile's Claude to the front, or starts it. While the switcher is open Clatch
reads the state of the modifier keys; nothing is watched once it closes. No accessibility or input
monitoring permission is needed.

On Linux, apps can't grab keys themselves (especially on Wayland), so Clatch asks the desktop:

- **GNOME 48 and later, KDE Plasma 5.27 and later** (and other desktops with the *GlobalShortcuts*
  portal): the desktop asks you once to confirm the shortcut, and you can change it there.
- **Older GNOME** (Ubuntu 22.04 and 24.04, Debian 12): Clatch adds a GNOME custom shortcut (*Settings ›
  Keyboard › Custom Shortcuts*). GNOME only reports the key press, so the switcher opens the
  highlighted profile a moment after your last press.
- **Other desktops**: add a shortcut in the desktop's keyboard settings that runs `clatch --switcher`.

### One at a time or side by side

Choose in **Settings › Profiles**.

| | One at a time (default) | Side by side |
|---|---|---|
| Claude windows | One | One per open profile |
| Accounts signed in and active at once | One | As many as are open |
| Switching | Claude closes, the account is swapped, Claude reopens | Instant: the profile's own Claude comes to the front |
| Profile shortcuts | Switch Claude to that profile | Open that profile's Claude, or bring it to the front |

**One at a time is the more conservative choice**: it's just like signing out and in, so only one
account is ever active from your computer. With side by side several of your accounts are signed in
and active at the same time from the same computer. Clatch asks you to confirm before turning it on;
please review [Anthropic's terms](https://www.anthropic.com/legal/consumer-terms) for how your
accounts may be used. Clatch doesn't change what any account is allowed to do.

Each profile keeps the **same folder in both modes**, so changing modes never signs anyone out.
Clatch backs up every profile's sign-in whenever the mode changes (the newest three are kept;
**Settings › Restore Sign-ins**). Turning side by side off politely closes every Claude except the
active profile's first; each Claude may ask you before closing, as usual.

Side-by-side options:

- **Send sign-ins to the profile that asked.** Signing in ends in the browser, which hands a
  `claude://` link back to Claude. With several Claudes open it could reach the wrong one, so Clatch
  becomes the handler for `claude://` links and passes each to the right profile: a profile that is
  waiting to sign in, otherwise the one you used last. Turning it off gives the links back to
  Claude. On macOS, the first delivery asks once for permission for Clatch to control Claude
  (*System Settings › Privacy & Security › Automation*). On Windows, if you once picked a default
  app for `claude` links yourself, choose Clatch in *Settings › Apps › Default apps* (Clatch shows a
  button for it).
- **Reopen profiles after Claude updates.** When Claude updates itself it closes; Clatch reopens the
  profiles that were open, on the new version.
- **Own taskbar button for each profile** (Windows): each profile's Claude gets its own taskbar
  group with its badged icon. macOS has no per-window Dock icons, and on Linux every Claude window
  belongs to the same app; keep the profile launchers in the Dock or dash instead.

On Linux, **Cowork works for one profile at a time** side by side: Claude's Cowork virtual machine
helper is shared by every Claude of your user account. Chat and Code work in every profile. On Linux
the sign-in routing uses the desktop's default app for `claude://` links (`~/.config/mimeapps.list`);
Claude takes it back each time it starts, and Clatch quietly takes it again.

### Profile shortcuts

**Settings › Profile launchers in Applications** (macOS) / **Profile shortcuts on the Desktop & Start
menu** (Windows), off until you turn it on. Each profile gets a shortcut with Claude's icon and the profile's
badge (its initial, or a letter or emoji you choose). Opening it opens Claude as that profile, and
starts Clatch first if needed. Shortcuts follow your profiles: renaming a profile renames its
shortcut, removing it removes it, and turning the setting off removes them all.

On macOS the launchers are tiny apps in `~/Applications/Clatch Profiles`; drag them to the Dock or
open them from Spotlight. On Windows the shortcuts are on the Desktop and in the Start menu
(*Clatch Profiles* folder), and can be pinned to the taskbar. On Linux they're in your app grid or
menu (search for "Claude –") and on the Desktop if you have one, and can be added to the dash.

### Editing a profile

**⋯ › Edit…** next to a profile:

- **Name**, **badge** (a letter or emoji; empty uses the name's first letter) and **colour**.
- **Environment variables** (`NAME=value`, one per line) and **extra flags** for that profile's
  Claude, applied whenever Clatch starts it. `--user-data-dir` is reserved: Clatch sets it.

The same menu has **Open/Bring to Front**, **Close Claude** and **Restart Claude** (side by side),
**Move Up/Down** and **Remove…**.

### Moving Code-tab chats

**Move Code Chats…** copies a chat from Claude's **Code** tab to another profile so you can carry on
there. Chats on claude.ai are stored by Anthropic per account and can't be moved.

### If Claude's data looks different

Clatch depends on how Claude Desktop stores its data, and Anthropic can change that in any update.
Before every switch Clatch checks that Claude's data folder is where it expects and contains what
it expects. If not, the switch stops *before anything is moved* and Clatch shows:

- what is different (for example "the data folder was not found", or "no longer contains
  config.json"), and any other folder where Claude may now keep its data;
- **Cancel**, which leaves everything as it is and reopens Claude, or **Continue Anyway**.

Continuing is not dangerous: Clatch only ever renames folders and never deletes anything. At worst
Claude starts signed out, or the switch has no effect. If you see this warning, please
[open an issue](https://github.com/AA-EION/Clatch/issues) so Clatch can be updated.

### Settings

| Setting | What it does |
|---|---|
| **Profiles** | *One at a time* or *side by side* (see above), plus the side-by-side options. |
| **Profile switcher** | The global shortcut. Click **Change** and type a new one, **Default** for ⌃⌥⌘C / Ctrl+Alt+Win+C, or **✕** / **Off** to turn it off. |
| **Profile launchers / shortcuts** | Off by default. One shortcut per profile, kept in step with your profiles; turning it off removes them. |
| **Reopen Claude after switching** | One at a time only. On by default. Off: Claude stays closed after a switch until you open it. |
| **Same MCP & tool settings for every account** | On by default. Your `claude_desktop_config.json` (MCP servers and other tools) follows you to every account. |
| **Check for updates daily** | On by default. Asks GitHub for newer Clatch releases at most once a day and shows a banner; it never downloads anything by itself. |
| **Open Clatch at login** | Start Clatch when you log in. macOS 13 and later (on older versions add it in *System Preferences › Users & Groups › Login Items*); always available on Windows. |
| **Restore Sign-ins…** | Puts a profile's sign-in back from one of the backups made when the mode changed. |
| **Show Accounts Folder** | Opens the folder where Clatch keeps the accounts that aren't active. |
| **Open Log** | Clatch's log (`~/Library/Logs/Clatch/clatch.log`, `%LOCALAPPDATA%\Clatch\clatch.log`, `~/.local/state/Clatch/clatch.log`). It never contains sign-in links or credentials. |

### Why ⌃⌥⌘C, Ctrl+Alt+Win+C and Ctrl+Alt+Super+C?

The default shortcut has to be something nothing else uses. macOS and mainstream apps leave
**Control-Option-Command** combinations free. The few system shortcuts with all three (⌃⌥⌘8,
⌃⌥⌘, and ⌃⌥⌘. for accessibility, ⌃⌥⌘⏏ to shut down) don't involve **C**, and Claude Desktop's own
shortcut is ⌥Space. C is for Claude.

On Windows, **Ctrl+Alt** alone is the **AltGr** key on many keyboard layouts (AltGr+C types "ć" on
Polish keyboards), and most **Win+letter** shortcuts are reserved by Windows. All three together,
Ctrl+Alt+Win+C, are free. Linux desktops follow the same rules for **Super** (the Windows key), so
Clatch uses the same combination there. If another app already uses the shortcut, Clatch (or your
desktop) tells you and you can pick another one.

---

## Troubleshooting

| Problem | What to try |
|---|---|
| **Clatch keeps "Waiting for Claude to quit/close"** | Claude may be showing a "quit?" dialog behind other windows. Answer it, or click **Cancel** in Clatch. On Windows you can also quit Claude from its notification area icon. |
| **"Claude's data looks different"** | Claude may have changed how it stores data. See [above](#if-claudes-data-looks-different). |
| **"Waiting for Claude to finish" doesn't end** | A Claude background process is still running. Wait a moment. On macOS, **Switch Anyway** is safe (see [How it works](docs/HOW-IT-WORKS.md)); on Windows Clatch has to wait, because Windows can't move a folder whose files are in use. |
| **The shortcut does nothing** | Another app may own it. Open **Settings**; Clatch shows a warning if the shortcut is taken. Pick another one. |
| **No Clatch icon on Linux** | Your desktop has no notification area (plain GNOME): add the *AppIndicator and KStatusNotifierItem Support* extension, or open Clatch from the app grid. |
| **The shortcut does nothing on Linux** | Open **Settings**: Clatch says how your desktop handles it. On GNOME 48+ and KDE, confirm the shortcut in the dialog your desktop shows the first time. |
| **Claude shows the wrong account** | Make sure you only switch with Clatch, not by signing out inside Claude. If you signed out, sign in again; the account in Clatch is simply refreshed. |
| **Anything else** | Open an [issue](https://github.com/AA-EION/Clatch/issues). |

---

## Common questions

**Does Claude Desktop support several accounts by itself?**
Not at the moment. It keeps one sign-in, which is why Clatch exists.

**Can I use two accounts at the same time?**
Yes, with **side by side** mode (Settings › Profiles): each profile runs its own Claude window.
The default, *one at a time*, keeps a single Claude and a single active account, which is the more
conservative choice. See [One at a time or side by side](#one-at-a-time-or-side-by-side).

**Is my data safe?**
Clatch never opens your sign-in data. It renames folders on your own disk, and it only does so
once Claude is completely closed. Nothing is deleted. Removing an account in Clatch moves its
data to the Trash.

**Does it affect Claude Code in the terminal?**
No. Clatch only switches the **Claude Desktop** app. The `claude` command-line tool keeps its own
sign-in.

**Does it need special permissions?**
No accessibility access, no input monitoring, no administrator password. The shortcut uses the
system's standard hot key service, which only tells Clatch when *its* shortcut is pressed. The one
exception is optional: routing sign-ins side by side on macOS asks once for permission to send
Claude the sign-in link (Automation).

---

## How it works (short version)

On macOS:

```
~/Library/Application Support/
├── Claude/                        ← what Claude Desktop uses: the active account
└── Clatch/
    ├── accounts.json              ← names and order of your accounts
    └── Accounts/
        └── <account id>/Claude/   ← each other account, waiting its turn
```

On Linux the layout is the same as on macOS, in `~/.config`: Claude's folder is `~/.config/Claude`
and Clatch's is `~/.config/Clatch`.

On Windows Claude's folder is `%APPDATA%\Claude` (classic installer) or
`%LOCALAPPDATA%\Claude-Data\claude_…` (current Microsoft Store/MSIX versions); the other profiles'
folders are `%LOCALAPPDATA%\Clatch-<id>`, next to it, and Clatch's own files are in
`%LOCALAPPDATA%\Clatch`.

*Side by side* uses the very same folders: the active profile's Claude runs on Claude's own folder,
and every other profile's Claude is started with `--user-data-dir=<its folder>`. Claude (an Electron
app) allows one instance per data folder, so each profile gets its own window and its own sign-in.

Claude Desktop keeps everything that makes up a sign-in (cookies, local storage, encrypted
tokens) in `~/Library/Application Support/Claude`. Switching moves that folder aside and moves
the other account's folder in. Both moves are instant renames on the same disk, recorded in a
journal first, so even a power cut halfway through gets finished the next time Clatch starts.

More detail: [docs/HOW-IT-WORKS.md](docs/HOW-IT-WORKS.md)

---

## For developers

### Building for macOS

You need **Xcode 26** or later (Swift 6.2 and the macOS 26 SDK). The app still runs on macOS 11.

```bash
swift test                    # unit tests
./scripts/build-app.sh        # → dist/Clatch.app (universal arm64 + x86_64)
./scripts/make-dmg.sh         # → dist/Clatch-<version>.dmg
open dist/Clatch.app
```

Local builds are signed ad hoc. To sign with your own certificate:

```bash
export CLATCH_SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)"
./scripts/build-app.sh && ./scripts/make-dmg.sh
```

### Building for Windows

You need the **.NET 10 SDK**, Visual Studio 2022 or later with the C++ build tools for x64 and ARM64
(NativeAOT), and **Inno Setup 6.3+** for the installer.

```powershell
dotnet test windows/tests/Clatch.Core.Tests    # unit tests (also run on macOS and Linux)
pwsh windows/scripts/build.ps1                 # → windows/out/Clatch-<version>-windows-setup.exe
```

### Building for Linux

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

### Layout

| Path | What's there |
|---|---|
| `Sources/ClatchCore` | Accounts, folder switching with journal and recovery, process scanning. No UI; unit-tested. |
| `Sources/Clatch` | The menu bar app: AppKit status item and popover, SwiftUI panel, Carbon hot key. |
| `Tests/ClatchCoreTests` | Switching, recovery after a crash, shared settings, shortcut rules. |
| `scripts/` | App bundle, DMG, icon and DMG background rendering, CI signing. |
| `windows/src/Clatch.Core` | The same engine in C#: accounts, journaled switching, fail-safe. No Windows APIs; unit-tested. |
| `windows/src/Clatch` | The Windows app: WinUI 3 flyout, notification area icon, hot key, Restart Manager, Claude detection. |
| `windows/installer` | Inno Setup script: one per-user installer for x64 and ARM64. |
| `Sources/ClatchLinux` | The Linux app: GTK 4 / libadwaita window and switcher, tray (StatusNotifierItem over D-Bus), shortcut (GlobalShortcuts portal), Claude's processes. |
| `Sources/CGtk` | The C API of GTK, libadwaita and GIO, for Swift. |
| `linux/` | The .deb (desktop entry, AppStream data), CI setup, stand-in Claude and end-to-end tests. |
| `.github/workflows` | CI on Apple silicon, Intel, Windows (x64, ARM64) and Linux (amd64, arm64); releases (DMG, Windows installer, .deb) from `v*` tags. |

### Releasing

`VERSION` holds the version for all three platforms. Bump it, then push a tag. A tag with a suffix publishes a prerelease:

```bash
git tag -a v0.1.0-beta.1 -m "Clatch 0.1.0 beta 1" && git push origin v0.1.0-beta.1
```

Stable tags need the signing and notarization secrets listed in
[`.github/workflows/release.yml`](.github/workflows/release.yml).

---

## Support & Donations

Clatch is free and open-source software. If it has been helpful to you, consider supporting its ongoing development:

<p align="center">
  <a href="https://www.paypal.com/donate/?business=juanesgtgt2%40gmail.com&no_recurring=0&item_name=Issen+Software+Group">
    <img src="https://img.shields.io/badge/Donate-PayPal-00457C.svg?logo=paypal&logoColor=white&style=for-the-badge" alt="Donate with PayPal">
  </a>
</p>

* **PayPal**: [Donate via PayPal](https://www.paypal.com/donate/?business=juanesgtgt2%40gmail.com&no_recurring=0&item_name=Issen+Software+Group)
* **PayPal Email**: `juanesgtgt2@gmail.com`

The **Donate** item at the bottom of the Clatch menu opens the same page.

---

## License

Copyright © 2026 Issen Software Group.

Clatch is free software: you can redistribute it and/or modify it under the terms of the
**GNU General Public License as published by the Free Software Foundation, either version 3 of
the License, or (at your option) any later version** (GPL-3.0-or-later). See [LICENSE](LICENSE).

Clatch is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even
the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

Clatch is an independent project. It is not made by, affiliated with or endorsed by Anthropic.
"Claude" is a trademark of Anthropic, PBC.
