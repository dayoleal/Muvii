//
//  MovieListRow.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// A row component representing a single movie within a list.
///
/// Displays the movie's poster, title, release year, rating, a truncated overview,
/// and a selection of its associated genres
struct MovieListRow: View {
    let movie: Movie
    var genreNames: [String] = []
    
    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            TMDbImageView(url: movie.posterURL, contentMode: .fill)
                .frame(width: 95, height: 145)
            
            VStack(alignment: .leading, spacing: 8) {
                Text(movie.title)
                    .font(.headline)
                    .fontWeight(.heavy)
                    .lineLimit(2)
                    .foregroundColor(.primary)
                
                HStack(spacing: 8) {
                    Text(movie.releaseYear)
                        .font(.subheadline)
                        .fontWeight(.regular)
                        .foregroundColor(.secondary)
                    
                    Text("·")
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                        Text(String(format: "%.1f", movie.voteAverage))
                            .font(.caption)
                            .bold()
                    }
                    .foregroundColor(.yellow)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.yellow.opacity(0.3))
                    .clipShape(Capsule())
                }
                
                Text(movie.overview)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
                
                if !genreNames.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(genreNames.prefix(2), id: \.self) { genre in
                                GenreTag(name: genre)
                            }
                        }
                    }
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Preview
#Preview("Movie List Row") {
    let mockMovie = Movie(
        id: 693134,
        title: "Todo Mundo em Pânico",
        originalTitle: "Scary Movie",
        overview: "Vinte e seis anos depois de escaparem de um assassino mascarado suspeitosamente familiar, o Quarteto F...",
        posterPath: "/1pdfLvkbY9ohJlCjQH2JGjjcNsV.jpg",
        backdropPath: nil,
        releaseDate: "2026-06-04",
        voteAverage: 5.8,
        voteCount: 1200,
        popularity: 90.0,
        genreIds: [35, 27],
        adult: false,
        video: false,
        originalLanguage: "en"
    )
    
    return MovieListRow(
        movie: mockMovie,
        genreNames: ["Comédia", "Terror"]
    )
    .padding()
}
