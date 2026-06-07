//
//  PlaceholderImage.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// A temporary loading view displayed while an image is being fetched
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
