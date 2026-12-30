# AGENTS.md

Rules for AI agents, and people, working on Clatch. `CLAUDE.md` and `GEMINI.md` only point here. If the code and a
document disagree, trust the code and fix the document.

## What Clatch is

Clatch switches between Claude Desktop accounts without signing out. It lives in the menu bar on macOS and in the
notification area on Windows and Linux. It keeps each account's data folder and either swaps them, one at a time, or
opens a separate Claude for each, side by side.

## Hard rules

These are decisions of the maintainer. If one seems wrong, keep to it and say so in your pull request.

**Product**
- Never read, store, log or send credentials or sign-in links. Clatch only moves and copies Claude's own files.
- Never delete an account's data. Folders are renamed; a removed profile goes to the Trash.
- Move nothing until every Claude process that uses the folder has closed, and write the journal first.
- If Claude's data does not look as expected, stop before moving anything and ask.
- Never force a Claude that has not agreed to quit.
- Nothing polls while the panel and the switcher are closed. The only network request is the optional daily update check.

**License and identity**
- GPL-3.0-or-later. Nothing with a license that is incompatible with it may come in.
- The rights holder is Issen Software Group. Published identifiers never change without the owner: `com.issensoftware.clatch` on
  macOS, `com.issensoftware.Clatch` on Linux, and on Windows the `AppId` in `windows/installer/Clatch.iss` and
  `IssenSoftware.Clatch.Profile.<id>` for each profile's taskbar button.
- No secrets, certificates, personal data or personal paths in the repository. Never ask for the value of a secret.
- Secrets and environment variables keep one name everywhere, in capitals and English, without the name of the app unless
  the app itself reads them. Do not rename a secret without the owner.
- Third-party code and assets are listed in `THIRD_PARTY_NOTICES.md`, in the same pull request.

**Text**
- Read the text aloud. If nobody would say it that way, rewrite it. No advert tone and no filler.
- Write each language directly from the facts. Do not translate sentence by sentence. Before writing, look up in that
  language what gives away machine-written and literally translated text.
- Ask someone who has not seen the other language to read it, then check it in place: the button, the window, the README.
- One term for each thing. The glossary is in [docs/development.md](docs/development.md).
- An error says what happened and what to do. Technical detail goes apart.
- State real limits, and do not announce something nobody has seen working.
- Do not name other companies' programs, except where a license or compatibility requires it.
- If the app is translated, a new text goes in every language in the same pull request.

**CI**
- Open pull requests as drafts, and mark them ready only when the work is complete: that starts the full tests.
- Test on your own machine first, and push related commits together.
- Re-run only the job that failed, and only once. Never re-run to check something cosmetic.
- Do not add jobs, systems, schedules or `push` on other branches without saying why in the pull request.

**Signing and releases**
- Signed releases are made only with `.github/workflows/firmar.yml`. Do not change its name, its triggers or its signing
  jobs without the owner's approval.
- Do not use `secrets.*` in other workflows, and do not ask for certificates, passwords, keys or codes.
- Keep the standard names of secrets and variables. Do not change them or invent others.
- Do not use `pull_request_target`.
- The signing job never runs scripts from this repository. Its cleaning steps erase the certificate before and after
  each signature: do not remove them.
- Sign only what will be published. Test workflow changes with `solo_compilar`.
- The signing logs do not show who signs or with which certificate. Do not add steps that print it.
- `borrar-firma.yml` deletes each signing run once it has left its draft. Do not remove it. If a signature fails, delete
  its run by hand after reading why.
- Do not start a signature, merge or publish a release unless the owner asked for it.

## Current design choices

How things are built today, and why. Unlike the rules, these are open to change: bring evidence, such as a failing
test or a measurement.

- `Sources/ClatchCore` has the engine for macOS and Linux, without UI. `windows/src/Clatch.Core` is the same engine in C#.
  A change in one usually belongs in the other.
- The install window of the DMG is laid out by Finder while compiling. The signing job only replaces the app inside.
- Dependencies are the system's own frameworks, .NET and the Windows App SDK. The reasons are in
  [docs/how-it-works.md](docs/how-it-works.md).

## Traps

Things that cost time to find out. Say how each one was checked.

- A DMG window written with `dmgbuild` has no background on macOS 15 and 26; one written by Finder does. Seen in CI
  screenshots.
- `hdiutil create -srcfolder` leaves `.VolumeIcon.icns` out. `make-dmg.sh` copies it onto the mounted volume.
- On Linux, releasing a `URLSession` that made an HTTPS request crashes with libcurl 8.11 or later. One session lives as
  long as the process. The `linux-new-libcurl` job covers it.
- On Linux, each signal asks Claude to quit only once: a second SIGTERM would kill it.
- The 0.1.0 betas for macOS were `com.issen.clatch`. `LegacyIdentifier.swift` brings their settings over. The *Open at
  login* entry and the Automation permission cannot be moved: macOS ties them to the identifier.
- On Windows a folder cannot be moved while one of its files is open.

## Before you finish

- [ ] `swift test` and `dotnet test windows/tests/Clatch.Core.Tests` pass, with tests for what changed.
- [ ] README, `docs/` and the release notes match the change.
- [ ] The pull request says what was tested, where, and what was not.
- [ ] The version is unchanged, unless the change is meant to be released.

## Where things are

[docs/development.md](docs/development.md) has the source layout, [docs/how-it-works.md](docs/how-it-works.md) the
design and [docs/releases.md](docs/releases.md) the publishing process.
