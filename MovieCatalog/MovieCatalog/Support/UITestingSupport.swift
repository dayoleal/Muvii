//
//  UITestingSupport.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

#if DEBUG
import Foundation

/// Lets UI tests run without the network or a TMDb token.
///
/// When the app is launched with ``LaunchArguments/uiTesting``, ``TMDbService/shared`` uses a session whose
/// requests are answered by ``FixtureURLProtocol`` with the films in ``UITestFixtures``. This file is compiled
/// only into debug builds.
enum UITestingSupport {
    /// A session that never leaves the device.
    static func makeSession() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [FixtureURLProtocol.self]
        return URLSession(configuration: configuration)
    }
}

/// A `URLProtocol` that answers TMDb requests from ``UITestFixtures``.
nonisolated final class FixtureURLProtocol: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { true }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        let (status, body) = UITestFixtures.response(for: request.url)
        let response = HTTPURLResponse(
            url: request.url ?? URL(fileURLWithPath: "/"),
            statusCode: status,
            httpVersion: "HTTP/1.1",
            headerFields: ["Content-Type": "application/json"]
        )!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: body)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

/// A handful of real films, split the way the home screen splits them.
///
/// - Indie: Aftersun, Past Lives
/// - Clássicos: Tokyo Story, Stalker
/// - Em Cartaz: Poor Things
/// - Populares: Dune: Part Two
nonisolated enum UITestFixtures {

    nonisolated struct Film {
        let id: Int
        let title: String
        let date: String
        let overview: String
        let rating: Double
        let genres: [Int]
        let runtime: Int
        let director: String
        let cast: [(name: String, character: String)]
    }

    static let genreNames: [Int: String] = [
        18: "Drama", 10749: "Romance", 35: "Comedy", 878: "Science Fiction", 12: "Adventure"
    ]

    static let aftersun = Film(
        id: 965150, title: "Aftersun", date: "2022-10-21",
        overview: "Sophie reflects on the shared joy and private melancholy of a holiday she took with her father.",
        rating: 7.7, genres: [18], runtime: 102, director: "Charlotte Wells",
        cast: [("Paul Mescal", "Calum"), ("Frankie Corio", "Sophie")]
    )
    static let pastLives = Film(
        id: 666277, title: "Past Lives", date: "2023-06-02",
        overview: "Two childhood friends are separated and reunited twenty years later for one fateful week.",
        rating: 7.8, genres: [18, 10749], runtime: 106, director: "Celine Song",
        cast: [("Greta Lee", "Nora"), ("Teo Yoo", "Hae Sung")]
    )
    static let tokyoStory = Film(
        id: 18148, title: "Tokyo Story", date: "1953-11-03",
        overview: "An elderly couple visit their grown children in Tokyo and find them too busy to spare the time.",
        rating: 8.2, genres: [18], runtime: 136, director: "Yasujiro Ozu",
        cast: [("Chishu Ryu", "Shukichi Hirayama"), ("Setsuko Hara", "Noriko")]
    )
    static let stalker = Film(
        id: 1398, title: "Stalker", date: "1979-05-25",
        overview: "A guide leads two men through the Zone, a place where a room is said to grant wishes.",
        rating: 8.0, genres: [878, 18], runtime: 162, director: "Andrei Tarkovsky",
        cast: [("Alisa Freindlich", "Stalker's Wife"), ("Aleksandr Kaidanovsky", "Stalker")]
    )
    static let poorThings = Film(
        id: 792307, title: "Poor Things", date: "2023-12-07",
        overview: "Bella Baxter is brought back to life by an unorthodox scientist and runs off on an adventure.",
        rating: 7.8, genres: [878, 35], runtime: 141, director: "Yorgos Lanthimos",
        cast: [("Emma Stone", "Bella Baxter"), ("Mark Ruffalo", "Duncan Wedderburn")]
    )
    static let dune = Film(
        id: 693134, title: "Dune: Part Two", date: "2024-02-27",
        overview: "Paul Atreides unites with the Fremen while seeking revenge against those who destroyed his family.",
        rating: 8.2, genres: [878, 12], runtime: 166, director: "Denis Villeneuve",
        cast: [("Timothee Chalamet", "Paul Atreides"), ("Zendaya", "Chani")]
    )

    static let all = [aftersun, pastLives, tokyoStory, stalker, poorThings, dune]
    static let indie = [aftersun, pastLives]
    static let classics = [tokyoStory, stalker]

    // MARK: - Routing

    /// The status code and JSON body for a TMDb URL.
    static func response(for url: URL?) -> (status: Int, body: Data) {
        if LaunchArguments.isSimulatingNetworkFailure {
            return (500, json(["status_message": "Falha simulada para o teste"]))
        }
        guard let url else { return (404, json(["status_message": "Not found"])) }

        let path = url.path.replacingOccurrences(of: "/3", with: "", options: .anchored)
        let query = Dictionary(
            (URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []).map { ($0.name, $0.value ?? "") },
            uniquingKeysWith: { first, _ in first }
        )

        switch path {
        case "/genre/movie/list":
            return (200, json(["genres": genreNames.sorted { $0.key < $1.key }.map { ["id": $0.key, "name": $0.value] as [String: Any] }]))

        case "/movie/popular":
            return (200, page([dune]))
        case "/movie/now_playing":
            return (200, page([poorThings]))
        case "/movie/top_rated", "/movie/upcoming":
            return (200, page([]))

        case "/search/company", "/search/keyword":
            let name = query["query"] ?? ""
            return (200, json(["results": [["id": abs(name.hashValue % 100_000), "name": name] as [String: Any]]]))

        case "/search/movie":
            let text = (query["query"] ?? "").lowercased()
            return (200, page(all.filter { $0.title.lowercased().contains(text) }))

        case "/discover/movie":
            return (200, page(discover(query)))

        default:
            if path.hasPrefix("/movie/"), let id = Int(path.dropFirst("/movie/".count)),
               let film = all.first(where: { $0.id == id }) {
                return (200, detail(film))
            }
            return (404, json(["status_message": "Not found"]))
        }
    }

    private static func discover(_ query: [String: String]) -> [Film] {
        if query["with_companies"] != nil || query["with_keywords"] != nil { return indie }
        if query["primary_release_date.lte"] == "1979-12-31" { return classics }

        var films = all
        if let genres = query["with_genres"] {
            let wanted = Set(genres.split(separator: ",").compactMap { Int($0) })
            films = films.filter { !wanted.isDisjoint(with: $0.genres) }
        }
        if let from = query["primary_release_date.gte"].flatMap({ Int($0.prefix(4)) }) {
            films = films.filter { (Int($0.date.prefix(4)) ?? 0) >= from }
        }
        if let to = query["primary_release_date.lte"].flatMap({ Int($0.prefix(4)) }) {
            films = films.filter { (Int($0.date.prefix(4)) ?? 0) <= to }
        }
        return films
    }

    // MARK: - JSON

    private static func summary(_ film: Film) -> [String: Any] {
        [
            "id": film.id,
            "title": film.title,
            "original_title": film.title,
            "overview": film.overview,
            "poster_path": NSNull(),
            "backdrop_path": NSNull(),
            "release_date": film.date,
            "vote_average": film.rating,
            "vote_count": 1_000,
            "popularity": 50.0,
            "genre_ids": film.genres,
            "adult": false,
            "video": false,
            "original_language": "en"
        ]
    }

    private static func page(_ films: [Film]) -> Data {
        json([
            "page": 1,
            "results": films.map(summary),
            "total_pages": 1,
            "total_results": films.count
        ])
    }

    private static func detail(_ film: Film) -> Data {
        var body = summary(film)
        body["genre_ids"] = nil
        body["runtime"] = film.runtime
        body["budget"] = 0
        body["revenue"] = 0
        body["status"] = "Released"
        body["tagline"] = "A fixture for UI tests"
        body["genres"] = film.genres.map { ["id": $0, "name": genreNames[$0] ?? ""] as [String: Any] }
        body["production_companies"] = [Any]()
        body["spoken_languages"] = [["english_name": "English", "iso_639_1": "en", "name": "English"] as [String: Any]]
        body["credits"] = [
            "cast": film.cast.enumerated().map { index, member in
                ["id": film.id * 10 + index, "name": member.name, "character": member.character,
                 "profile_path": NSNull(), "order": index] as [String: Any]
            },
            "crew": [
                ["id": film.id * 10 + 9, "name": film.director, "job": "Director",
                 "department": "Directing", "profile_path": NSNull()] as [String: Any]
            ]
        ] as [String: Any]
        return json(body)
    }

    private static func json(_ object: [String: Any]) -> Data {
        (try? JSONSerialization.data(withJSONObject: object)) ?? Data()
    }
}
#endif
