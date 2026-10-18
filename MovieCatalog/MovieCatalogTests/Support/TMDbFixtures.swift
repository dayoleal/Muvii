//
//  TMDbFixtures.swift
//  MovieCatalogTests
//
//  Created by Dayô Araújo on 17/10/26.
//

import Foundation

/// Canned TMDb responses.
enum TMDbFixtures {

    static func data(_ json: String) -> Data {
        Data(json.utf8)
    }

    /// One movie as it appears in a list.
    static func movieJSON(id: Int = 1, title: String = "Duna", releaseDate: String = "2024-02-27") -> String {
        """
        {"id":\(id),"title":"\(title)","original_title":"\(title)","overview":"Sinopse",
        "poster_path":"/poster.jpg","backdrop_path":null,"release_date":"\(releaseDate)",
        "vote_average":8.3,"vote_count":100,"popularity":10.5,"genre_ids":[18,35],
        "adult":false,"video":false,"original_language":"en"}
        """
    }

    /// A page of movies with the given ids.
    static func page(ids: [Int], page: Int = 1, totalPages: Int = 1) -> Data {
        let movies = ids.map { movieJSON(id: $0, title: "Filme \($0)") }.joined(separator: ",")
        return data("""
        {"page":\(page),"results":[\(movies)],"total_pages":\(totalPages),"total_results":\(ids.count)}
        """)
    }

    static let genres = data("""
    {"genres":[{"id":18,"name":"Drama"},{"id":35,"name":"Comedy"}]}
    """)

    static let apiError = data("""
    {"success":false,"status_code":7,"status_message":"Invalid API key: You must be granted a valid key."}
    """)

    /// A movie with a director and twelve cast members.
    static let detail: Data = {
        let cast = (0..<12).map {
            #"{"id":\#($0),"name":"Ator \#($0)","character":"Papel \#($0)","profile_path":null,"order":\#($0)}"#
        }.joined(separator: ",")

        return data("""
        {"id":693134,"title":"Duna: Parte Dois","original_title":"Dune: Part Two","overview":"Sinopse",
        "poster_path":null,"backdrop_path":null,"release_date":"2024-02-27","vote_average":8.3,
        "vote_count":2500,"popularity":150.0,"runtime":166,"budget":190000000,"revenue":711000000,
        "status":"Released","tagline":"Long live the fighters.","adult":false,"original_language":"en",
        "genres":[{"id":878,"name":"Science Fiction"}],
        "production_companies":[{"id":923,"name":"Legendary Pictures","logo_path":null,"origin_country":"US"}],
        "spoken_languages":[{"english_name":"English","iso_639_1":"en","name":"English"}],
        "credits":{"cast":[\(cast)],
        "crew":[{"id":1,"name":"Denis Villeneuve","job":"Director","department":"Directing","profile_path":null},
        {"id":2,"name":"Hans Zimmer","job":"Original Music Composer","department":"Sound","profile_path":null}]}}
        """)
    }()
}
