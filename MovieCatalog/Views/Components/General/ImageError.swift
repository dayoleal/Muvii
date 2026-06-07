//
//  ImageError.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// A view displayed when a image fails to load
struct ImageError: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .foregroundStyle(.quinary)
            .overlay(
                VStack(spacing: 8) {
                    Image(systemName: "film")
                        .foregroundColor(.secondary)
                    Text("Sem imagem")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            )
    }
}

#Preview {
    ImageError()
}
