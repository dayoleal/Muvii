//
//  SpokenLanguageModel.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import Foundation

/// A model that represents the language of the movie
///
/// The `SpokenLanguage` struct is used to decode the data returned by the API
/// and present the language spoken in the movie
struct SpokenLanguage: Codable {
    let englishName: String
    let iso6391: String
    let name: String

    /// Coding keys used to map the JSON api response to the genre struct
    enum CodingKeys: String, CodingKey {
        case name
        case englishName = "english_name"
        case iso6391 = "iso_639_1"
    }
}
