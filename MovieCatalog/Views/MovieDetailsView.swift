//
//  MovieDetailsView.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// A view displaying all detailed information regarding a specific movie.
///
/// `MovieDetailsView` instantiates its own view model to fetch additional data
/// not present in the base list model, such as the full cast and precise runtime.
struct MovieDetailsView: View {
    @State private var viewModel: MovieDetailViewModel
    @State private var libraryViewModel: MovieLibraryViewModel?
    @Environment(LibraryStore.self) private var library

    /// Initializes the details view by creating a view model with the selected base movie.
    ///
    /// - Parameter movie: The base `Movie` object passed from the navigation link
    init(movie: Movie) {
        _viewModel = State(wrappedValue: MovieDetailViewModel(movie: movie))
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 28) {
                MovieDetailBanner(viewModel: viewModel)

                if viewModel.isLoading {
                    LoadingView()
                        .frame(height: 260)
                } else if let error = viewModel.error {
                    ErrorView(message: error) {
                        Task { await viewModel.load() }
                    }
                    .frame(minHeight: 320)
                } else {
                    MovieDetailsHeader(viewModel: viewModel)

                    if let libraryViewModel {
                        LibraryActions(viewModel: libraryViewModel)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        SectionTitle(text: "Sinopse")

                        Text(viewModel.movie.overview.isEmpty ? "Este filme ainda não tem sinopse." : viewModel.movie.overview)
                            .font(Theme.reading)
                            .lineSpacing(5)
                            .foregroundStyle(Theme.ink.opacity(0.85))
                    }
                    .padding(.horizontal, Theme.margin)

                    InfoList(viewModel: viewModel)

                    if !viewModel.mainCast.isEmpty {
                        MovieDetailsCast(viewModel: viewModel)
                    }
                }
            }
            .padding(.bottom, 40)
        }
        .background(PaperBackground())
        .ignoresSafeArea(edges: .top)
        .onAppear {
            if libraryViewModel == nil {
                libraryViewModel = MovieLibraryViewModel(movie: viewModel.movie, store: library)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
    }
}

#Preview {
    let mockMovie = Movie(
        id: 693134,
        title: "Duna: Parte Dois",
        originalTitle: "Dune: Part Two",
        overview: "Paul Atreides se une a Chani e aos Fremen em uma guerra de vingança contra os conspiradores que destruíram sua família.",
        posterPath: "/1pdfLvkbY9ohJlCjQH2JGjjcNsV.jpg",
        backdropPath: "/8rpDcsfLJypbO6vtec0v4t5L3D.jpg",
        releaseDate: "2024-02-27",
        voteAverage: 8.3,
        voteCount: 2500,
        popularity: 150.0,
        genreIds: [878, 12],
        adult: false,
        video: false,
        originalLanguage: "en"
    )

    return NavigationStack {
        MovieDetailsView(movie: mockMovie)
    }
    .environment(LibraryStore.preview)
}
