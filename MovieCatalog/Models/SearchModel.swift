//
//  SearchModel.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import Foundation

/// A struct that holds the filtering and sorting criteria for movie searches.
struct SearchFilters {
    var sortBy: SortOption = .popularityDesc
    var minRating: Double = 0
    var maxRating: Double = 10
    var minYear: Int = 1900
    var maxYear: Int = Calendar.current.component(.year, from: Date())
    var selectedGenres: Set<Int> = []
    var includeAdult: Bool = false
    var originalLanguage: String = ""
    
    /// Computed property that checks if any filters have been modified
    var hasActiveFilters: Bool {
        minRating > 0 || maxRating < 10 ||
        minYear > 1900 || maxYear < Calendar.current.component(.year, from: Date()) ||
        !selectedGenres.isEmpty || includeAdult || !originalLanguage.isEmpty
    }
}

/// Enum that represents the available sorting options for movie queries.
///
/// The string values correspond to the sorting parameters
/// required by the TMDB API.
enum SortOption: String, CaseIterable {
    case popularityDesc = "popularity.desc"
    case popularityAsc = "popularity.asc"
    case releaseDateDesc = "release_date.desc"
    case releaseDateAsc = "release_date.asc"
    case voteAverageDesc = "vote_average.desc"
    case voteAverageAsc = "vote_average.asc"
    case revenueDesc = "revenue.desc"
    
    var displayName: String {
        switch self {
        case .popularityDesc: return "Mais Populares"
        case .popularityAsc: return "Menos Populares"
        case .releaseDateDesc: return "Mais Recentes"
        case .releaseDateAsc: return "Mais Antigos"
        case .voteAverageDesc: return "Melhor Avaliados"
        case .voteAverageAsc: return "Pior Avaliados"
        case .revenueDesc: return "Maior Bilheteria"
        }
    }
}
