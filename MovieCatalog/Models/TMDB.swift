//
//  TMDB.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import Foundation

/// Enum that stores the configuration values required to authenticate
enum TMDbConfig {
    static var accessToken: String { Secrets.main["TMDB_ACCESS_TOKEN"] ?? "" }

    static let baseURL = "https://api.themoviedb.org/3"
    static let language = "en-US"
    static let region = "US"

    /// Independent and arthouse studios and distributors that define the "Indie" session.
    /// Their TMDb company ids are looked up by name at runtime, so no id is hard-coded.
    static let indieStudios = [
        "A24",
        "NEON",
        "MUBI",
        "The Criterion Collection",
        "Janus Films",
        "Annapurna Pictures"
    ]

    /// Last release date of the "Clássicos" session.
    static let classicsUntil = "1979-12-31"
}

/// Enum representing possible errors during TMDB API operations
enum TMDbError: LocalizedError {
    case invalidURL
    case networkError(Error)
    case decodingError(Error)

    /// There is no access token in `Secrets.plist`
    case missingCredentials
    
    /// Contains the HTTP status code and the error message provided by the API
    case apiError(Int, String)

    /// Message describing the error
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "URL inválida"
        case .networkError(let e): return "Erro de rede: \(e.localizedDescription)"
        case .decodingError(let e): return "Erro ao processar dados: \(e.localizedDescription)"
        case .missingCredentials: return "Chave da API do TMDb não configurada. Veja o README."
        case .apiError(let code, let msg): return "Erro API (\(code)): \(msg)"
        }
    }
}

/// A singleton responsible for managing requests to the TMDB API
final class TMDbService {
    
    /// The instance used by the app.
    static let shared: TMDbService = {
        #if DEBUG
        if LaunchArguments.isUITesting {
            return TMDbService(session: UITestingSupport.makeSession(), accessToken: "ui-testing")
        }
        #endif
        return TMDbService()
    }()

    private let session: URLSession
    private let accessToken: String

    /// Creates a service.
    ///
    /// - Parameters:
    ///   - session: The session used for every request. Tests pass one backed by a `URLProtocol` stub.
    ///   - accessToken: The v4 read access token sent as a Bearer token. Defaults to the one in `Secrets.plist`.
    init(session: URLSession = TMDbService.makeSession(), accessToken: String = TMDbConfig.accessToken) {
        self.session = session
        self.accessToken = accessToken
    }

    /// A default session with a 30-second request timeout.
    static func makeSession() -> URLSession {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        return URLSession(configuration: config)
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

    /// Films from the studios in ``TMDbConfig/indieStudios``, most popular first.
    ///
    /// When none of the studios can be found, falls back to the TMDb keyword "independent film".
    func fetchIndieMovies(page: Int = 1) async throws -> MovieResponse {
        var params: [String: String] = [
            "page": String(page),
            "sort_by": "popularity.desc",
            "vote_count.gte": "50",
            "include_adult": "false",
            "include_video": "false"
        ]

        var studioIDs: [Int] = []
        for studio in TMDbConfig.indieStudios {
            if let id = await resolveID(named: studio, in: "/search/company") {
                studioIDs.append(id)
            }
        }

        if !studioIDs.isEmpty {
            // A pipe means "any of": films from at least one of the studios.
            params["with_companies"] = studioIDs.map(String.init).joined(separator: "|")
        } else if let keywordID = await resolveID(named: "independent film", in: "/search/keyword") {
            params["with_keywords"] = String(keywordID)
        } else {
            throw TMDbError.apiError(404, "Seleção indie indisponível no momento")
        }

        return try await fetch(MovieResponse.self, from: makeURL("/discover/movie", params: params))
    }

    /// Acclaimed films released until ``TMDbConfig/classicsUntil``, best rated first.
    func fetchClassicMovies(page: Int = 1) async throws -> MovieResponse {
        let params: [String: String] = [
            "page": String(page),
            "sort_by": "vote_average.desc",
            "vote_count.gte": "1000",
            "primary_release_date.lte": TMDbConfig.classicsUntil,
            "include_adult": "false",
            "include_video": "false"
        ]
        return try await fetch(MovieResponse.self, from: makeURL("/discover/movie", params: params))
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
    
    // MARK: - Name lookups

    private struct NamedResult: Decodable {
        let id: Int
        let name: String
    }

    private struct NamedResponse: Decodable {
        let results: [NamedResult]
    }

    /// TMDb ids already looked up, keyed by endpoint and name.
    private var resolvedIDs: [String: Int] = [:]

    /// Looks up the TMDb id of a company or keyword by its name, preferring an exact match.
    ///
    /// - Parameters:
    ///   - name: The name to look for.
    ///   - path: `/search/company` or `/search/keyword`.
    /// - Returns: The id, or `nil` when nothing was found or the request failed.
    private func resolveID(named name: String, in path: String) async -> Int? {
        let key = "\(path)|\(name.lowercased())"
        if let cached = resolvedIDs[key] { return cached }

        guard let response = try? await fetch(NamedResponse.self, from: makeURL(path, params: ["query": name])) else {
            return nil
        }
        let match = response.results.first { $0.name.caseInsensitiveCompare(name) == .orderedSame }
            ?? response.results.first
        if let id = match?.id {
            resolvedIDs[key] = id
        }
        return match?.id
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
    ///   - `TMDbError/missingCredentials` if there is no access token
    ///   - `TMDbError/apiError(_:_:)` if the HTTP status code is outside the `200..<300` range
    ///   - `TMDbError/decodingError(_:)` if the JSON doesn't match the struct
    private struct ErrorBody: Decodable {
        let statusMessage: String

        enum CodingKeys: String, CodingKey {
            case statusMessage = "status_message"
        }
    }

    private func fetch<T: Decodable>(_ type: T.Type, from url: URL) async throws -> T {
        guard !accessToken.isEmpty else { throw TMDbError.missingCredentials }

        var request = URLRequest(url: url)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await session.data(for: request)
        
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            let msg = (try? JSONDecoder().decode(ErrorBody.self, from: data))?.statusMessage ?? "Erro desconhecido"
            throw TMDbError.apiError(http.statusCode, msg)
        }
        
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw TMDbError.decodingError(error)
        }
    }
}
