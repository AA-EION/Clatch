// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Issen Software Group

import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Asks GitHub for Clatch's releases and picks the newest one above the
/// running version. Used by the Linux app (macOS keeps its own checker on
/// Apple's Foundation).
///
/// One URLSession serves the whole process and is never released. On Linux,
/// swift-corelibs-foundation crashes when a URLSession that has made an HTTPS
/// request is deallocated with libcurl 8.11 or later: tearing down its
/// `_MultiHandle` runs `curl_multi_cleanup`, whose socket callbacks take a
/// strong reference to the handle while it is being freed ("_MultiHandle
/// deallocated with non-zero retain count", SIGABRT; swift-corelibs-foundation
/// #5203, fix pending in #5491). Creating a session per check and letting it
/// go is exactly that, so the session must outlive every request.
public enum ReleaseCheck {
    public struct Update: Equatable, Sendable {
        public let version: String
        public let page: URL
        public init(version: String, page: URL) { self.version = version; self.page = page }
    }

    public static let releasesAPI = URL(string: "https://api.github.com/repos/Issen-Software-Group/Clatch/releases?per_page=15")!

    /// The process-wide session (ephemeral: no cookie store or cache folders in the user's home).
    /// Never invalidated and never released, on purpose (see above).
    public static let session: URLSession = URLSession(configuration: .ephemeral)

    /// Fetches the releases and calls `completion` on URLSession's queue (not the main thread).
    /// Never throws or traps: network errors, HTTP errors and unreadable answers are a `.failure`.
    public static func fetch(currentVersion: String, from url: URL = releasesAPI, timeout: TimeInterval = 15,
                             completion: @escaping @Sendable (Result<Update?, Error>) -> Void) {
        var request = URLRequest(url: url)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("Clatch/\(currentVersion)", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = timeout
        session.dataTask(with: request) { data, response, error in
            if let error { return completion(.failure(error)) }
            if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
                return completion(.failure(URLError(.badServerResponse, userInfo: [NSLocalizedDescriptionKey: "GitHub answered \(http.statusCode)"])))
            }
            guard let data, (try? JSONSerialization.jsonObject(with: data)) is [Any] else {
                return completion(.failure(URLError(.cannotParseResponse)))
            }
            completion(.success(newest(in: data, than: currentVersion)))
        }.resume()
    }

    /// The newest published release above the current version. Prereleases
    /// only count while you are running a prerelease yourself.
    public static func newest(in data: Data, than current: String) -> Update? {
        guard let releases = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]],
              let mine = AppVersion(current) else { return nil }
        let acceptPrerelease = !mine.prerelease.isEmpty
        let candidates = releases.compactMap { release -> (AppVersion, URL)? in
            guard (release["draft"] as? Bool) != true,
                  acceptPrerelease || (release["prerelease"] as? Bool) != true,
                  let tag = release["tag_name"] as? String, let version = AppVersion(tag),
                  let page = (release["html_url"] as? String).flatMap(URL.init(string:)) else { return nil }
            return (version, page)
        }
        guard let best = candidates.max(by: { $0.0 < $1.0 }), mine < best.0 else { return nil }
        return Update(version: best.0.description, page: best.1)
    }
}
