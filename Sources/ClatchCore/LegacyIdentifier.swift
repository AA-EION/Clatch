// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Issen Software Group

#if os(macOS)
import Foundation

/// The 0.1.0 betas for macOS used another bundle identifier. macOS keeps an
/// app's settings by identifier, so without this an update from a beta would
/// start with the default ones. Accounts are not affected: their folder does
/// not depend on it.
public enum LegacyIdentifier {
    public static let bundleID = "com.issen.clatch"
    private static let doneKey = "importedBetaSettings"

    /// Copies the beta's settings, once, without replacing any that are
    /// already set. The old ones stay, so going back to the beta still works.
    /// Returns whether there was something to copy.
    @discardableResult
    public static func importSettings(from legacyDomain: String = bundleID, into defaults: UserDefaults) -> Bool {
        guard !defaults.bool(forKey: doneKey) else { return false }
        defaults.set(true, forKey: doneKey)
        guard let old = defaults.persistentDomain(forName: legacyDomain) else { return false }
        // NS… and Apple… are the system's own notes about the old app.
        let settings = old.filter { !$0.key.hasPrefix("NS") && !$0.key.hasPrefix("Apple") }
        for (key, value) in settings where defaults.object(forKey: key) == nil { defaults.set(value, forKey: key) }
        return !settings.isEmpty
    }
}
#endif
