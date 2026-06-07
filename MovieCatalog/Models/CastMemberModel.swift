//
//  CastMemberModel.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import Foundation

/// A model that represents information about a specific Cast Member that participated in a movie
///
/// The `CastMember` struct is used to decode the data returned by the API
/// and present the cast member's information
struct CastMember: Codable, Identifiable {
    let id: Int
    let name: String
    let character: String
    let profilePath: String?
    let order: Int

    /// Coding keys used to map the JSON api response to the cast member struct
    enum CodingKeys: String, CodingKey {
        case id, name, character, order
        case profilePath = "profile_path"
    }

    /// Computed variable that returns the complete URL of the member profile picture
    /// based on the `profilePath`
    var profileURL: URL? {
        guard let path = profilePath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w185\(path)")
    }
}

/// A model that represents a list of crew and cast members of a specific movie
struct Credits: Codable {
    let cast: [CastMember]
    let crew: [CrewMember]
}
