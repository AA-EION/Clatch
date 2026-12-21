// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Issen Software Group

import Foundation
#if canImport(Glibc)
import Glibc
#elseif canImport(Darwin)
import Darwin
#endif

/// Crash-safe file writes for Clatch's own files (settings.json, accounts.json,
/// the switch journal), used on Linux.
///
/// swift-corelibs-foundation's `Data.write(options: .atomic)` writes a
/// temporary `.dat.nosync<random>` next to the file and renames it over the
/// file. If the process dies in between, the temporary file stays behind
/// forever (seen as several `.dat.nosync*` files in ~/.config/Clatch after
/// crashes). Here every write goes through one lock, uses a temporary file
/// whose name says which file it belongs to, is flushed to disk, and is
/// renamed over the target; `removeLeftovers` cleans up what a crash left.
public enum SafeFile {
    private static let lock = NSLock()
    /// Our temporary files: ".<name>.clatch-tmp-<pid>-<n>".
    static let marker = ".clatch-tmp-"
    nonisolated(unsafe) private static var counter = 0

    /// Writes `data` to `url` atomically: either the old or the new content is there, never a mix.
    public static func write(_ data: Data, to url: URL, permissions: mode_t = 0o644) throws {
        lock.lock()
        defer { lock.unlock() }
        counter += 1
        let folder = url.deletingLastPathComponent()
        let temp = folder.appendingPathComponent(".\(url.lastPathComponent)\(marker)\(getpid())-\(counter)")
        let fd = open(temp.path, O_WRONLY | O_CREAT | O_TRUNC, permissions)
        guard fd >= 0 else { throw posixError(errno, temp) }
        var ok = data.withUnsafeBytes { buffer -> Bool in
            var offset = 0
            while offset < buffer.count {
                let n = Glibc_write(fd, buffer.baseAddress!.advanced(by: offset), buffer.count - offset)
                if n < 0 { if errno == EINTR { continue }; return false }
                offset += n
            }
            return true
        }
        let writeErrno = errno
        if ok { ok = fsync(fd) == 0 }
        close(fd)
        guard ok, rename(temp.path, url.path) == 0 else {
            let code = ok ? errno : writeErrno
            unlink(temp.path)
            throw posixError(code, url)
        }
    }

    /// Removes temporary files that an interrupted save left in `folder`: Foundation's
    /// `.dat.nosync*` and our own from other processes. Returns how many were removed.
    @discardableResult
    public static func removeLeftovers(in folder: URL, fileManager: FileManager = .default) -> Int {
        lock.lock()
        defer { lock.unlock() }
        let mine = "\(marker)\(getpid())-"
        var removed = 0
        for name in (try? fileManager.contentsOfDirectory(atPath: folder.path)) ?? []
        where name.hasPrefix(".dat.nosync") || (name.contains(marker) && !name.contains(mine)) {
            let path = folder.appendingPathComponent(name).path
            var isDirectory: ObjCBool = false
            guard fileManager.fileExists(atPath: path, isDirectory: &isDirectory), !isDirectory.boolValue else { continue }
            if (try? fileManager.removeItem(atPath: path)) != nil { removed += 1 }
        }
        return removed
    }

    private static func posixError(_ code: Int32, _ url: URL) -> Error {
        NSError(domain: NSPOSIXErrorDomain, code: Int(code),
                userInfo: [NSLocalizedDescriptionKey: "Could not save \(url.lastPathComponent): \(String(cString: strerror(code)))"])
    }
}

#if canImport(Glibc)
@inline(__always) private func Glibc_write(_ fd: Int32, _ buffer: UnsafeRawPointer, _ count: Int) -> Int { Glibc.write(fd, buffer, count) }
#else
@inline(__always) private func Glibc_write(_ fd: Int32, _ buffer: UnsafeRawPointer, _ count: Int) -> Int { Darwin.write(fd, buffer, count) }
#endif
