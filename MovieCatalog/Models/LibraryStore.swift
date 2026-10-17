//
//  LibraryStore.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import Foundation
import Observation
import SwiftData

/// The user's diary of movies, saved locally with SwiftData.
///
/// `LibraryStore` is the only type that talks to the `ModelContext`. View models call its methods and read
/// ``entries``; because the store is `@Observable`, every screen updates as soon as something changes.
/// It is created once by `MovieCatalogApp` and shared through the SwiftUI environment.
@Observable
final class LibraryStore {

    /// Every saved movie, most recently changed first.
    private(set) var entries: [SavedMovie] = []

    /// A message ready to be shown when the last operation failed. Reset it to `nil` after displaying it.
    var errorMessage: String?

    @ObservationIgnored private let container: ModelContainer
    private var context: ModelContext { container.mainContext }

    /// Creates a store.
    ///
    /// - Parameter container: The SwiftData container that holds `SavedMovie`.
    init(container: ModelContainer) {
        self.container = container
        reload()
    }

    /// A store that keeps everything in memory. Used by previews and tests.
    static func inMemory() -> LibraryStore {
        do {
            let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
            return LibraryStore(container: try ModelContainer(for: SavedMovie.self, configurations: configuration))
        } catch {
            fatalError("Could not create an in-memory store: \(error)")
        }
    }

    /// The store used by SwiftUI previews.
    static let preview = LibraryStore.inMemory()

    // MARK: - Reading

    /// The saved entry of a movie, if any.
    func entry(for movieID: Int) -> SavedMovie? {
        entries.first { $0.movieID == movieID }
    }

    // MARK: - Changing

    /// Adds the movie to the favorites, or removes it.
    func toggleFavorite(_ movie: Movie) {
        let entry = upsert(movie)
        entry.isFavorite.toggle()
        commit(entry)
    }

    /// Marks the movie as watched, or unmarks it.
    func toggleWatched(_ movie: Movie) {
        let entry = upsert(movie)
        entry.isWatched.toggle()
        entry.watchedAt = entry.isWatched ? .now : nil
        commit(entry)
    }

    /// Saves the user's review. Reviewing a movie also marks it as watched.
    ///
    /// - Parameters:
    ///   - movie: The reviewed movie.
    ///   - rating: The rating, clamped to `1...5`.
    ///   - text: The review text. Surrounding spaces are removed.
    func saveReview(for movie: Movie, rating: Int, text: String) {
        let entry = upsert(movie)
        entry.reviewRating = min(max(rating, 1), 5)
        entry.reviewText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        entry.reviewedAt = .now
        if !entry.isWatched {
            entry.isWatched = true
            entry.watchedAt = .now
        }
        commit(entry)
    }

    /// Deletes the user's review of a movie, keeping its favorite and watched marks.
    func deleteReview(for movieID: Int) {
        guard let entry = fetchEntry(movieID) else { return }
        entry.reviewRating = nil
        entry.reviewText = ""
        entry.reviewedAt = nil
        commit(entry)
    }

    /// Reloads ``entries`` from storage.
    func reload() {
        do {
            let descriptor = FetchDescriptor<SavedMovie>(sortBy: [SortDescriptor(\.updatedAt, order: .reverse)])
            entries = try context.fetch(descriptor)
        } catch {
            errorMessage = "Não foi possível carregar o seu diário."
        }
    }

    // MARK: - Helpers

    /// Returns the entry of the movie, creating it when needed and refreshing its copied information.
    private func upsert(_ movie: Movie) -> SavedMovie {
        if let entry = fetchEntry(movie.id) {
            entry.update(from: movie)
            return entry
        }
        let entry = SavedMovie(movie: movie)
        context.insert(entry)
        return entry
    }

    private func fetchEntry(_ movieID: Int) -> SavedMovie? {
        var descriptor = FetchDescriptor<SavedMovie>(predicate: #Predicate { $0.movieID == movieID })
        descriptor.fetchLimit = 1
        return try? context.fetch(descriptor).first
    }

    /// Stamps the change, drops entries that became empty and saves.
    private func commit(_ entry: SavedMovie) {
        entry.updatedAt = .now
        if entry.isEmpty {
            context.delete(entry)
        }
        do {
            try context.save()
        } catch {
            context.rollback()
            errorMessage = "Não foi possível salvar no seu diário."
        }
        reload()
    }
}
