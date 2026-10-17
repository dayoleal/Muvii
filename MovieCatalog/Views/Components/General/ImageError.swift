//
//  ImageError.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// A view displayed when an image fails to load: a hatched card with a film frame.
struct ImageError: View {
    var cornerRadius: CGFloat = 14

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(Theme.card)
            .overlay {
                Image(systemName: "film")
                    .font(.title2)
                    .foregroundStyle(Theme.inkMuted)
            }
            .overlay(RoundedRectangle(cornerRadius: cornerRadius).strokeBorder(Theme.ink.opacity(0.4), style: StrokeStyle(lineWidth: 1, dash: [4, 4])))
            .accessibilityLabel("Imagem indisponível")
    }
}

#Preview {
    ImageError()
        .frame(width: 100, height: 150)
        .padding()
}
