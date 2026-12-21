// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Issen Software Group

import CGtk
import ClatchCore
import Foundation
import Glibc

/// Clatch's diagnostic log, `$XDG_STATE_HOME/Clatch/clatch.log` (normally
/// `~/.local/state/Clatch/clatch.log`; the previous one is kept as
/// `clatch.log.old` once it passes 256 KB). Records what Clatch did, errors and
/// crashes (with a backtrace), each line with the thread it came from; never
/// account data or link contents.
///
/// When Clatch is not run from a terminal, its stderr goes to the log too, so
/// the Swift runtime's own fatal-error messages and GTK/GLib warnings are kept
/// next to Clatch's lines instead of only in the journal.
enum Log {
    static let fileURL: URL = ClatchPaths.xdg("XDG_STATE_HOME", ".local/state").appendingPathComponent("Clatch/clatch.log")

    nonisolated(unsafe) private static var fd: Int32 = -1
    nonisolated(unsafe) private static var alsoToStderr = true
    private static let lock = NSLock()

    /// Opens the log (call first thing in main) and installs the crash handler.
    static func start(header: String) {
        try? FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        if let size = (try? FileManager.default.attributesOfItem(atPath: fileURL.path))?[.size] as? Int, size > 256 * 1024 {
            let old = fileURL.appendingPathExtension("old")
            try? FileManager.default.removeItem(at: old)
            try? FileManager.default.moveItem(at: fileURL, to: old)
        }
        fd = open(fileURL.path, O_WRONLY | O_CREAT | O_APPEND | O_CLOEXEC, 0o644)
        if fd >= 0 && isatty(2) == 0 {
            dup2(fd, 2) // stderr into the log: runtime fatal errors, GLib warnings
            alsoToStderr = false
        }
        clatch_install_crash_handler(fd >= 0 ? fd : 2, header)
    }

    static func write(_ message: String) {
        let line = "\(timestamp()) [\(threadName())] \(message)\n"
        lock.lock()
        defer { lock.unlock() }
        line.utf8CString.withUnsafeBufferPointer { buffer in
            let count = buffer.count - 1
            if fd >= 0 { _ = Glibc.write(fd, buffer.baseAddress, count) }
            if alsoToStderr || fd < 0 { _ = Glibc.write(2, buffer.baseAddress, count) }
        }
    }

    private static func threadName() -> String {
        if Thread.isMainThread { return "main" }
        var name = [CChar](repeating: 0, count: 32)
        clatch_thread_name(&name, name.count)
        let text = String(cString: name)
        return text.isEmpty ? "thread" : text
    }

    private static func timestamp() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
        return formatter.string(from: Date())
    }
}
