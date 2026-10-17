//
//  ReviewEditorViewModel.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import Foundation

/// Drives the sheet where the user writes or edits a review.
///
/// Changes stay in the view model until ``save()`` is called, so closing the sheet discards them.
@Observable
final class ReviewEditorViewModel {

    /// Longest review accepted.
    static let maxLength = 1000

    /// The reviewed movie.
    let movie: Movie

    /// `true` when the movie already had a review when the editor opened.
    let isEditing: Bool

    /// Rating from 1 to 5. 0 means "not rated yet".
    var rating: Int

    /// The text of the review. Change it through ``updateText(_:)`` to respect ``maxLength``.
    private(set) var text: String

    private let store: LibraryStore

    /// Creates the view model, starting from the existing review if there is one.
    init(movie: Movie, store: LibraryStore) {
        self.movie = movie
        self.store = store
        let entry = store.entry(for: movie.id)
        rating = entry?.reviewRating ?? 0
        text = entry?.reviewText ?? ""
        isEditing = entry?.hasReview ?? false
    }

    /// Replaces the text, cutting it at ``maxLength`` characters.
    func updateText(_ newText: String) {
        text = String(newText.prefix(Self.maxLength))
    }

    /// A review needs at least a rating.
    var canSave: Bool {
        (1...5).contains(rating)
    }

    /// How many characters can still be typed.
    var remainingCharacters: Int {
        Self.maxLength - text.count
    }

    /// Saves the review.
    ///
    /// - Returns: `true` when it was saved and the editor can close.
    @discardableResult
    func save() -> Bool {
        guard canSave else { return false }
        store.saveReview(for: movie, rating: rating, text: text)
        return store.errorMessage == nil
    }

    /// Deletes the existing review.
    func delete() {
        store.deleteReview(for: movie.id)
    }
}
