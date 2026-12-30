// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Issen Software Group

#if os(macOS)
import XCTest
@testable import ClatchCore

final class LegacyIdentifierTests: XCTestCase {
    private let old = "clatch-tests.old.\(UUID().uuidString)"
    private let new = "clatch-tests.new.\(UUID().uuidString)"
    private var defaults: UserDefaults { UserDefaults(suiteName: new)! }

    override func tearDown() {
        UserDefaults.standard.removePersistentDomain(forName: old)
        UserDefaults.standard.removePersistentDomain(forName: new)
    }

    func testCopiesTheBetaSettingsOnceWithoutReplacing() {
        UserDefaults.standard.setPersistentDomain(
            ["sideBySide": true, "watchdog": false, "hotKey": Data([1, 2]), "NSWindow Frame": "x"], forName: old)
        defaults.set(true, forKey: "watchdog")

        XCTAssertTrue(LegacyIdentifier.importSettings(from: old, into: defaults))
        XCTAssertTrue(defaults.bool(forKey: "sideBySide"))
        XCTAssertEqual(defaults.data(forKey: "hotKey"), Data([1, 2]))
        XCTAssertTrue(defaults.bool(forKey: "watchdog"), "a setting already chosen wins")
        XCTAssertNil(defaults.object(forKey: "NSWindow Frame"))
        XCTAssertNotNil(UserDefaults.standard.persistentDomain(forName: old), "the beta keeps its settings")

        defaults.set(false, forKey: "sideBySide")
        XCTAssertFalse(LegacyIdentifier.importSettings(from: old, into: defaults))
        XCTAssertFalse(defaults.bool(forKey: "sideBySide"), "a later change is not undone")
    }

    func testNothingToCopy() {
        XCTAssertFalse(LegacyIdentifier.importSettings(from: old, into: defaults))
    }
}
#endif
