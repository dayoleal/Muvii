//
//  MovieDetailsViewModel.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import Foundation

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

    var director: String {
        detail?.credits?.crew.first { $0.job == "Director" }?.name ?? "N/A"
    }

    var mainCast: [CastMember] {
        Array((detail?.credits?.cast ?? []).prefix(10))
    }
}
