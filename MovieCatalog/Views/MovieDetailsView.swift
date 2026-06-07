//
//  MovieDetailsView.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// A view displaying all detailed information regarding a specific movie
///
/// `MovieDetailsView` instantiates its own view model to fetch additional data
/// not present in the base list model, such as the full cast and precise runtime
struct MovieDetailsView: View {
    @State private var viewModel: MovieDetailViewModel
    @Environment(\.dismiss) private var dismiss
    
    /// Initializes the details view by creating a view model with the selected base movie.
    ///
    /// - Parameter movie: The base `Movie` object passed from the navigation link
    init(movie: Movie) {
        _viewModel = State(wrappedValue: MovieDetailViewModel(movie: movie))
    }
    
    var body: some View {
        ScrollView (.vertical, showsIndicators: false) {
            if viewModel.isLoading {
                LoadingView()
            } else if let error = viewModel.error {
                ErrorView(message: error) {
                    Task { await viewModel.load() }
                }
            } else {
                VStack {
                    MovieDetailBanner(viewModel: viewModel)
                    
                    MovieDetailsHeader(viewModel: viewModel)
                    
                    VStack (alignment: .leading){
                        Text("Sinopse")
                            .font(.title3)
                            .bold()
                            .padding(.horizontal, 15)
                            .padding(.top, 20)
                        
                        let overview = viewModel.movie.overview.isEmpty
                        ? "Sem sinopse disponível."
                        : viewModel.movie.overview
                        Text(overview)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 15)
                            .padding(.top, 5)
                    }
                    
                    InfoList(viewModel: viewModel)
                    
                    MovieDetailsCast(viewModel: viewModel)
                    
                    Spacer()
                }
            }
        }
        .padding(.top, 30)
        .ignoresSafeArea(edges: .top)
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
    
    return MovieDetailsView(movie: mockMovie)
}
