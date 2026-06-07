//
//  MovieDetailBanner.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// A view that displays the banner image for the movie details screen
///
/// `MovieDetailBanner` attempts to load the movie's backdrop image first; if
/// unavailable it falls back to the poster image.
struct MovieDetailBanner: View {
    @State var viewModel: MovieDetailViewModel
    
    var body: some View {
        VStack(alignment: .center) {
            TMDbImageView(url: viewModel.movie.backdropURL ?? viewModel.movie.posterURL)
                .frame(width: 380, height: 280)
        }
    }
}

#Preview {
    let mockMovie = Movie(
        id: 693134,
        title: "Duna: Parte Dois",
        originalTitle: "Dune: Part Two",
        overview: "Paul Atreides se une a Chani e aos Fremen em uma guerra de vingança...",
        posterPath: "/1pdfLvkbY9ohJlCjQH2JGjjcNsV.jpg",
        backdropPath: "/8rpDcsfLJypbO6vtec0v4t5L3D.jpg",
        releaseDate: "2024-02-27",
        voteAverage: 8.3,
        voteCount: 2500,
        popularity: 150.0,
        genreIds: [28, 878],
        adult: false,
        video: false,
        originalLanguage: "en"
    )
    
    let mockViewModel = MovieDetailViewModel(movie: mockMovie)
    
    MovieDetailBanner(viewModel: mockViewModel)
        .ignoresSafeArea(edges: .top)
}
