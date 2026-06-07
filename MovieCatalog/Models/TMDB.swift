//
//  TMDB.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import Foundation

/// Enum that stores the configuration values required to authenticate
enum TMDbConfig {
    static let apiKey = "eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiJhNmUxZGRhZTgzMTIzYTU2Mzk1NDhiNzY3MzNjZDhjNyIsIm5iZiI6MTc4MDg0NDM1MC42NDksInN1YiI6IjZhMjU4NzNlNmE3NGY4YWNlNmE1NzE5NyIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.I8tf_BHtN4yW_0CmEIzV7hN_Kd8hVnNs3nasb5klxLw"
    
    static let baseURL = "https://api.themoviedb.org/3"
    static let language = "en-US"
    static let region = "US"
}

/// Enum representing possible errors during TMDB API operations
enum TMDbError: LocalizedError {
    case invalidURL
    case networkError(Error)
    case decodingError(Error)
    
    /// Contains the HTTP status code and the error message provided by the API
    case apiError(Int, String)

    /// Message describing the error
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "URL inválida"
        case .networkError(let e): return "Erro de rede: \(e.localizedDescription)"
        case .decodingError(let e): return "Erro ao processar dados: \(e.localizedDescription)"
        case .apiError(let code, let msg): return "Erro API (\(code)): \(msg)"
        }
    }
}

/// A singleton responsible for managing requests to the TMDB API
final class TMDbService {
    
    /// Shared singleton instance and URLSession
    static let shared = TMDbService()
    private let session: URLSession

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        self.session = URLSession(configuration: config)
    }

    /// Fetches a list of the current popular movies
    ///
    /// - Parameter page: The page number of the results
    /// - Returns: A decoded `MovieResponse` containing the popular movies
    /// - Throws: A `TMDbError` if the request or decoding fails
    func fetchPopularMovies(page: Int = 1) async throws -> MovieResponse {
        return try await fetch(MovieResponse.self, from: makeURL("/movie/popular", params: ["page": String(page), "region": TMDbConfig.region]))
    }

    /// Fetches a list of movies currently playing in theaters
    ///
    /// - Parameter page: The page number of the results
    /// - Returns: A decoded `MovieResponse` containing the playing movies
    /// - Throws: A `TMDbError` if the request or decoding fails
    func fetchNowPlayingMovies(page: Int = 1) async throws -> MovieResponse {
        return try await fetch(MovieResponse.self, from: makeURL("/movie/now_playing", params: ["page": String(page), "region": TMDbConfig.region]))
    }

    /// Fetches a list of the top-rated movies of all time
    ///
    /// - Parameter page: The page number of the results
    /// - Returns: A decoded `MovieResponse` containing the top-rated movies
    /// - Throws: A `TMDbError` if the request or decoding fails
    func fetchTopRatedMovies(page: Int = 1) async throws -> MovieResponse {
        return try await fetch(MovieResponse.self, from: makeURL("/movie/top_rated", params: ["page": String(page), "region": TMDbConfig.region]))
    }

    /// Fetches a list of upcoming movies.
    ///
    /// - Parameter page: The page number of the results
    /// - Returns: A decoded `MovieResponse` containing the upcoming movies
    /// - Throws: A `TMDbError` if the request or decoding fails
    func fetchUpcomingMovies(page: Int = 1) async throws -> MovieResponse {
        return try await fetch(MovieResponse.self, from: makeURL("/movie/upcoming", params: ["page": String(page), "region": TMDbConfig.region]))
    }

    /// Searches for movies based on a text query.
    ///
    /// - Parameters:
    ///   - query: The text to search for
    ///   - page: The page number of the results
    /// - Returns: A decoded `MovieResponse` containing the search results
    /// - Throws: A `TMDbError` if the request or decoding fails
    func searchMovies(query: String, page: Int = 1) async throws -> MovieResponse {
        return try await fetch(MovieResponse.self, from: makeURL("/search/movie", params: ["query": query, "page": String(page), "include_adult": "false"]))
    }

    /// Fetches the details for a specific movie
    ///
    /// - Parameter id: The unique identifier of the movie
    /// - Returns: A decoded `MovieDetail` object
    /// - Throws: A `TMDbError` if the request or decoding fails
    func fetchMovieDetail(id: Int) async throws -> MovieDetail {
        return try await fetch(MovieDetail.self, from: makeURL("/movie/\(id)", params: ["append_to_response": "credits"]))
    }

    /// Fetches the official list of movie genres available on TMDB
    ///
    /// - Returns: An array of `Genre`
    /// - Throws: A `TMDbError` if the request or decoding fails
    func fetchGenres() async throws -> [Genre] {
        let response = try await fetch(GenreResponse.self, from: makeURL("/genre/movie/list"))
        return response.genres
    }

    /// Fetches movies based on filters
    ///
    /// - Parameters:
    ///   - filters: A `SearchFilters` object containing sort, rating, year, genre and language preferences
    ///   - page: The page number of the results
    /// - Returns: A decoded `MovieResponse` containing the filtered movies
    /// - Throws: A `TMDbError` if the request or decoding fails
    func discoverMovies(filters: SearchFilters, page: Int = 1) async throws -> MovieResponse {
        var params: [String: String] = [
            "page": String(page),
            "sort_by": filters.sortBy.rawValue,
            "include_video": "false",
            "primary_release_date.gte": "\(filters.minYear)-01-01",
            "primary_release_date.lte": "\(filters.maxYear)-12-31",
            "vote_count.gte": "50"
        ]
        if !filters.selectedGenres.isEmpty {
            params["with_genres"] = filters.selectedGenres.map(String.init).joined(separator: ",")
        }
        if !filters.originalLanguage.isEmpty {
            params["with_original_language"] = filters.originalLanguage
        }
        return try await fetch(MovieResponse.self, from: makeURL("/discover/movie", params: params))
    }
    
    /// Constructs a API URL combining the base URL, endpoint path, and query parameters
    ///
    /// - Parameters:
    ///   - path: The specific API endpoint path
    ///   - params: A dictionary of additional query parameters to include in the URL
    /// - Returns: A valid `URL`
    /// - Throws: `TMDbError/invalidURL` if the URL components fail
    private func makeURL(_ path: String, params: [String: String] = [:]) throws -> URL {
        guard var components = URLComponents(string: TMDbConfig.baseURL + path) else {
            throw TMDbError.invalidURL
        }
        
        var queryItems = [URLQueryItem(name: "language", value: TMDbConfig.language)]
        
        for (key, value) in params {
            queryItems.append(URLQueryItem(name: key, value: value))
        }
        
        components.queryItems = queryItems
        guard let url = components.url else { throw TMDbError.invalidURL }
        return url
    }

    /// Executes a request and decodes the JSON into a generic type
    ///
    /// - Parameters:
    ///   - type: The expected `Decodable` type of the response
    ///   - url: The target `URL` for the request
    /// - Returns: An instance of the decoded generic type `T`
    /// - Throws:
    ///   - `TMDbError/apiError(_:_:)` if the HTTP status code is outside the `200..<300` range
    ///   - `TMDbError/decodingError(_:)` if the JSON doesn't match the struct
    private func fetch<T: Decodable>(_ type: T.Type, from url: URL) async throws -> T {
        var request = URLRequest(url: url)
        request.setValue("Bearer \(TMDbConfig.apiKey)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await session.data(for: request)
        
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            let msg = (try? JSONDecoder().decode([String: String].self, from: data))?["status_message"] ?? "Erro desconhecido"
            throw TMDbError.apiError(http.statusCode, msg)
        }
        
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw TMDbError.decodingError(error)
        }
    }
}
