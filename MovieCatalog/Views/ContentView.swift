//
//  ContentView.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// The entry point and main navigation view of the application
///
/// `ContentView` manages the overall state of the movie list, including search,
/// filter presentation, and the routing between the loading, error, empty, and populated list states
struct ContentView: View {
    @State var viewModel = MovieListViewModel()
    
    var body: some View {
        NavigationStack {
            VStack {
                if viewModel.isLoading && viewModel.movies.isEmpty {
                    LoadingView()
                    
                } else if let error = viewModel.error, viewModel.movies.isEmpty {
                    ErrorView(message: error) { viewModel.refresh() }
                    
                } else if viewModel.movies.isEmpty {
                    EmptyView()
                    
                } else {
                    MovieList(viewModel: viewModel)
                }
            }
            .navigationTitle("Filmes")
            .searchable(
                text: $viewModel.searchQuery,
                prompt: "Buscar filmes..."
            )
            .onChange(of: viewModel.searchQuery) { _, _ in
                viewModel.onSearchQueryChanged()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.showFilters = true
                    } label: {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "line.3.horizontal.decrease")
                                .font(.system(size: 20))

                            if viewModel.filters.hasActiveFilters {
                                Circle()
                                    .fill(Color.accentColor)
                                    .frame(width: 8, height: 8)
                                    .offset(x: 3, y: -3)
                            }
                        }
                    }
                }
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
    }
}

#Preview {
    ContentView()
}
