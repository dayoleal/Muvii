//
//  ImageError.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

struct ImageError: View {
    var body: some View {
        GeometryReader { geometry in
            RoundedRectangle(cornerRadius: 20)
                .frame(width: geometry.size.width * 0.33, height: geometry.size.height * 0.25)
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
}

#Preview {
    ImageError()
}
