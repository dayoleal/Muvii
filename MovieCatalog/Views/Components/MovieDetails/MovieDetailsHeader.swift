//
//  MovieDetailsHeader.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// Title, tagline, genres, release year and runtime of a movie.
struct MovieDetailsHeader: View {
    var viewModel: MovieDetailViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(viewModel.movie.title)
                .font(Theme.marquee(38))
                .lineLimit(4)
                .minimumScaleFactor(0.6)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)

            if let tagline = viewModel.detail?.tagline, !tagline.isEmpty {
                Text(tagline)
                    .font(Theme.reading.italic())
                    .foregroundStyle(Theme.inkMuted)
            }

            if let genres = viewModel.detail?.genres, !genres.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(genres, id: \.id) { genre in
                            GenreTag(name: genre.name, genreID: genre.id)
                        }
                    }
                    .padding(.horizontal, Theme.margin)
                }
                .padding(.horizontal, -Theme.margin)
            }

            HStack(alignment: .top, spacing: 0) {
                StatBlock(value: viewModel.movie.releaseYear.isEmpty ? "?" : viewModel.movie.releaseYear, caption: "lançamento")
                StatBlock(value: runtime, caption: "duração")
            }
            .padding(.top, 6)
        }
        .padding(.horizontal, Theme.margin)
    }

    private var runtime: String {
        guard let detail = viewModel.detail, let minutes = detail.runtime, minutes > 0 else { return "?" }
        return detail.formattedRuntime
    }
}

/// A large number with a short caption under it.
struct StatBlock: View {
    let value: String
    let caption: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(Theme.numeral(22))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(Theme.ink)
            Text(caption)
                .font(.footnote)
                .foregroundStyle(Theme.inkMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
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

    MovieDetailsHeader(viewModel: MovieDetailViewModel(movie: mockMovie))
        .background(PaperBackground())
}
