//
//  TMDbImageView.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

struct TMDbImageView: View {
    let url: URL?
    var contentMode: ContentMode = .fit
    @State private var phase: AsyncImagePhase = .empty
    
    private func load() {
        guard let url else {
            phase = .failure(URLError(.badURL))
            return
        }
        
        Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                if let uiImage = UIImage(data: data) {
                    phase = .success(Image(uiImage: uiImage))
                } else {
                    phase = .failure(URLError(.cannotDecodeContentData))
                }
            } catch {
                phase = .failure(error)
            }
        }
    }

    var body: some View {
        Group {
            switch phase {
                case .empty:
                    PlaceholderImage()
                        .onAppear { load() }
                case .success(let image): image
                        .resizable()
                        .aspectRatio(contentMode: contentMode)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                case .failure:
                    ImageError()
                @unknown default:
                    ImageError()
                }
        }
    }
}

#Preview {
    PlaceholderImage()
}
