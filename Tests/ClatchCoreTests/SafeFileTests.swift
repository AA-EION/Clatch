// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Issen Software Group

import ClatchCore
import Foundation
import XCTest

final class SafeFileTests: XCTestCase {
    private var folder: URL!

    override func setUpWithError() throws {
        folder = FileManager.default.temporaryDirectory.appendingPathComponent("clatch-safefile-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws { try? FileManager.default.removeItem(at: folder) }

    /// Saves from many threads at once never leave a torn or half-written file, nor temporary files.
    func testConcurrentWritesAlwaysLeaveAValidFile() throws {
        let file = folder.appendingPathComponent("settings.json")
        let readers = DispatchGroup()
        nonisolated(unsafe) var torn = 0
        let tornLock = NSLock()
        DispatchQueue.concurrentPerform(iterations: 8) { writer in
            for n in 0..<200 {
                let payload = ["writer": writer, "n": n, "padding": String(repeating: "x", count: 512 * (n % 7))] as [String: Any]
                let data = try! JSONSerialization.data(withJSONObject: payload)
                try? SafeFile.write(data, to: file)
                if n % 10 == 0 {
                    readers.enter()
                    if let read = FileManager.default.contents(atPath: file.path),
                       (try? JSONSerialization.jsonObject(with: read)) == nil {
                        tornLock.lock(); torn += 1; tornLock.unlock()
                    }
                    readers.leave()
                }
            }
        }
        readers.wait()
        XCTAssertEqual(torn, 0, "a reader saw a half-written file")
        XCTAssertNotNil(try JSONSerialization.jsonObject(with: Data(contentsOf: file)))
        let names = try FileManager.default.contentsOfDirectory(atPath: folder.path)
        XCTAssertEqual(names, ["settings.json"], "no temporary files are left: \(names)")
    }

    func testRemovesLeftoversFromInterruptedSaves() throws {
        for name in [".dat.nosync1a2b.Xk3", ".dat.nosync9f.YYY", ".settings.json.clatch-tmp-999999-1", "accounts.json", "settings.json"] {
            try Data("{}".utf8).write(to: folder.appendingPathComponent(name))
        }
        try FileManager.default.createDirectory(at: folder.appendingPathComponent("Accounts"), withIntermediateDirectories: true)
        XCTAssertEqual(SafeFile.removeLeftovers(in: folder), 3)
        let names = try FileManager.default.contentsOfDirectory(atPath: folder.path).sorted()
        XCTAssertEqual(names, ["Accounts", "accounts.json", "settings.json"])
    }

    func testReportsAnUnwritableFolder() {
        let file = folder.appendingPathComponent("missing/settings.json")
        XCTAssertThrowsError(try SafeFile.write(Data("{}".utf8), to: file))
    }
}
