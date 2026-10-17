//
//  MovieLibraryViewModel.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import Foundation

/// Drives the diary actions of the movie details screen: favorite, watched and the user's review.
///
/// It reads everything from ``LibraryStore``, so the screen updates as soon as the diary changes,
/// including changes made from another screen.
@Observable
final class MovieLibraryViewModel {

    /// The movie on screen.
    let movie: Movie

    /// Whether the review editor is presented.
    var isEditingReview = false

    private let store: LibraryStore

    /// Creates the view model.
    ///
    /// - Parameters:
    ///   - movie: The movie on screen.
    ///   - store: The user's diary.
    init(movie: Movie, store: LibraryStore) {
        self.movie = movie
        self.store = store
    }

    private var entry: SavedMovie? {
        store.entry(for: movie.id)
    }

    /// Whether the movie is a favorite.
    var isFavorite: Bool {
        entry?.isFavorite ?? false
    }

    /// Whether the movie was watched.
    var isWatched: Bool {
        entry?.isWatched ?? false
    }

    /// Whether the user reviewed the movie.
    var hasReview: Bool {
        entry?.hasReview ?? false
    }

    /// The user's rating, from 1 to 5, or 0 without a review.
    var reviewRating: Int {
        entry?.reviewRating ?? 0
    }

    /// The text of the user's review.
    var reviewText: String {
        entry?.reviewText ?? ""
    }

    /// When the review was saved, formatted for display (for example "17 out. 2026").
    var reviewDate: String? {
        entry?.reviewedAt?.formatted(.dateTime.day().month(.abbreviated).year().locale(Locale(identifier: "pt_BR")))
    }

    /// Adds the movie to the favorites, or removes it.
    func toggleFavorite() {
        store.toggleFavorite(movie)
    }

    /// Marks the movie as watched, or unmarks it.
    func toggleWatched() {
        store.toggleWatched(movie)
    }

    /// Opens the review editor.
    func startReview() {
        isEditingReview = true
    }

    /// Builds the view model of the review editor, filled with the current review if there is one.
    func makeReviewEditor() -> ReviewEditorViewModel {
        ReviewEditorViewModel(movie: movie, store: store)
    }
}
