//
//  MovieCatalogTests.swift
//  MovieCatalogTests
//
//  Created by Dayô Araújo on 07/06/26.
//

import Foundation
import Testing
@testable import MovieCatalog

@MainActor
@Suite("Movie models")
struct MovieModelTests {

    private func decodeMovie(_ json: String) throws -> Movie {
        try JSONDecoder().decode(Movie.self, from: TMDbFixtures.data(json))
    }

    @Test func movieDecodesTheSnakeCaseKeys() throws {
        let movie = try decodeMovie(TMDbFixtures.movieJSON(id: 7, title: "Aftersun", releaseDate: "2022-10-21"))

        #expect(movie.id == 7)
        #expect(movie.title == "Aftersun")
        #expect(movie.originalTitle == "Aftersun")
        #expect(movie.releaseDate == "2022-10-21")
        #expect(movie.voteAverage == 8.3)
        #expect(movie.voteCount == 100)
        #expect(movie.genreIds == [18, 35])
        #expect(movie.originalLanguage == "en")
    }

    @Test func imageURLsUseTheRightSizes() throws {
        let json = TMDbFixtures.movieJSON().replacingOccurrences(of: #""backdrop_path":null"#, with: #""backdrop_path":"/back.jpg""#)
        let movie = try decodeMovie(json)

        #expect(movie.posterURL?.absoluteString == "https://image.tmdb.org/t/p/w500/poster.jpg")
        #expect(movie.backdropURL?.absoluteString == "https://image.tmdb.org/t/p/w1280/back.jpg")
    }

    @Test func missingImagePathsGiveNoURL() throws {
        let json = TMDbFixtures.movieJSON().replacingOccurrences(of: #""poster_path":"/poster.jpg""#, with: #""poster_path":null"#)
        let movie = try decodeMovie(json)

        #expect(movie.posterURL == nil)
        #expect(movie.backdropURL == nil)
    }

    @Test func releaseYearIsTheFirstFourCharacters() throws {
        #expect(try decodeMovie(TMDbFixtures.movieJSON(releaseDate: "1953-11-03")).releaseYear == "1953")
        #expect(try decodeMovie(TMDbFixtures.movieJSON(releaseDate: "")).releaseYear == "")
    }

    @Test func releaseDateIsFormattedOrLeftAsIs() throws {
        let formatted = try decodeMovie(TMDbFixtures.movieJSON(releaseDate: "2024-02-27")).formattedReleaseDate
        #expect(formatted.contains("27"))
        #expect(formatted.contains("2024"))
        #expect(formatted != "2024-02-27")

        #expect(try decodeMovie(TMDbFixtures.movieJSON(releaseDate: "soon")).formattedReleaseDate == "soon")
        #expect(try decodeMovie(TMDbFixtures.movieJSON(releaseDate: "")).formattedReleaseDate == "")
    }

    @Test func movieResponseDecodesPagination() throws {
        let response = try JSONDecoder().decode(MovieResponse.self, from: TMDbFixtures.page(ids: [1, 2], page: 3, totalPages: 9))

        #expect(response.page == 3)
        #expect(response.totalPages == 9)
        #expect(response.totalResults == 2)
        #expect(response.results.count == 2)
    }

    @Test func detailDecodesEverythingTheScreenNeeds() throws {
        let detail = try JSONDecoder().decode(MovieDetail.self, from: TMDbFixtures.detail)

        #expect(detail.title == "Duna: Parte Dois")
        #expect(detail.genres.map(\.name) == ["Science Fiction"])
        #expect(detail.productionCompanies.first?.name == "Legendary Pictures")
        #expect(detail.spokenLanguages.first?.englishName == "English")
        #expect(detail.status == "Released")
        #expect(detail.releaseYear == "2024")
        #expect(detail.credits?.cast.count == 12)
    }

    @Test func runtimeIsShownInHoursAndMinutes() throws {
        func detail(runtime: String) throws -> MovieDetail {
            let json = String(decoding: TMDbFixtures.detail, as: UTF8.self)
                .replacingOccurrences(of: #""runtime":166"#, with: #""runtime":\#(runtime)"#)
            return try JSONDecoder().decode(MovieDetail.self, from: TMDbFixtures.data(json))
        }

        #expect(try detail(runtime: "166").formattedRuntime == "2h 46min")
        #expect(try detail(runtime: "120").formattedRuntime == "2h 0min")
        #expect(try detail(runtime: "45").formattedRuntime == "45min")
        #expect(try detail(runtime: "0").formattedRuntime == "N/A")
        #expect(try detail(runtime: "null").formattedRuntime == "N/A")
    }
}

@MainActor
@Suite("Search filters")
struct SearchFiltersTests {

    private var currentYear: Int { Calendar.current.component(.year, from: Date()) }

    @Test func defaultFiltersAreInactive() {
        #expect(SearchFilters().hasActiveFilters == false)
    }

    @Test func changingAnyCriterionActivatesTheFilters() {
        var years = SearchFilters()
        years.minYear = 1950
        #expect(years.hasActiveFilters)

        var maxYear = SearchFilters()
        maxYear.maxYear = currentYear - 1
        #expect(maxYear.hasActiveFilters)

        var genres = SearchFilters()
        genres.selectedGenres = [18]
        #expect(genres.hasActiveFilters)

        var language = SearchFilters()
        language.originalLanguage = "ja"
        #expect(language.hasActiveFilters)
    }

    @Test func sortingDoesNotCountAsAFilter() {
        var filters = SearchFilters()
        filters.sortBy = .voteAverageDesc
        #expect(filters.hasActiveFilters == false)
    }

    @Test func everySortOptionHasANameAndAUniqueApiValue() {
        let options = SortOption.allCases
        #expect(options.allSatisfy { !$0.displayName.isEmpty })
        #expect(Set(options.map(\.rawValue)).count == options.count)
        #expect(SortOption.popularityDesc.rawValue == "popularity.desc")
    }
}
