//
//  GenreModel.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import Foundation

/// A model that represents the genre of the movie
///
/// The `Gente` struct is used to decode the data returned by the API
/// and present genre or genres of a specific movie
struct Genre: Codable, Identifiable {
    let id: Int
    let name: String
}

struct GenreResponse: Codable {
    let genres: [Genre]
}
