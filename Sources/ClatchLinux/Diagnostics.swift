// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Issen Software Group

import CGtk
import Foundation
import Glibc

/// What a bug report needs to know about the machine, written to the log at startup.
@MainActor
enum Diagnostics {
    /// Clatch, GTK, libadwaita and libcurl versions, the system, the session and renderer settings.
    static func environment() -> String {
        let env = ProcessInfo.processInfo.environment
        var system = utsname()
        uname(&system)
        let kernel = withUnsafeBytes(of: &system.release) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
        let machine = withUnsafeBytes(of: &system.machine) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
        let os = (try? String(contentsOfFile: "/etc/os-release", encoding: .utf8))?
            .split(separator: "\n").first { $0.hasPrefix("PRETTY_NAME=") }
            .map { $0.dropFirst("PRETTY_NAME=".count).trimmingCharacters(in: CharacterSet(charactersIn: "\"")) } ?? "?"
        let nvidia = (try? String(contentsOfFile: "/proc/driver/nvidia/version", encoding: .utf8))?
            .split(separator: "\n").first.map { "; NVIDIA: \($0.trimmingCharacters(in: .whitespaces))" } ?? ""
        let gtk = "\(gtk_get_major_version()).\(gtk_get_minor_version()).\(gtk_get_micro_version())"
        let adw = "\(adw_get_major_version()).\(adw_get_minor_version()).\(adw_get_micro_version())"
        let curl = String(cString: curl_version())
        func value(_ name: String) -> String { env[name].map { $0.isEmpty ? "(empty)" : $0 } ?? "-" }
        return "Clatch \(AppModel.version) on \(os), kernel \(kernel) \(machine); GTK \(gtk), libadwaita \(adw); \(curl); "
            + "session \(value("XDG_SESSION_TYPE")), desktop \(value("XDG_CURRENT_DESKTOP")), "
            + "GDK_BACKEND=\(value("GDK_BACKEND")), GSK_RENDERER=\(value("GSK_RENDERER"))\(nvidia)"
    }

    /// The renderer GTK picked for a window, and the display backend.
    static func renderer(of window: GPtr) -> String {
        let renderer = gtk_native_get_renderer(window.t()).map { String(cString: clatch_type_name(GPtr($0))) } ?? "not realized"
        let display = gtk_widget_get_display(window.t()).map { String(cString: clatch_type_name(GPtr($0))) } ?? "?"
        return "renderer \(renderer), display \(display)"
    }
}
