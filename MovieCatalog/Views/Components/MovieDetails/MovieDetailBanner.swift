//
//  MovieDetailBanner.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// The top of the movie details screen: the backdrop printed as a two-ink duotone, the poster taped over it
/// and the rating stamp.
struct MovieDetailBanner: View {
    var viewModel: MovieDetailViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                Theme.accent
                TMDbImageView(url: viewModel.movie.backdropURL ?? viewModel.movie.posterURL, contentMode: .fill, cornerRadius: 0)
                    .grayscale(1)
                    .contrast(1.15)
                    .blendMode(.screen)
            }
            .compositingGroup()
            .frame(height: 300)
            .frame(maxWidth: .infinity)
            .overlay {
                LinearGradient(colors: [.clear, .clear, Theme.paper], startPoint: .top, endPoint: .bottom)
            }
            .overlay(PaperGrain(intensity: 0.12))
            .accessibilityHidden(true)

            HStack(alignment: .bottom, spacing: 22) {
                TMDbImageView(url: viewModel.movie.posterURL, contentMode: .fill, cornerRadius: 8)
                    .frame(width: 128, height: 192)
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Theme.ink, lineWidth: Theme.stroke))
                    .overlay(alignment: .top) {
                        Tape(width: 64, angle: -6)
                            .offset(y: -8)
                    }
                    .rotationEffect(.degrees(-2))
                    .accessibilityLabel("Pôster de \(viewModel.movie.title)")

                RatingStamp(rating: viewModel.movie.voteAverage, size: 96, angle: -12)
                    .padding(.bottom, 10)
            }
            .padding(.horizontal, Theme.margin)
            .padding(.top, -110)
        }
    }
}

#Preview {
    let mockMovie = Movie(
        id: 693134,
        title: "Duna: Parte Dois",
        originalTitle: "Dune: Part Two",
        overview: "Paul Atreides se une a Chani e aos Fremen em uma guerra de vingança contra os conspiradores que destruíram sua família.",
        posterPath: "/1pdfLvkbY9ohJlCjQH2JGjjcNsV.jpg",
        backdropPath: "/8rpDcsfLJypbO6vtec0v4t5L3D.jpg",
        releaseDate: "2024-02-27",
        voteAverage: 8.3,
        voteCount: 2500,
        popularity: 150.0,
        genreIds: [878, 12],
        adult: false,
        video: false,
        originalLanguage: "en"
    )

    MovieDetailBanner(viewModel: MovieDetailViewModel(movie: mockMovie))
        .background(PaperBackground())
        .ignoresSafeArea(edges: .top)
}
