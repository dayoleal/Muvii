//
//  PlaceholderImage.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

struct PlaceholderImage: View {
    var body: some View {
        GeometryReader { geometry in
            RoundedRectangle(cornerRadius: 20)
                .frame(width: geometry.size.width * 0.33, height: geometry.size.height * 0.25)
                .foregroundStyle(.quaternary)
                .overlay(
                    ProgressView()
                        .tint(.secondary)
                )
        }
    }
}

#Preview {
    PlaceholderImage()
}
