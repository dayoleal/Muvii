//
//  MovieDetailsCast.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// The main cast as a row of round portraits printed in grayscale, like a photocopied program.
/// Missing photos become a paper disc with the actor's initial.
struct MovieDetailsCast: View {
    var viewModel: MovieDetailViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionTitle(text: "Elenco")
                .padding(.horizontal, Theme.margin)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 14) {
                    ForEach(viewModel.mainCast) { member in
                        VStack(spacing: 8) {
                            portrait(of: member)
                                .frame(width: 78, height: 78)
                                .overlay(Circle().strokeBorder(Theme.ink, lineWidth: Theme.stroke))

                            VStack(spacing: 2) {
                                Text(member.name)
                                    .font(.footnote.weight(.semibold))
                                    .foregroundStyle(Theme.ink)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.center)
                                Text(member.character)
                                    .font(.caption)
                                    .foregroundStyle(Theme.inkMuted)
                                    .lineLimit(1)
                            }
                            .frame(width: 88)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                .padding(.horizontal, Theme.margin)
                .padding(.vertical, 2)
            }
        }
    }

    @ViewBuilder
    private func portrait(of member: CastMember) -> some View {
        if let url = member.profileURL {
            TMDbImageView(url: url, contentMode: .fill, cornerRadius: 39)
                .grayscale(1)
                .clipShape(Circle())
        } else {
            Circle()
                .fill(Theme.card)
                .overlay {
                    Text(String(member.name.prefix(1)))
                        .font(Theme.marquee(34))
                        .foregroundStyle(Theme.accent)
                }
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

    MovieDetailsCast(viewModel: MovieDetailViewModel(movie: mockMovie))
        .background(PaperBackground())
}
