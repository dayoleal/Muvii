//
//  SecretsTests.swift
//  MovieCatalogTests
//
//  Created by Dayô Araújo on 17/10/26.
//

import Foundation
import Testing
@testable import MovieCatalog

@MainActor
@Suite("Secrets")
struct SecretsTests {

    /// Writes a property list to a temporary file.
    private func makePlist(_ values: [String: Any]) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Secrets-\(UUID().uuidString).plist")
        let data = try PropertyListSerialization.data(fromPropertyList: values, format: .xml, options: 0)
        try data.write(to: url)
        return url
    }

    @Test func readsAValueFromThePlist() throws {
        let url = try makePlist(["TMDB_ACCESS_TOKEN": "abc123"])

        let secrets = Secrets(plistURL: url, environment: [:])

        #expect(secrets["TMDB_ACCESS_TOKEN"] == "abc123")
    }

    @Test func trimsWhitespaceAndNewlines() throws {
        let url = try makePlist(["TMDB_ACCESS_TOKEN": "  abc123 \n"])

        #expect(Secrets(plistURL: url, environment: [:])["TMDB_ACCESS_TOKEN"] == "abc123")
    }

    @Test func anEmptyValueCountsAsMissing() throws {
        let url = try makePlist(["TMDB_ACCESS_TOKEN": ""])

        #expect(Secrets(plistURL: url, environment: [:])["TMDB_ACCESS_TOKEN"] == nil)
    }

    @Test func theTemplateAndMissingFilesHaveNoValues() {
        #expect(Secrets(plistURL: nil, environment: [:])["TMDB_ACCESS_TOKEN"] == nil)

        let missing = FileManager.default.temporaryDirectory.appendingPathComponent("does-not-exist.plist")
        #expect(Secrets(plistURL: missing, environment: [:])["TMDB_ACCESS_TOKEN"] == nil)
    }

    @Test func aFileThatIsNotAPropertyListHasNoValues() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Secrets-\(UUID().uuidString).plist")
        try Data("not a plist".utf8).write(to: url)

        #expect(Secrets(plistURL: url, environment: [:])["TMDB_ACCESS_TOKEN"] == nil)
    }

    @Test func valuesThatAreNotStringsAreIgnored() throws {
        let url = try makePlist(["TMDB_ACCESS_TOKEN": 42])

        #expect(Secrets(plistURL: url, environment: [:])["TMDB_ACCESS_TOKEN"] == nil)
    }

    @Test func theEnvironmentIsUsedWhenTheFileHasNoValue() throws {
        let url = try makePlist(["TMDB_ACCESS_TOKEN": ""])

        let secrets = Secrets(plistURL: url, environment: ["TMDB_ACCESS_TOKEN": "from-env"])

        #expect(secrets["TMDB_ACCESS_TOKEN"] == "from-env")
    }

    @Test func theFileWinsOverTheEnvironment() throws {
        let url = try makePlist(["TMDB_ACCESS_TOKEN": "from-file"])

        let secrets = Secrets(plistURL: url, environment: ["TMDB_ACCESS_TOKEN": "from-env"])

        #expect(secrets["TMDB_ACCESS_TOKEN"] == "from-file")
    }
}
