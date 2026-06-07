//
//  StarRating.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

struct StarRating: View {
    let rating: Double
    var size: CGFloat = 12
    var showNumber: Bool = true

    private var stars: Double { rating / 2.0 }

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<5, id: \.self) { index in
                starImage(for: index)
                    .font(.system(size: size))
                    .foregroundColor(.yellow)
            }
            if showNumber {
                Text(String(format: "%.1f", rating))
                    .font(.system(size: size, weight: .semibold))
                    .foregroundColor(.secondary)
            }
        }
    }

    private func starImage(for index: Int) -> Image {
        let value = stars - Double(index)
        if value >= 1 { return Image(systemName: "star.fill") }
        if value >= 0.5 { return Image(systemName: "star.leadinghalf.filled") }
        return Image(systemName: "star")
    }
}

#Preview {
    StarRating(rating: 8.9)
}
