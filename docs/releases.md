# Releases

The version is in `VERSION`, and nowhere else. `firmar.yml` stops if it does not match the one you type.

## Publishing a version

1. Change `VERSION` and merge to `main` with the tests passing.
2. The owner starts **Actions › Firmar release › Run workflow** from `main` with that same version. An agent may start it
   only if the owner asks. **solo_compilar** builds without signing or publishing.
3. Other machines install and open the signed files, and the run leaves a draft with them and `SHA256SUMS.txt`. Write
   the release notes in the draft and say which systems it covers.
4. The run deletes itself. Check each file against `SHA256SUMS.txt` and click **Publish release**, which creates the tag.

Sign only what will be published. If a signature fails, read why and delete the run by hand.

Versions with a suffix, such as `1.1.0-beta.1`, are pre-releases. The suffix goes in the tag and the file name; the app
shows `1.1.0`.

A published file is never replaced. Publish another version. The file for another system can be added if the app's code is
the same, as with Windows in 0.1.0.

## What each system does

| System | State |
|---|---|
| macOS | `firmar.yml` signs with Developer ID, notarizes and staples `Clatch-<version>-macOS-Universal.dmg` |
| Windows | `firmar.yml` signs `Clatch.exe` for x64 and ARM64, builds the installer and signs it: `Clatch-<version>-windows-setup.exe` |
| Linux | CI builds the `.deb` packages. How they are signed and where they are hosted is not decided |

A release covers macOS and Windows together, because the workflow does not reuse a published version.

The Windows key stays in Certum's cloud. The signing jobs open a session with a one-time code computed on the runner,
sign, and close it. No code of this project runs in them. The uninstaller that Inno Setup writes is not signed.

The notarization ticket is attached to the DMG, not to the app inside, so the first launch needs an internet connection.

Clatch looks for new versions in this repository's releases. It shows a notice and opens the page; it never downloads
anything.
