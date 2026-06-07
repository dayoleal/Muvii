//
//  MovieModel.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import Foundation

/// A model that represents information about a movie
///
/// The `Movie` struct is used to decode the data returned by the API
/// and present the main information of a specific movie
struct Movie: Codable, Identifiable, Equatable {
    let id: Int
    let title: String
    let originalTitle: String
    let overview: String
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String
    let voteAverage: Double
    let voteCount: Int
    let popularity: Double
    let genreIds: [Int]
    let adult: Bool
    let video: Bool
    let originalLanguage: String
    
    /// Coding keys used to map the JSON api response to the movie struct
    enum CodingKeys: String, CodingKey {
        case id, title, overview, popularity, adult, video
        case originalTitle = "original_title"
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case releaseDate = "release_date"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case genreIds = "genre_ids"
        case originalLanguage = "original_language"
    }
    
    /// This property constructs the URL based on the `posterPath` provided by the API
    var posterURL: URL? {
        guard let path = posterPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(path)")
    }

    /// Constructs the URL using the `backdropPath` provided by the API
    var backdropURL: URL? {
        guard let path = backdropPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w1280\(path)")
    }

    /// Takes the original date (`yyyy-MM-dd`) and formats it using the "pt_BR" `Locale`
    var formattedReleaseDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        guard let date = formatter.date(from: releaseDate) else { return releaseDate }
        
        formatter.dateFormat = "dd MMM yyyy"
        formatter.locale = Locale(identifier: "pt_BR")
        
        return formatter.string(from: date)
    }

    /// Extracts the first four characters of the `releaseDate` property.
    var releaseYear: String {
        String(releaseDate.prefix(4))
    }
}

struct MovieResponse: Codable {
    let page: Int
    let results: [Movie]
    let totalPages: Int
    let totalResults: Int

    enum CodingKeys: String, CodingKey {
        case page, results
        case totalPages = "total_pages"
        case totalResults = "total_results"
    }
}
