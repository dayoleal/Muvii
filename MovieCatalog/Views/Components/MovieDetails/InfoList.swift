//
//  InfoList.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// The technical sheet of a movie, printed on a mustard ticket, the classic box-office stock.
///
/// The upper part of the ticket holds the title and the date; the stub, below the perforation, holds the
/// remaining details.
struct InfoList: View {
    var viewModel: MovieDetailViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Ficha técnica")
                        .font(Theme.marquee(28))
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    Text("Nº \(String(viewModel.movie.id))")
                        .font(Theme.printed(12, weight: .semibold))
                        .opacity(0.7)
                        .accessibilityHidden(true)
                }
                InfoRow(label: "Título original", value: viewModel.movie.originalTitle)
                InfoRow(label: "Lançamento", value: viewModel.detail?.formattedReleaseDate ?? viewModel.movie.formattedReleaseDate)
            }
            .padding(20)
            .frame(height: Self.topHeight, alignment: .topLeading)

            PerforationLine(color: Theme.stockInk)
                .padding(.horizontal, 20)

            VStack(alignment: .leading, spacing: 12) {
                InfoRow(label: "Direção", value: viewModel.director)
                if let detail = viewModel.detail {
                    InfoRow(label: "Duração", value: detail.formattedRuntime)
                    InfoRow(label: "Situação", value: detail.status)
                    if !detail.spokenLanguages.isEmpty {
                        InfoRow(
                            label: "Idiomas",
                            value: detail.spokenLanguages.prefix(3).map(\.englishName).joined(separator: ", ")
                        )
                    }
                }
            }
            .padding(20)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(Theme.stockInk)
        .background(GeometryReader { proxy in
            TicketBackground(
                notchPosition: min(1, Self.topHeight / max(proxy.size.height, 1)),
                fill: TicketStock.mustard.fill,
                outline: TicketStock.mustard.outline
            )
        })
        .padding(.horizontal, Theme.margin)
    }

    private static let topHeight: CGFloat = 140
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

    InfoList(viewModel: MovieDetailViewModel(movie: mockMovie))
        .background(PaperBackground())
}
