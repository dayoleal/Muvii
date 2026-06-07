//
//  MovieList.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

struct MovieList: View {
    var viewModel: MovieListViewModel
    
    var body: some View {
        List {
            ForEach(viewModel.movies) { movie in
                NavigationLink {
                    MovieDetailsView(movie: movie)
                } label: {
                    let genreNames = movie.genreIds.prefix(3).compactMap {
                        viewModel.genreName(for: $0)
                    }
                    MovieListRow(movie: movie, genreNames: Array(genreNames))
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

#Preview {
    var vm = MovieListViewModel()
    MovieList(viewModel: vm)
}
