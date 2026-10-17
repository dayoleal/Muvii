//
//  PlaceholderImage.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// A temporary view displayed while an image is being fetched.
struct PlaceholderImage: View {
    var cornerRadius: CGFloat = 14

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(Theme.card)
            .overlay {
                ProgressView()
                    .tint(Theme.inkMuted)
            }
    }
}

#Preview {
    PlaceholderImage()
        .frame(width: 100, height: 150)
        .padding()
}
