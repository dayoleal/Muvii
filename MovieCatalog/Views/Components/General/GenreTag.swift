//
//  GenreTag.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// An outlined pill with a genre's symbol and name.
struct GenreTag: View {
    let name: String

    /// TMDb identifier of the genre, used to pick its symbol.
    var genreID: Int?

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: GenreSymbol.name(for: genreID))
                .font(.system(size: 12, weight: .semibold))
                .accessibilityHidden(true)
            Text(name)
                .font(.footnote.weight(.semibold))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .foregroundStyle(Theme.ink)
        .background(Capsule().strokeBorder(Theme.ink, lineWidth: Theme.stroke))
    }
}

#Preview {
    HStack {
        GenreTag(name: "Romance", genreID: 10749)
        GenreTag(name: "Terror", genreID: 27)
    }
    .padding()
    .background(PaperBackground())
}
