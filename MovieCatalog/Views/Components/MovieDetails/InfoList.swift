//
//  InfoList.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// A view that displays detailed technical information about a movie
///
/// `InfoList` acts as a container for multiple ``InfoRow`` components, presenting
/// details such as original title, director, runtime, and spoken languages
struct InfoList: View {
    @State var viewModel: MovieDetailViewModel
    
    var body: some View {
        VStack (alignment: .leading, spacing: 14) {
            Text("Informações")
                .font(.title3)
                .bold()
            
            VStack(spacing: 12) {
                InfoRow(label: "Título original", value: viewModel.movie.originalTitle)
                InfoRow(label: "Lançamento", value: viewModel.detail?.formattedReleaseDate ?? viewModel.movie.formattedReleaseDate)
                InfoRow(label: "Diretor", value: viewModel.director)
                
                if let detail = viewModel.detail {
                    InfoRow(label: "Duração", value: detail.formattedRuntime)
                    InfoRow(label: "Status", value: detail.status)
                    if !detail.spokenLanguages.isEmpty {
                        InfoRow(
                            label: "Idiomas",
                            value: detail.spokenLanguages.prefix(3).map(\.englishName).joined(separator: ", ")
                        )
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
    
    InfoList(viewModel: mockViewModel)
}
