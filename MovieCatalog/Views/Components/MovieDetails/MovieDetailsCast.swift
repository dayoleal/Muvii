//
//  MovieDetailsCast.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// A view containing a horizontal scrolling list of the cast members
struct MovieDetailsCast: View {
    @State var viewModel: MovieDetailViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Elenco")
                .font(.title3)
                .bold()

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 14) {
                    ForEach(viewModel.mainCast) { member in
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(Color(.systemGray5))
                                    .frame(width: 72, height: 72)

                                if let url = member.profileURL {
                                    TMDbImageView(url: url, contentMode: .fill)
                                        .frame(width: 72, height: 72)
                                        .clipShape(Circle())
                                } else {
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 28))
                                        .foregroundColor(.secondary)
                                }
                            }

                            VStack(spacing: 2) {
                                Text(member.name)
                                    .font(.system(size: 12, weight: .medium))
                                    .lineLimit(2)
                                    .multilineTextAlignment(.center)

                                Text(member.character)
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                                    .lineLimit(1)
                            }
                            .frame(width: 80)
                        }
                    }
                }
            }
        }
        .padding(.horizontal)
        .padding(.top, 20)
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
    
    MovieDetailsCast(viewModel: mockViewModel)
}
