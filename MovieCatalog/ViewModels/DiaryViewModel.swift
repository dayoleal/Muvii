//
//  DiaryViewModel.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import Foundation

/// The groups the diary can be filtered by.
enum DiaryFilter: String, CaseIterable, Identifiable {
    case all
    case favorites
    case watched
    case reviewed

    var id: String { rawValue }

    /// Label of the filter.
    var title: String {
        switch self {
        case .all: return "Tudo"
        case .favorites: return "Favoritos"
        case .watched: return "Assistidos"
        case .reviewed: return "Reviews"
        }
    }

    /// Message shown when the filter has no movies.
    var emptyMessage: String {
        switch self {
        case .all: return "Favorite, marque como assistido ou escreva uma review na página de um filme."
        case .favorites: return "Toque em Favoritar na página de um filme para guardá-lo aqui."
        case .watched: return "Toque em Assisti na página de um filme para registrar a sessão."
        case .reviewed: return "Toque em Escrever review na página de um filme e dê a sua nota."
        }
    }

    /// Whether an entry belongs to the filter.
    func includes(_ entry: SavedMovie) -> Bool {
        switch self {
        case .all: return true
        case .favorites: return entry.isFavorite
        case .watched: return entry.isWatched
        case .reviewed: return entry.hasReview
        }
    }
}

/// Drives the "Meu diário" screen.
@Observable
final class DiaryViewModel {

    /// The selected filter.
    var filter: DiaryFilter = .all

    private let store: LibraryStore

    /// Creates the view model.
    init(store: LibraryStore) {
        self.store = store
    }

    /// The entries of the selected filter, most recently changed first.
    var items: [SavedMovie] {
        store.entries.filter(filter.includes)
    }

    /// How many entries a filter has.
    func count(for filter: DiaryFilter) -> Int {
        store.entries.filter(filter.includes).count
    }

    /// A failure message from the store, if any.
    var errorMessage: String? {
        get { store.errorMessage }
        set { store.errorMessage = newValue }
    }
}
