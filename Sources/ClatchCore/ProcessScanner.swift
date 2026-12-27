// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Issen Software Group

#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif
import Foundation

/// Finds processes whose executable lives under given folders.
///
/// Claude Desktop is more than its main process: Electron helpers (GPU,
/// renderer, network) live inside `Claude.app`, and local Claude Code sessions
/// run binaries stored in Claude's data folder. They usually exit together with
/// the app, but Clatch waits until none is left before it touches any file.
///
/// macOS: `proc_listallpids`/`proc_pidpath`; Linux: `/proc/<pid>/exe`. Both
/// work for the user's own processes without any special permission.
public enum ProcessScanner {
    /// Is this Claude's browser-extension helper? It is stored inside Claude, but
    /// the browser starts it and keeps it running after Claude quits. It does not
    /// use Claude's data folder, so Clatch neither waits for it nor ends it.
    public static func isBrowserHelper(_ executable: String) -> Bool {
        executable.hasSuffix("/chrome-native-host")
    }

    #if os(Linux)
    public static func pids(withExecutableUnder folders: [URL]) -> [pid_t] {
        let prefixes = folders.map { $0.standardizedFileURL.resolvingSymlinksInPath().path + "/" }
        guard !prefixes.isEmpty else { return [] }
        let me = getpid()
        return allPids().filter { pid in
            guard pid != me, let path = executable(of: pid) else { return false }
            return !isBrowserHelper(path) && prefixes.contains(where: { path.hasPrefix($0) })
        }
    }

    /// Every process id in /proc.
    public static func allPids() -> [pid_t] {
        guard let names = try? FileManager.default.contentsOfDirectory(atPath: "/proc") else { return [] }
        return names.compactMap { pid_t($0) }.filter { $0 > 0 }
    }

    /// The process's executable (readlink /proc/<pid>/exe); nil if it is gone or not ours.
    public static func executable(of pid: pid_t) -> String? {
        var buffer = [CChar](repeating: 0, count: 4096)
        let length = readlink("/proc/\(pid)/exe", &buffer, buffer.count - 1)
        guard length > 0 else { return nil }
        var path = String(decoding: buffer.prefix(length).map { UInt8(bitPattern: $0) }, as: UTF8.self)
        // A replaced binary (after an update) reads "… (deleted)".
        if path.hasSuffix(" (deleted)") { path.removeLast(" (deleted)".count) }
        return path
    }

    /// Is the process running? A zombie (exited, not yet reaped) is not.
    public static func isAlive(_ pid: pid_t) -> Bool {
        guard pid > 0, let stat = try? String(contentsOfFile: "/proc/\(pid)/stat", encoding: .utf8),
              let close = stat.lastIndex(of: ")") else { return false }
        let state = stat[stat.index(after: close)...].split(separator: " ").first
        return state != "Z" && state != "X"
    }

    /// The parent process id (field 4 of /proc/<pid>/stat).
    public static func parent(of pid: pid_t) -> pid_t? {
        guard let stat = try? String(contentsOfFile: "/proc/\(pid)/stat", encoding: .utf8),
              let close = stat.lastIndex(of: ")") else { return nil }
        let fields = stat[stat.index(after: close)...].split(separator: " ")
        return fields.count > 1 ? pid_t(fields[1]) : nil
    }
    #else
    public static func pids(withExecutableUnder folders: [URL]) -> [pid_t] {
        let prefixes = folders.map { $0.standardizedFileURL.resolvingSymlinksInPath().path + "/" }
        guard !prefixes.isEmpty else { return [] }

        var capacity = Int(proc_listallpids(nil, 0)) + 64
        guard capacity > 64 else { return [] }
        var pids = [pid_t](repeating: 0, count: capacity)
        let count = pids.withUnsafeMutableBufferPointer { buffer in
            Int(proc_listallpids(buffer.baseAddress, Int32(buffer.count * MemoryLayout<pid_t>.size)))
        }
        capacity = min(max(count, 0), pids.count)

        let me = getpid()
        var matches: [pid_t] = []
        // PROC_PIDPATHINFO_MAXSIZE is 4 * MAXPATHLEN; the macro is not imported into Swift.
        var buffer = [CChar](repeating: 0, count: 4 * Int(MAXPATHLEN))
        for pid in pids.prefix(capacity) where pid > 0 && pid != me {
            let length = buffer.withUnsafeMutableBufferPointer { pointer in
                proc_pidpath(pid, pointer.baseAddress, UInt32(pointer.count))
            }
            guard length > 0 else { continue }
            let path = String(decoding: buffer.prefix(Int(length)).map { UInt8(bitPattern: $0) },
                              as: UTF8.self)
            if !isBrowserHelper(path), prefixes.contains(where: { path.hasPrefix($0) }) {
                matches.append(pid)
            }
        }
        return matches
    }
    #endif
}
