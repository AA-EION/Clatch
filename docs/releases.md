# Releases

The version is in `VERSION`, and nowhere else. `firmar.yml` stops if it does not match the one you type.

## Publishing a version

1. Change `VERSION` and merge to `main` with the tests passing.
2. The owner starts **Actions › Firmar release › Run workflow** from `main` with that same version. An agent may start it
   only if the owner asks. **solo_compilar** builds without signing or publishing.
3. Another Mac installs and opens the signed file, and the run leaves a draft with the signed file and `SHA256SUMS.txt`. Write the release notes in the draft and say which
   systems it covers.
4. Compare the sums with the ones in the run's summary and click **Publish release**, which creates the tag.

Versions with a suffix, such as `1.1.0-beta.1`, are pre-releases. The suffix goes in the tag and the file name; the app
shows `1.1.0`.

A published file is never replaced. Publish another version.

## What each system does

| System | State |
|---|---|
| macOS | `firmar.yml` signs with Developer ID, notarizes and staples `Clatch-<version>-macOS-Universal.dmg` |
| Windows | CI builds an unsigned installer. Signing is not set up yet |
| Linux | CI builds the `.deb` packages. How they are signed and where they are hosted is not decided |

The notarization ticket is attached to the DMG, not to the app inside, so the first launch needs an internet connection.

Clatch looks for new versions in this repository's releases. It shows a notice and opens the page; it never downloads
anything.
