//
//  ProductionCompanyModel.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import Foundation

/// A model that represents the company that produced the movie
///
/// The `ProductionCompany` struct is used to decode the data returned by the API
/// and present the company that produced a specific movie
struct ProductionCompany: Codable, Identifiable {
    let id: Int
    let name: String
    let logoPath: String?
    let originCountry: String

    /// Coding keys used to map the JSON api response to the production company struct
    enum CodingKeys: String, CodingKey {
        case id, name
        case logoPath = "logo_path"
        case originCountry = "origin_country"
    }
}
