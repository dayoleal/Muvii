//
//  PlaceholderImage.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

struct PlaceholderImage: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .foregroundStyle(.quaternary)
            .overlay(
                ProgressView()
                    .tint(.secondary)
            )
    }
}

#Preview {
    PlaceholderImage()
}
