//
//  MovieDetailsViewModel.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import Foundation

/// A view model responsible for fetching and managing detailed information for a specific movie
@Observable
class MovieDetailViewModel {
    var detail: MovieDetail?
    var isLoading = true
    var error: String?

    let movie: Movie

    init(movie: Movie) {
        self.movie = movie
        
        Task {
            await load()
        }
    }

    /// Asynchronously fetches the detailed movie data from the TMDB API and updates the state
    ///
    /// This method manages the `isLoading` and `error` states and populates
    /// the `detail` property upon success
    func load() async {
        isLoading = true
        error = nil
        
        do {
            async let detailTask = TMDbService.shared.fetchMovieDetail(id: movie.id)
            let d = try await detailTask
            detail = d
        } catch {
            self.error = error.localizedDescription
        }
        
        isLoading = false
    }

    /// A computed property that extracts the director's name from the movie's crew credits
    ///
    /// - Returns: The name of the director, or `"N/A"` if not found
    var director: String {
        detail?.credits?.crew.first { $0.job == "Director" }?.name ?? "N/A"
    }

    /// A computed property that returns a limited list of the primary cast members.
    ///
    /// - Returns: An array containing up to the first 10 `CastMember` objects.
    var mainCast: [CastMember] {
        Array((detail?.credits?.cast ?? []).prefix(10))
    }
}
