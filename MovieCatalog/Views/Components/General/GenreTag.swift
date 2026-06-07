//
//  GenreTag.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// A visual capsule component used to display a single genre name.
struct GenreTag: View {
    let name: String
    var color: Color = .indigo

    var body: some View {
        Text(name)
            .font(.caption)
            .fontWeight(.semibold)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.3))
            .foregroundColor(color)
            .clipShape(Capsule())
    }
}

#Preview {
    GenreTag(name: "Romance")
}
