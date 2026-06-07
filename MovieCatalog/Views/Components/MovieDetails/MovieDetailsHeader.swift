//
//  MovieDetailsHeader.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// A header view that follows banner in the movie details screen
///
/// This component presents the movie's title, rating badge, release year, tagline,
/// and list of genres
struct MovieDetailsHeader: View {
    @State var viewModel: MovieDetailViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(viewModel.movie.title)
                    .font(.title)
                    .bold()
                    .lineLimit(3)
                
                Spacer()
                
                HStack(spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.subheadline)
                        Text(String(format: "%.1f", viewModel.movie.voteAverage))
                            .font(.subheadline)
                            .bold()
                    }
                    .foregroundColor(.yellow)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.yellow.opacity(0.3))
                    .clipShape(Capsule())
                    
                }
            }

            HStack(spacing: 8) {
                Text(viewModel.movie.releaseYear)
                    .font(.headline)
                    .fontWeight(.regular)
                    .foregroundColor(.secondary)

                if let tagline = viewModel.detail?.tagline, !tagline.isEmpty {
                    Text("·")
                        .foregroundColor(.secondary)
                    Text(tagline)
                        .font(.headline)
                        .fontWeight(.regular)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }
            
            if let genres = viewModel.detail?.genres, !genres.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(genres, id: \.id) { genre in
                            GenreTag(name: genre.name)
                        }
                    }
                }
                .padding(.top, 5)
            }
        }
        .padding(.horizontal)
    }
}

#Preview {
    let mockMovie = Movie(
        id: 693134,
        title: "Duna: Parte Dois",
        originalTitle: "Dune: Part Two",
        overview: "Paul Atreides se une a Chani e aos Fremen em uma guerra de vingança...",
        posterPath: "/1pdfLvkbY9ohJlCjQH2JGjjcNsV.jpg",
        backdropPath: "/8rpDcsfLJypbO6vtec0v4t5L3D.jpg",
        releaseDate: "2024-02-27",
        voteAverage: 8.3,
        voteCount: 2500,
        popularity: 150.0,
        genreIds: [28, 878],
        adult: false,
        video: false,
        originalLanguage: "en"
    )
    
    let mockViewModel = MovieDetailViewModel(movie: mockMovie)
    
    MovieDetailsHeader(viewModel: mockViewModel)
}
