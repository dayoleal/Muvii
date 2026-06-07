//
//  TMDbImageView.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// An asynchronous image loader for TMDB endpoints
///
/// `TMDbImageView` handles its own loading state manually via `URLSession` to provide
/// custom placeholder and error states (``PlaceholderImage`` and ``ImageError``).
struct TMDbImageView: View {
    let url: URL?
    var contentMode: ContentMode = .fit
    @State private var phase: AsyncImagePhase = .empty
    
    /// Initiates the network request to download and decode the image.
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
