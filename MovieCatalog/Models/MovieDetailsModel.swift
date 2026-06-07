//
//  MovieDetailsModel.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import Foundation

/// A model that represents detailed information about a movie
///
/// The `MovieDetail` struct is used to decode the data returned by the API
/// and present the complete details of a specific movie
struct MovieDetail: Codable, Identifiable {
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
    let runtime: Int?
    let budget: Int
    let revenue: Int
    let status: String
    let tagline: String?
    let adult: Bool
    let originalLanguage: String
    let genres: [Genre]
    let productionCompanies: [ProductionCompany]
    let spokenLanguages: [SpokenLanguage]
    let credits: Credits?

    /// Coding keys used to map the JSON api response to the movie details struct
    enum CodingKeys: String, CodingKey {
        case id, title, overview, popularity, runtime, budget, revenue, status, tagline, adult, genres, credits
        case originalTitle = "original_title"
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case releaseDate = "release_date"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case originalLanguage = "original_language"
        case productionCompanies = "production_companies"
        case spokenLanguages = "spoken_languages"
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

    /// Converts the `runtime` to hours and minutes format
    var formattedRuntime: String {
        guard let runtime = runtime, runtime > 0 else { return "N/A" }
        
        let hours = runtime / 60
        let minutes = runtime % 60
        
        return hours > 0 ? "\(hours)h \(minutes)min" : "\(minutes)min"
    }

    /// Takes the original date (`yyyy-MM-dd`) and formats it using the "pt_BR" `Locale`
    var formattedReleaseDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        guard let date = formatter.date(from: releaseDate) else { return releaseDate }
        
        formatter.dateFormat = "dd 'de' MMMM 'de' yyyy"
        formatter.locale = Locale(identifier: "pt_BR")
        
        return formatter.string(from: date)
    }

    /// Extracts the first four characters of the `releaseDate` property.
    var releaseYear: String {
        String(releaseDate.prefix(4))
    }
}
