// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Issen Software Group

import AppKit
import ClatchCore

/// The end of an uninstall: what macOS keeps about Clatch, then the app itself.
/// The profiles were already dealt with (see AppModel.uninstall).
@MainActor
enum Uninstaller {
    /// Clatch's identifier and the one the betas had: an update from a beta leaves its settings behind.
    private static var bundleIDs: [String] { [Bundle.main.bundleIdentifier ?? "com.issensoftware.clatch", LegacyIdentifier.bundleID] }

    static func removeAppAndQuit() {
        Log.remove()
        for id in bundleIDs { run("/usr/bin/tccutil", ["reset", "All", id]) } // the Automation permission
        removeLeftoversAfterExit()

        let app = Bundle.main.bundleURL
        var trashed = false
        if app.pathExtension == "app" {
            trashed = (try? FileManager.default.trashItem(at: app, resultingItemURL: nil)) != nil
        }
        let alert = NSAlert()
        if trashed {
            alert.messageText = "Clatch is uninstalled"
            alert.informativeText = "Claude keeps the profile you chose. Clatch and its folder, with any other profiles, are in the Trash."
        } else {
            alert.messageText = "One step left: drag Clatch to the Trash"
            alert.informativeText = "Claude keeps the profile you chose, and Clatch's folder, with any other profiles, is in the Trash. macOS did not let Clatch move the app itself; Finder shows it when you click OK."
        }
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
        if !trashed { NSWorkspace.shared.activateFileViewerSelecting([app]) }
        NSApp.terminate(nil)
    }

    /// Settings and caches that macOS itself may write as Clatch quits: a small
    /// shell waits for that, then deletes them. The paths are passed as
    /// arguments, never put into the script.
    private static func removeLeftoversAfterExit() {
        let library = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
        let paths = bundleIDs.flatMap { id in
            ["Preferences/\(id).plist", "Caches/\(id)", "HTTPStorages/\(id)",
             "HTTPStorages/\(id).binarycookies", "Saved Application State/\(id).savedState"]
        }.map { library.appendingPathComponent($0).path }
        let script = """
        pid=$1; id=$2; beta=$3; shift 3
        while /bin/kill -0 "$pid" 2>/dev/null; do /bin/sleep 0.2; done
        /usr/bin/defaults delete "$id" 2>/dev/null
        /usr/bin/defaults delete "$beta" 2>/dev/null
        /bin/rm -rf "$@"
        """
        run("/bin/sh", ["-c", script, "clatch-uninstall", String(getpid())] + bundleIDs + paths, wait: false)
    }

    private static func run(_ tool: String, _ arguments: [String], wait: Bool = true) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: tool)
        process.arguments = arguments
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        guard (try? process.run()) != nil, wait else { return }
        process.waitUntilExit()
    }
}
