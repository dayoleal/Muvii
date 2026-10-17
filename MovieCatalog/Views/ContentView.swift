//
//  ContentView.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// The entry point and main navigation view of the application.
///
/// `ContentView` hosts the home screen: a header with the marquee title, search and categories, followed by
/// the stack of movie tickets or by the loading, error and empty states.
struct ContentView: View {
    @State var viewModel = MovieListViewModel()

    var body: some View {
        NavigationStack {
            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: 24) {
                    HomeHeader(viewModel: viewModel)

                    content
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .refreshable {
                viewModel.refresh()
            }
            .background(PaperBackground())
            .toolbar(.hidden, for: .navigationBar)
            .onChange(of: viewModel.searchQuery) { _, _ in
                viewModel.onSearchQueryChanged()
            }
            .sheet(isPresented: $viewModel.showFilters) {
                FiltersView(
                    filters: $viewModel.filters,
                    genres: viewModel.genres
                ) {
                    viewModel.onFiltersChanged()
                }
            }
        }
        .tint(Theme.ink)
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading && viewModel.movies.isEmpty {
            LoadingView()
                .frame(height: 420)

        } else if let error = viewModel.error, viewModel.movies.isEmpty {
            ErrorView(message: error) { viewModel.refresh() }
                .frame(minHeight: 420)

        } else if viewModel.movies.isEmpty {
            EmptyView()
                .frame(minHeight: 420)

        } else {
            MovieList(viewModel: viewModel)
        }
    }
}

#Preview {
    ContentView()
        .environment(LibraryStore.preview)
}
