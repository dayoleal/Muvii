//
//  GenrePicker.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// Genre toggles shown as outlined pills with the genre's symbol. Selected genres are filled with ink.
///
/// `GenrePicker` updates the `selectedGenres` set of the provided `SearchFilters` binding.
struct GenrePicker: View {
    @Binding var filters: SearchFilters
    let genres: [Genre]

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(genres) { genre in
                let isSelected = filters.selectedGenres.contains(genre.id)
                Button {
                    if isSelected {
                        filters.selectedGenres.remove(genre.id)
                    } else {
                        filters.selectedGenres.insert(genre.id)
                    }
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: GenreSymbol.name(for: genre.id))
                            .font(.system(size: 13, weight: .semibold))
                            .accessibilityHidden(true)
                        Text(genre.name)
                            .font(.subheadline.weight(isSelected ? .semibold : .regular))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .foregroundStyle(isSelected ? Theme.onInk : Theme.ink)
                    .background {
                        if isSelected {
                            Capsule().fill(Theme.ink)
                        } else {
                            Capsule().fill(Theme.card).overlay(Capsule().strokeBorder(Theme.ink, lineWidth: Theme.stroke))
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .animation(.easeInOut(duration: 0.15), value: isSelected)
            }
        }
    }
}

#Preview {
    struct GenrePreviewWrapper: View {
        @State private var mockFilters = SearchFilters()

        let mockGenres = [
            Genre(id: 28, name: "Ação"),
            Genre(id: 35, name: "Comédia"),
            Genre(id: 18, name: "Drama"),
            Genre(id: 27, name: "Terror"),
            Genre(id: 878, name: "Ficção científica")
        ]

        var body: some View {
            GenrePicker(filters: $mockFilters, genres: mockGenres)
                .padding()
                .background(PaperBackground())
        }
    }

    return GenrePreviewWrapper()
}
