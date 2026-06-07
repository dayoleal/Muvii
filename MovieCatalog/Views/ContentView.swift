//
//  ContentView.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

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
                    List {
                        ForEach(viewModel.movies) { movie in
                            NavigationLink {
                                
                            } label: {
                                let genreNames = movie.genreIds.prefix(3).compactMap {
                                    viewModel.genreName(for: $0)
                                }
//                                MovieListRow(movie: movie, genreNames: Array(genreNames))
                            }
                            .onAppear {
                                if movie == viewModel.movies.last {
                                    viewModel.loadMore()
                                }
                            }
                        }
                        
                        if viewModel.isLoadingMore {
                            HStack {
                                Spacer()
                                ProgressView()
                                Spacer()
                            }
                            .listRowSeparator(.hidden)
                        }
                    }
                    .listStyle(.plain)
                    .refreshable {
                        viewModel.refresh()
                    }
                    
                }
            }
            .padding()
        }
    }
}

#Preview {
    ContentView()
}
