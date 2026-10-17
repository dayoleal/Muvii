//
//  SavedMovie.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import Foundation
import SwiftData

/// A movie the user keeps in their diary: favorited, watched and/or reviewed.
///
/// It stores a copy of the movie's basic information, so the diary works offline and can open the details
/// screen without asking TMDb first. An entry that is neither favorite, watched nor reviewed is removed by
/// ``LibraryStore``.
@Model
final class SavedMovie {

    /// TMDb identifier of the movie. There is at most one entry per movie.
    @Attribute(.unique) var movieID: Int

    var title: String
    var originalTitle: String
    var overview: String
    var posterPath: String?
    var backdropPath: String?
    var releaseDate: String
    var voteAverage: Double
    var voteCount: Int
    var genreIDs: [Int]
    var originalLanguage: String

    /// Whether the user marked the movie as a favorite.
    var isFavorite: Bool

    /// Whether the user has watched the movie.
    var isWatched: Bool

    /// When the movie was marked as watched.
    var watchedAt: Date?

    /// The user's rating, from 1 to 5, or `nil` when there is no review.
    var reviewRating: Int?

    /// The text of the user's review. Empty when the review has only a rating.
    var reviewText: String

    /// When the review was last saved.
    var reviewedAt: Date?

    /// When the entry last changed. The diary is sorted by it.
    var updatedAt: Date

    /// Creates an empty entry for a movie.
    init(movie: Movie, now: Date = .now) {
        movieID = movie.id
        title = movie.title
        originalTitle = movie.originalTitle
        overview = movie.overview
        posterPath = movie.posterPath
        backdropPath = movie.backdropPath
        releaseDate = movie.releaseDate
        voteAverage = movie.voteAverage
        voteCount = movie.voteCount
        genreIDs = movie.genreIds
        originalLanguage = movie.originalLanguage
        isFavorite = false
        isWatched = false
        watchedAt = nil
        reviewRating = nil
        reviewText = ""
        reviewedAt = nil
        updatedAt = now
    }
}

extension SavedMovie {

    /// `true` when the user rated the movie.
    var hasReview: Bool {
        reviewRating != nil
    }

    /// `true` when the entry no longer holds anything for the user and can be removed.
    var isEmpty: Bool {
        !isFavorite && !isWatched && !hasReview
    }

    /// Poster of the movie.
    var posterURL: URL? {
        guard let posterPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(posterPath)")
    }

    /// Release year, or an empty string when unknown.
    var releaseYear: String {
        String(releaseDate.prefix(4))
    }

    /// Rebuilds the TMDb movie, so the entry can open the details screen.
    var asMovie: Movie {
        Movie(
            id: movieID,
            title: title,
            originalTitle: originalTitle,
            overview: overview,
            posterPath: posterPath,
            backdropPath: backdropPath,
            releaseDate: releaseDate,
            voteAverage: voteAverage,
            voteCount: voteCount,
            popularity: 0,
            genreIds: genreIDs,
            adult: false,
            video: false,
            originalLanguage: originalLanguage
        )
    }

    /// Refreshes the copied information with newer data from TMDb.
    func update(from movie: Movie) {
        title = movie.title
        originalTitle = movie.originalTitle
        overview = movie.overview
        posterPath = movie.posterPath
        backdropPath = movie.backdropPath
        releaseDate = movie.releaseDate
        voteAverage = movie.voteAverage
        voteCount = movie.voteCount
        if !movie.genreIds.isEmpty { genreIDs = movie.genreIds }
        originalLanguage = movie.originalLanguage
    }
}
