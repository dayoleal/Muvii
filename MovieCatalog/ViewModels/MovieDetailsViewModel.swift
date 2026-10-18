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
    private let service: TMDbService

    /// Creates the view model.
    ///
    /// - Parameters:
    ///   - movie: The base movie taken from the list.
    ///   - service: Where the details come from. Tests pass a service backed by a stubbed session.
    ///   - loadsOnInit: When `true` the details are fetched right away.
    init(movie: Movie, service: TMDbService = .shared, loadsOnInit: Bool = true) {
        self.movie = movie
        self.service = service

        guard loadsOnInit else { return }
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
            async let detailTask = service.fetchMovieDetail(id: movie.id)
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
