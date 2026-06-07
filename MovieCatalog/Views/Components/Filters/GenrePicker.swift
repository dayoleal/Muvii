//
//  GenrePicker.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// A view that displays a grid of selectable genre tags for filtering purposes
///
/// `GenrePicker` iterates over an array of available genres and presents them as toggleable buttons.
/// It directly updates the `selectedGenres` set within the provided `SearchFilters` binding.
struct GenrePicker: View {
    @Binding var filters: SearchFilters
    let genres: [Genre]
    
    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 110))], spacing: 8) {
            ForEach(genres) { genre in
                let isSelected = filters.selectedGenres.contains(genre.id)
                Button {
                    if isSelected {
                        filters.selectedGenres.remove(genre.id)
                    } else {
                        filters.selectedGenres.insert(genre.id)
                    }
                } label: {
                    Text(genre.name)
                        .font(.subheadline)
                        .fontWeight(isSelected ? .semibold : .regular)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .frame(maxWidth: .infinity)
                        .background(isSelected ? Color.accentColor : Color(.systemGray5))
                        .foregroundColor(isSelected ? .white : .primary)
                        .cornerRadius(20)
                }
                .buttonStyle(.plain)
                .animation(.easeInOut(duration: 0.15), value: isSelected)
            }
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    struct FiltersPreviewWrapper: View {
        @State private var mockFilters = SearchFilters()
        
        let mockGenres = [
            Genre(id: 28, name: "Ação"),
            Genre(id: 12, name: "Aventura"),
            Genre(id: 16, name: "Animação"),
            Genre(id: 35, name: "Comédia"),
            Genre(id: 80, name: "Crime"),
            Genre(id: 99, name: "Documentário"),
            Genre(id: 18, name: "Drama"),
            Genre(id: 10751, name: "Família"),
            Genre(id: 14, name: "Fantasia"),
            Genre(id: 36, name: "História"),
            Genre(id: 27, name: "Terror")
        ]
        
        var body: some View {
            GenrePicker(filters: $mockFilters,
                        genres: mockGenres)
        }
    }
    
    return FiltersPreviewWrapper()
}
