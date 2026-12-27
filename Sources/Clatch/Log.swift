// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Issen Software Group

import Foundation

/// A small diagnostic log at ~/Library/Logs/Clatch/clatch.log (kept under
/// 256 KB). Records what Clatch did and any error, never account data or
/// link contents.
enum Log {
    static let fileURL: URL = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("Logs/Clatch/clatch.log")

    private static let queue = DispatchQueue(label: "clatch.log")

    /// Set (on the queue) once the log was removed for good.
    nonisolated(unsafe) private static var removed = false

    /// Uninstalling: deletes the log folder; nothing is written afterwards.
    static func remove() {
        queue.sync {
            removed = true
            try? FileManager.default.removeItem(at: fileURL.deletingLastPathComponent())
        }
    }

    static func write(_ message: String) {
        let line = "\(timestamp()) \(message)\n"
        queue.async {
            guard !removed else { return }
            let fm = FileManager.default
            try? fm.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            if let size = (try? fm.attributesOfItem(atPath: fileURL.path))?[.size] as? Int, size > 256 * 1024 {
                let old = fileURL.appendingPathExtension("old")
                try? fm.removeItem(at: old)
                try? fm.moveItem(at: fileURL, to: old)
            }
            if let handle = try? FileHandle(forWritingTo: fileURL) {
                handle.seekToEndOfFile()
                handle.write(Data(line.utf8))
                try? handle.close()
            } else {
                try? Data(line.utf8).write(to: fileURL)
            }
        }
    }

    private static func timestamp() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
        return formatter.string(from: Date())
    }
}
