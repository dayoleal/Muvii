//
//  Secrets.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import Foundation

/// Reads credentials that must never be committed to the repository.
struct Secrets {
    private let values: [String: String]
    private let environment: [String: String]

    /// Creates a reader.
    ///
    /// - Parameters:
    ///   - plistURL: The `Secrets.plist` file. `nil` or an unreadable file means "no values".
    ///   - environment: Fallback used when the file has no value for a key.
    init(plistURL: URL?, environment: [String: String] = ProcessInfo.processInfo.environment) {
        self.environment = environment

        guard
            let plistURL,
            let data = try? Data(contentsOf: plistURL),
            let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any]
        else {
            self.values = [:]
            return
        }
        self.values = plist.compactMapValues { $0 as? String }
    }

    /// The value for a key, trimmed, or `nil` when it is missing or empty.
    subscript(key: String) -> String? {
        Self.clean(values[key]) ?? Self.clean(environment[key])
    }

    /// The secrets bundled with the app.
    static let main = Secrets(plistURL: Bundle.main.url(forResource: "Secrets", withExtension: "plist"))

    private static func clean(_ value: String?) -> String? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else {
            return nil
        }
        return trimmed
    }
}
