//
//  CrewMemberModel.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import Foundation

/// A model that represents information about a specific Crew Member that participated in a movie
///
/// The `CrewMember` struct is used to decode the data returned by the API
/// and present the crew member's information
struct CrewMember: Codable, Identifiable {
    let id: Int
    let name: String
    let job: String
    let department: String
    let profilePath: String?

    /// Coding keys used to map the JSON api response to the crew member struct
    enum CodingKeys: String, CodingKey {
        case id, name, job, department
        case profilePath = "profile_path"
    }
}
