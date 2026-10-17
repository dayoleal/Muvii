//
//  MovieList.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// A stack of movie tickets with infinite scrolling.
///
/// `MovieList` has no scroll view of its own: it is placed inside the home screen's scroll view, under the
/// header. Tickets are slightly tilted, alternating left and right, like stubs dropped on a table.
struct MovieList: View {
    var viewModel: MovieListViewModel

    /// Colored stocks mark the four sessions. Search results and filtered lists cross sessions, so they are
    /// printed on neutral paper.
    private var stock: TicketStock {
        let isSearching = !viewModel.searchQuery.trimmingCharacters(in: .whitespaces).isEmpty
        if isSearching || viewModel.filters.hasActiveFilters { return .paper }
        return viewModel.selectedCategory.ticketStock
    }

    var body: some View {
        LazyVStack(spacing: 22) {
            ForEach(Array(viewModel.movies.enumerated()), id: \.element.id) { index, movie in
                NavigationLink {
                    MovieDetailsView(movie: movie)
                } label: {
                    let genreNames = movie.genreIds.prefix(3).compactMap { id -> String? in
                        let name = viewModel.genreName(for: id)
                        return name.isEmpty ? nil : name
                    }
                    MovieListRow(movie: movie, genreNames: Array(genreNames), position: index + 1, stock: stock)
                }
                .buttonStyle(TicketPressStyle())
                .rotationEffect(.degrees(index.isMultiple(of: 2) ? -0.6 : 0.6))
                .onAppear {
                    if movie == viewModel.movies.last {
                        viewModel.loadMore()
                    }
                }
            }

            if viewModel.isLoadingMore {
                ProgressView()
                    .tint(Theme.inkMuted)
                    .padding(.vertical, 24)
            }
        }
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 32)
    }
}

#Preview {
    ScrollView {
        MovieList(viewModel: MovieListViewModel())
    }
    .background(PaperBackground())
    .environment(LibraryStore.preview)
}
