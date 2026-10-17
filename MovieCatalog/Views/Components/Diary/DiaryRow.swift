//
//  DiaryRow.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import SwiftUI

/// A diary entry printed on a paper ticket: taped poster, title and genre symbols above the perforation;
/// the user's marks (favorite, watched, rating) and a line of the review below.
struct DiaryRow: View {
    let entry: SavedMovie

    private static let topHeight: CGFloat = 130

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 16) {
                TMDbImageView(url: entry.posterURL, contentMode: .fill, cornerRadius: 6)
                    .frame(width: 64, height: 96)
                    .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Theme.ink, lineWidth: 1))
                    .overlay(alignment: .topLeading) {
                        Tape(width: 38)
                            .offset(x: -12, y: -4)
                    }

                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.title)
                        .font(Theme.marquee(26))
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)
                        .foregroundStyle(Theme.ink)

                    if !entry.releaseYear.isEmpty {
                        Text(entry.releaseYear)
                            .font(Theme.numeral(14))
                            .foregroundStyle(Theme.inkMuted)
                    }

                    Spacer(minLength: 0)

                    HStack(spacing: 6) {
                        ForEach(entry.genreIDs.prefix(3), id: \.self) { id in
                            Image(systemName: GenreSymbol.name(for: id))
                                .font(.system(size: 11, weight: .semibold))
                                .frame(width: 24, height: 24)
                                .overlay(Circle().strokeBorder(Theme.ink, lineWidth: 1))
                        }
                    }
                    .foregroundStyle(Theme.ink)
                    .accessibilityHidden(true)
                }

                Spacer(minLength: 0)
            }
            .padding(EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16))
            .frame(height: Self.topHeight)

            PerforationLine()
                .padding(.horizontal, 16)

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 14) {
                    if entry.isFavorite {
                        Label("Favorito", systemImage: "heart.fill")
                    }
                    if entry.isWatched {
                        Label("Visto", systemImage: "eye.fill")
                    }
                    Spacer(minLength: 0)
                    if let rating = entry.reviewRating {
                        MarkRatingLabel(rating: rating, size: 15)
                    }
                }
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.ink)

                if !entry.reviewText.isEmpty {
                    Text(entry.reviewText)
                        .font(.footnote)
                        .foregroundStyle(Theme.inkMuted)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(GeometryReader { proxy in
            TicketBackground(notchPosition: min(1, Self.topHeight / max(proxy.size.height, 1)))
        })
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
