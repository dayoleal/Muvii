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
                    MovieList(viewModel: viewModel)
                }
            }
            .padding()
        }
    }
}

#Preview {
    ContentView()
}
