// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Issen Software Group

import ClatchCore
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
#if canImport(Glibc)
import Glibc
#else
import Darwin
#endif
import XCTest

/// The update check must never take Clatch down: a refused connection, a
/// server that never answers and an HTTP error all end in a `.failure`.
final class ReleaseCheckTests: XCTestCase {
    func testPicksTheNewestRelease() throws {
        let json = """
        [{"tag_name":"v0.1.0","html_url":"https://example.com/a","draft":false,"prerelease":false},
         {"tag_name":"v0.2.0-beta.1","html_url":"https://example.com/b","draft":false,"prerelease":true},
         {"tag_name":"v0.3.0","html_url":"https://example.com/c","draft":true,"prerelease":false}]
        """
        let data = Data(json.utf8)
        XCTAssertEqual(ReleaseCheck.newest(in: data, than: "0.1.0-beta.1")?.version, "0.2.0-beta.1")
        XCTAssertEqual(ReleaseCheck.newest(in: data, than: "0.0.9")?.version, "0.1.0", "stable builds ignore prereleases")
        XCTAssertNil(ReleaseCheck.newest(in: data, than: "0.2.0"))
        XCTAssertNil(ReleaseCheck.newest(in: Data("not json".utf8), than: "0.1.0"))
    }

    /// One session for the process: freeing a URLSession after an HTTPS request
    /// aborts on Linux with libcurl 8.11+ (swift-corelibs-foundation #5203).
    func testEveryCheckSharesOneSession() {
        XCTAssertTrue(ReleaseCheck.session === ReleaseCheck.session)
    }

    func testFailsCleanlyWhenNothingListens() throws {
        let port = try LoopbackServer.unusedPort()
        let result = fetch(URL(string: "http://127.0.0.1:\(port)/releases")!, timeout: 5)
        guard case .failure = result else { return XCTFail("expected a failure, got \(String(describing: result))") }
    }

    func testFailsCleanlyWhenTheServerNeverAnswers() throws {
        let server = try LoopbackServer { _ in nil } // accepts, reads, never answers
        let started = Date()
        let result = fetch(server.url, timeout: 1)
        guard case .failure = result else { return XCTFail("expected a timeout, got \(String(describing: result))") }
        XCTAssertLessThan(Date().timeIntervalSince(started), 10)
        server.stop()
    }

    func testFailsOnAnHTTPError() throws {
        let server = try LoopbackServer { _ in "HTTP/1.1 403 Forbidden\r\nContent-Length: 2\r\nConnection: close\r\n\r\n{}" }
        let result = fetch(server.url, timeout: 5)
        guard case .failure = result else { return XCTFail("expected a failure, got \(String(describing: result))") }
        server.stop()
    }

    func testReadsAnAnswer() throws {
        let body = #"[{"tag_name":"v9.0.0","html_url":"https://example.com/r","draft":false,"prerelease":false}]"#
        let server = try LoopbackServer { _ in
            "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: \(body.utf8.count)\r\n\r\n\(body)"
        }
        let result = fetch(server.url, timeout: 5)
        guard case .success(let update) = result else { return XCTFail("expected an answer, got \(String(describing: result))") }
        XCTAssertEqual(update?.version, "9.0.0")
        server.stop()
    }

    /// The crash itself needs HTTPS and libcurl 8.11+, so this runs only where CI
    /// sets CLATCH_HTTPS_REGRESSION_URL (in an image with a new libcurl). With a
    /// session per check, the process aborted after the first one; with the
    /// shared session every check completes.
    func testRepeatedHTTPSChecksDoNotCrash() throws {
        guard let raw = ProcessInfo.processInfo.environment["CLATCH_HTTPS_REGRESSION_URL"], let url = URL(string: raw) else {
            throw XCTSkip("set CLATCH_HTTPS_REGRESSION_URL to an HTTPS URL to run this")
        }
        for _ in 1...5 {
            XCTAssertNotNil(fetch(url, timeout: 20), "every check completes")
            Thread.sleep(forTimeInterval: 0.3)
        }
    }

    private func fetch(_ url: URL, timeout: TimeInterval) -> Result<ReleaseCheck.Update?, Error>? {
        let done = expectation(description: "check finished")
        nonisolated(unsafe) var outcome: Result<ReleaseCheck.Update?, Error>?
        ReleaseCheck.fetch(currentVersion: "0.1.0", from: url, timeout: timeout) { result in
            outcome = result
            done.fulfill()
        }
        wait(for: [done], timeout: timeout + 10)
        return outcome
    }
}

/// A one-thread HTTP server on 127.0.0.1 for tests. `answer` gets the request
/// and returns the raw response, or nil to keep the connection open without answering.
final class LoopbackServer: @unchecked Sendable {
    let url: URL
    private let fd: Int32
    private var running = true
    private var held: [Int32] = []

    init(answer: @escaping @Sendable (String) -> String?) throws {
        #if canImport(Glibc)
        let sock = socket(AF_INET, Int32(SOCK_STREAM.rawValue), 0)
        #else
        let sock = socket(AF_INET, SOCK_STREAM, 0)
        #endif
        fd = sock
        var address = sockaddr_in()
        #if canImport(Darwin)
        address.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
        #endif
        address.sin_family = sa_family_t(AF_INET)
        address.sin_addr.s_addr = inet_addr("127.0.0.1")
        address.sin_port = 0
        let bound = withUnsafePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { bind(sock, $0, socklen_t(MemoryLayout<sockaddr_in>.size)) }
        }
        guard bound == 0, listen(sock, 8) == 0 else { throw URLError(.cannotConnectToHost) }
        url = URL(string: "http://127.0.0.1:\(LoopbackServer.port(of: sock))/releases")!
        let thread = Thread { [self] in
            while running {
                let client = accept(fd, nil, nil)
                guard client >= 0 else { break }
                var buffer = [UInt8](repeating: 0, count: 8192)
                let n = read(client, &buffer, buffer.count)
                let request = String(decoding: buffer.prefix(max(n, 0)), as: UTF8.self)
                if let response = answer(request) {
                    _ = response.utf8CString.withUnsafeBufferPointer { write(client, $0.baseAddress, $0.count - 1) }
                    close(client)
                } else {
                    held.append(client)
                }
            }
        }
        thread.start()
    }

    func stop() {
        running = false
        shutdown(fd, Int32(SHUT_RDWR))
        close(fd)
        held.forEach { close($0) }
    }

    static func port(of fd: Int32) -> UInt16 {
        var address = sockaddr_in()
        var length = socklen_t(MemoryLayout<sockaddr_in>.size)
        _ = withUnsafeMutablePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { getsockname(fd, $0, &length) }
        }
        return UInt16(bigEndian: address.sin_port)
    }

    /// A port nothing listens on (bound, then closed).
    static func unusedPort() throws -> UInt16 {
        let server = try LoopbackServer { _ in nil }
        let port = UInt16(server.url.port ?? 0)
        server.stop()
        return port
    }
}
