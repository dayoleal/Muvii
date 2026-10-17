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

    /// Corner radius applied to the image and to its placeholder and error states.
    var cornerRadius: CGFloat = 16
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
                    PlaceholderImage(cornerRadius: cornerRadius)
                        .onAppear { load() }
                case .success(let image):
                    // The clear rectangle takes exactly the size the parent offers; the image is drawn as an
                    // overlay so a `.fill` image can never grow the layout beyond its frame.
                    Rectangle()
                        .fill(.clear)
                        .overlay {
                            image
                                .resizable()
                                .aspectRatio(contentMode: contentMode)
                        }
                        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
                case .failure:
                    ImageError(cornerRadius: cornerRadius)
                @unknown default:
                    ImageError(cornerRadius: cornerRadius)
                }
        }
    }
}

#Preview {
    PlaceholderImage()
}
