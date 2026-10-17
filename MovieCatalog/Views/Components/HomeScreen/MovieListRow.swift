//
//  MovieListRow.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// A movie presented as a printed ticket, on the stock of the session being browsed.
///
/// The upper part shows the taped poster, the title and the genre symbols; below the perforation, the stub
/// carries the ticket number (the position in the list), the year and a rating stamp.
struct MovieListRow: View {
    let movie: Movie
    var genreNames: [String] = []

    /// Position of the movie in the list, printed as the ticket number.
    var position: Int = 1

    /// The paper the ticket is printed on.
    var stock: TicketStock = .paper

    private static let topHeight: CGFloat = 160
    private static let stubHeight: CGFloat = 58

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 16) {
                TMDbImageView(url: movie.posterURL, contentMode: .fill, cornerRadius: 6)
                    .frame(width: 84, height: 124)
                    .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(stock.outline, lineWidth: 1))
                    .overlay(alignment: .topLeading) {
                        Tape(width: 46, color: stock == .paper ? Theme.accent : Theme.seashell)
                            .offset(x: -14, y: -4)
                    }

                VStack(alignment: .leading, spacing: 4) {
                    Text(movie.title)
                        .font(Theme.marquee(28))
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(stock.text)

                    if movie.originalTitle != movie.title {
                        Text(movie.originalTitle)
                            .font(.footnote)
                            .lineLimit(1)
                            .foregroundStyle(stock.text.opacity(0.7))
                    }

                    Spacer(minLength: 0)

                    HStack(spacing: 6) {
                        ForEach(movie.genreIds.prefix(3), id: \.self) { id in
                            Image(systemName: GenreSymbol.name(for: id))
                                .font(.system(size: 12, weight: .semibold))
                                .frame(width: 28, height: 28)
                                .overlay(Circle().strokeBorder(stock.text, lineWidth: 1))
                        }
                    }
                    .foregroundStyle(stock.text)
                    .accessibilityHidden(true)
                }

                Spacer(minLength: 0)
            }
            .padding(EdgeInsets(top: 18, leading: 18, bottom: 18, trailing: 16))
            .frame(height: Self.topHeight)

            PerforationLine(color: stock.text)
                .padding(.horizontal, 18)

            HStack(alignment: .firstTextBaseline, spacing: 14) {
                Text("Nº \(String(format: "%02d", position))")
                    .font(Theme.printed(13, weight: .semibold))
                    .foregroundStyle(stock.text)

                Text(genreNames.isEmpty ? (movie.releaseYear.isEmpty ? "" : movie.releaseYear) : genreLine)
                    .font(.footnote)
                    .foregroundStyle(stock.text.opacity(0.75))
                    .lineLimit(1)

                Spacer(minLength: 76)
            }
            .padding(.horizontal, 18)
            .frame(height: Self.stubHeight)
        }
        .background(TicketBackground(
            notchPosition: Self.topHeight / (Self.topHeight + Self.stubHeight),
            fill: stock.fill,
            outline: stock.outline
        ))
        .overlay(alignment: .bottomTrailing) {
            RatingStamp(rating: movie.voteAverage, size: 70, angle: position.isMultiple(of: 2) ? 8 : -10, color: stock.mark)
                .offset(x: -14, y: -12)
        }
        .contentShape(TicketShape(notchPosition: Self.topHeight / (Self.topHeight + Self.stubHeight)))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
        .accessibilityAddTraits(.isButton)
    }

    private var genreLine: String {
        let genres = genreNames.prefix(2).joined(separator: ", ")
        return movie.releaseYear.isEmpty ? genres : "\(movie.releaseYear), \(genres)"
    }

    private var accessibilityText: String {
        var parts = [movie.title]
        if !movie.releaseYear.isEmpty { parts.append(movie.releaseYear) }
        if !genreNames.isEmpty { parts.append(genreNames.prefix(2).joined(separator: ", ")) }
        parts.append("nota \(movie.voteAverage.ratingText) de 10")
        return parts.joined(separator: ", ")
    }
}

#Preview("Movie ticket") {
    let mockMovie = Movie(
        id: 693134,
        title: "Todo Mundo em Pânico",
        originalTitle: "Scary Movie",
        overview: "Vinte e seis anos depois de escaparem de um assassino mascarado...",
        posterPath: "/1pdfLvkbY9ohJlCjQH2JGjjcNsV.jpg",
        backdropPath: nil,
        releaseDate: "2026-06-04",
        voteAverage: 5.8,
        voteCount: 1200,
        popularity: 90.0,
        genreIds: [35, 27],
        adult: false,
        video: false,
        originalLanguage: "en"
    )

    return VStack(spacing: 20) {
        MovieListRow(movie: mockMovie, genreNames: ["Comédia", "Terror"], position: 7, stock: .mustard)
        MovieListRow(movie: mockMovie, genreNames: ["Comédia", "Terror"], position: 8, stock: .teal)
        MovieListRow(movie: mockMovie, genreNames: ["Comédia", "Terror"], position: 9, stock: .paper)
    }
        .padding()
        .background(PaperBackground())
}
