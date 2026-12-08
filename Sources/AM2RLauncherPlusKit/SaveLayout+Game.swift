import Foundation
@_exported import LauncherKit

// Profile names and save backups come from LauncherKit (S-022, S-023). AM2R's own words and rules are below.

public extension SaveLayout {
    /// AM2R writes config.ini and save1…save3 (plus .bak and per-slot files) into its save folder, all of it backed
    /// up. The save folder sits outside the profile (`GameRunner.saveFolder(for:)`), so only backups use this.
    static let am2r = SaveLayout(isBackup: { names in names.contains { $0 == "config.ini" || $0.hasPrefix("save") } })
}

public extension ProfileName {
    /// The name of a profile left empty.
    static let defaultName = "Community Updates"

    /// Trims spaces and line breaks and collapses inner runs of spaces; an empty name becomes "Community Updates".
    static func clean(_ text: String) -> String {
        clean(text, fallback: defaultName)
    }

    /// "Community Updates 1.5.5 Copy", then "… Copy 2", "… Copy 3" when those are taken.
    static func copy(of name: String, existing: [String]) -> String {
        copy(of: name, existing: existing, suffix: "Copy")
    }

    /// Folder name for saves kept after deleting a profile: "Community Updates 1.5.5 – 2026-11-03 14-05".
    static func keptSavesFolder(for name: String, date: Date, timeZone: TimeZone = .current) -> String {
        dated(clean(name), date: date, timeZone: timeZone)
    }
}

public extension SaveBackup.Failure {
    var message: String {
        switch self {
        case .noSaves: "This profile has no saves yet. Play once, then back up."
        case .notABackup: "This zip has no AM2R saves in it."
        case .failed(let reason): "Unable to finish: \(reason)"
        }
    }
}
