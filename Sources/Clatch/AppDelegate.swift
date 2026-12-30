// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Issen Software Group

import AppKit
import ClatchCore
import CoreServices

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var model: AppModel?
    private var statusItem: StatusItemController?
    /// Links that arrived before the model was ready (Clatch started by a link).
    private var earlyURLs: [URL] = []

    func applicationWillFinishLaunching(_ notification: Notification) {
        // Registered before launch finishes, so the link that started Clatch
        // (a profile launcher, or a claude:// sign-in) is not lost.
        NSAppleEventManager.shared().setEventHandler(self, andSelector: #selector(handleURLEvent(_:withReply:)),
                                                     forEventClass: AEEventClass(kInternetEventClass),
                                                     andEventID: AEEventID(kAEGetURL))
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard closeBeta() else { return NSApp.terminate(nil) }
        // Before anything reads the settings.
        let cameFromBeta = LegacyIdentifier.importSettings(into: .standard)
        let model = AppModel()
        self.model = model
        statusItem = StatusItemController(model: model)
        model.start(cameFromBeta: cameFromBeta)
        earlyURLs.forEach(model.handle(url:))
        earlyURLs.removeAll()
    }

    /// A beta with the old identifier can still be open, and macOS takes it for
    /// another app. Two Clatches must not manage the same accounts, so it is
    /// asked to quit, as with ⌘Q. Returns false if it is still there.
    private func closeBeta() -> Bool {
        let betas = NSRunningApplication.runningApplications(withBundleIdentifier: LegacyIdentifier.bundleID)
        guard !betas.isEmpty else { return true }
        betas.forEach { $0.terminate() }
        let deadline = Date().addingTimeInterval(5)
        while betas.contains(where: { !$0.isTerminated }), Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        if betas.allSatisfy(\.isTerminated) { return true }
        let alert = NSAlert()
        alert.messageText = "An older version of Clatch is still open"
        alert.informativeText = "Quit it from its icon in the menu bar, then open Clatch again."
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
        return false
    }

    @objc private func handleURLEvent(_ event: NSAppleEventDescriptor, withReply reply: NSAppleEventDescriptor) {
        guard let text = event.paramDescriptor(forKeyword: keyDirectObject)?.stringValue,
              let url = URL(string: text) else { return }
        if let model { model.handle(url: url) } else { earlyURLs.append(url) }
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool { true }
}
