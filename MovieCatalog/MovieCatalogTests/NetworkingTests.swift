//
//  NetworkingTests.swift
//  MovieCatalogTests
//
//  Created by Dayô Araújo on 17/10/26.
//

import Foundation
import Testing
@testable import MovieCatalog

// MARK: - Helpers

/// A service whose requests are answered by `handler`.
@MainActor
private func makeService(token: String = "test-token", _ handler: @escaping StubURLProtocol.Handler) -> TMDbService {
    StubURLProtocol.install(handler)
    return TMDbService(session: StubURLProtocol.makeSession(), accessToken: token)
}

/// The error thrown by `work`, or `nil` when it succeeds.
private func thrownError(_ work: () async throws -> Void) async -> Error? {
    do {
        try await work()
        return nil
    } catch {
        return error
    }
}

/// Answers the lookups and lists the home screen needs: genres, studio/keyword searches and a single movie.
private func catalogHandler(_ request: URLRequest) throws -> (statusCode: Int, data: Data) {
    switch request.path {
    case "/3/genre/movie/list":
        return (200, TMDbFixtures.genres)
    case "/3/search/company", "/3/search/keyword":
        let name = request.query["query"] ?? ""
        return (200, TMDbFixtures.data(#"{"results":[{"id":7,"name":"\#(name)"}]}"#))
    default:
        return (200, TMDbFixtures.page(ids: [1]))
    }
}

/// The stub is shared by every test, so everything that uses it runs one test at a time.
@MainActor
@Suite("Networking", .serialized)
struct NetworkingTests {

    // MARK: - TMDbService

    @MainActor
    @Suite("TMDbService")
    struct ServiceTests {

        @Test func sendsTheBearerTokenAndTheCommonParameters() async throws {
            let service = makeService(token: "secret-token") { _ in (200, TMDbFixtures.page(ids: [1])) }

            _ = try await service.fetchPopularMovies(page: 3)

            let request = try #require(StubURLProtocol.requests.first)
            #expect(request.path == "/3/movie/popular")
            #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer secret-token")
            #expect(request.query["page"] == "3")
            #expect(request.query["region"] == TMDbConfig.region)
            #expect(request.query["language"] == TMDbConfig.language)
        }

        @Test func decodesAPageOfMovies() async throws {
            let service = makeService { _ in (200, TMDbFixtures.page(ids: [10, 20], page: 2, totalPages: 5)) }

            let response = try await service.fetchNowPlayingMovies(page: 2)

            #expect(response.page == 2)
            #expect(response.totalPages == 5)
            #expect(response.results.map(\.id) == [10, 20])
            #expect(response.results.first?.genreIds == [18, 35])
        }

        @Test func eachListUsesItsOwnEndpoint() async throws {
            let service = makeService { _ in (200, TMDbFixtures.page(ids: [1])) }

            _ = try await service.fetchPopularMovies()
            _ = try await service.fetchNowPlayingMovies()
            _ = try await service.fetchTopRatedMovies()
            _ = try await service.fetchUpcomingMovies()

            #expect(StubURLProtocol.requests.map(\.path) == [
                "/3/movie/popular", "/3/movie/now_playing", "/3/movie/top_rated", "/3/movie/upcoming"
            ])
        }

        @Test func searchSendsTheQueryUntouchedAndHidesAdultFilms() async throws {
            let service = makeService { _ in (200, TMDbFixtures.page(ids: [])) }

            _ = try await service.searchMovies(query: "Paris, Texas & co")

            let request = try #require(StubURLProtocol.requests.first)
            #expect(request.path == "/3/search/movie")
            #expect(request.query["query"] == "Paris, Texas & co")
            #expect(request.query["include_adult"] == "false")
        }

        @Test func discoverTranslatesTheFiltersIntoParameters() async throws {
            let service = makeService { _ in (200, TMDbFixtures.page(ids: [])) }
            var filters = SearchFilters()
            filters.sortBy = .voteAverageDesc
            filters.minYear = 1990
            filters.maxYear = 2000
            filters.selectedGenres = [18, 35]
            filters.originalLanguage = "fr"

            _ = try await service.discoverMovies(filters: filters, page: 2)

            let query = try #require(StubURLProtocol.requests.first).query
            #expect(query["sort_by"] == "vote_average.desc")
            #expect(query["primary_release_date.gte"] == "1990-01-01")
            #expect(query["primary_release_date.lte"] == "2000-12-31")
            #expect(Set((query["with_genres"] ?? "").split(separator: ",")) == ["18", "35"])
            #expect(query["with_original_language"] == "fr")
            #expect(query["page"] == "2")
        }

        @Test func discoverOmitsGenreAndLanguageWhenNotSelected() async throws {
            let service = makeService { _ in (200, TMDbFixtures.page(ids: [])) }

            _ = try await service.discoverMovies(filters: SearchFilters())

            let query = try #require(StubURLProtocol.requests.first).query
            #expect(query["with_genres"] == nil)
            #expect(query["with_original_language"] == nil)
        }

        @Test func classicsAreCutOffAtTheClassicsDateAndSortedByRating() async throws {
            let service = makeService { _ in (200, TMDbFixtures.page(ids: [])) }

            _ = try await service.fetchClassicMovies()

            let request = try #require(StubURLProtocol.requests.first)
            #expect(request.path == "/3/discover/movie")
            #expect(request.query["primary_release_date.lte"] == TMDbConfig.classicsUntil)
            #expect(request.query["sort_by"] == "vote_average.desc")
        }

        @Test func indieLooksUpEveryStudioThenDiscoversFilmsFromAnyOfThem() async throws {
            let service = makeService { request in
                if request.path == "/3/search/company" {
                    let name = request.query["query"] ?? ""
                    let id = (TMDbConfig.indieStudios.firstIndex(of: name) ?? 98) + 1
                    return (200, TMDbFixtures.data(#"{"results":[{"id":\#(id),"name":"\#(name)"}]}"#))
                }
                return (200, TMDbFixtures.page(ids: [1]))
            }

            _ = try await service.fetchIndieMovies()

            let lookups = StubURLProtocol.requests.filter { $0.path == "/3/search/company" }
            #expect(lookups.compactMap { $0.query["query"] } == TMDbConfig.indieStudios)

            let discover = try #require(StubURLProtocol.requests.last)
            #expect(discover.path == "/3/discover/movie")
            // A pipe means "any of these companies".
            let companies = (discover.query["with_companies"] ?? "").split(separator: "|")
            #expect(companies.count == TMDbConfig.indieStudios.count)
            #expect(discover.query["with_keywords"] == nil)
        }

        @Test func indieRemembersStudioIDsBetweenCalls() async throws {
            let service = makeService(catalogHandler)

            _ = try await service.fetchIndieMovies()
            _ = try await service.fetchIndieMovies(page: 2)

            let lookups = StubURLProtocol.requests.filter { $0.path == "/3/search/company" }
            #expect(lookups.count == TMDbConfig.indieStudios.count, "Each studio is looked up only once")
        }

        @Test func indieFallsBackToTheKeywordWhenNoStudioIsFound() async throws {
            let service = makeService { request in
                switch request.path {
                case "/3/search/company":
                    return (200, TMDbFixtures.data(#"{"results":[]}"#))
                case "/3/search/keyword":
                    return (200, TMDbFixtures.data(#"{"results":[{"id":99,"name":"independent film"}]}"#))
                default:
                    return (200, TMDbFixtures.page(ids: [1]))
                }
            }

            _ = try await service.fetchIndieMovies()

            let discover = try #require(StubURLProtocol.requests.last)
            #expect(discover.query["with_keywords"] == "99")
            #expect(discover.query["with_companies"] == nil)
        }

        @Test func indieFailsWithANotFoundErrorWhenNothingCanBeResolved() async {
            let service = makeService { _ in (200, TMDbFixtures.data(#"{"results":[]}"#)) }

            let error = await thrownError { _ = try await service.fetchIndieMovies() }

            guard case .apiError(let code, _)? = error as? TMDbError else {
                Issue.record("Expected an apiError, got \(String(describing: error))")
                return
            }
            #expect(code == 404)
        }

        @Test func detailAsksForTheCreditsAndDecodesThem() async throws {
            let service = makeService { _ in (200, TMDbFixtures.detail) }

            let detail = try await service.fetchMovieDetail(id: 693134)

            let request = try #require(StubURLProtocol.requests.first)
            #expect(request.path == "/3/movie/693134")
            #expect(request.query["append_to_response"] == "credits")
            #expect(detail.title == "Duna: Parte Dois")
            #expect(detail.runtime == 166)
            #expect(detail.credits?.cast.count == 12)
            #expect(detail.credits?.crew.first?.job == "Director")
        }

        @Test func genresAreReturnedAsAList() async throws {
            let service = makeService { _ in (200, TMDbFixtures.genres) }

            let genres = try await service.fetchGenres()

            #expect(genres.map(\.name) == ["Drama", "Comedy"])
        }

        // MARK: Errors

        @Test func anErrorResponseCarriesTheStatusAndTheApiMessage() async {
            let service = makeService { _ in (401, TMDbFixtures.apiError) }

            let error = await thrownError { _ = try await service.fetchPopularMovies() }

            guard case .apiError(let code, let message)? = error as? TMDbError else {
                Issue.record("Expected an apiError, got \(String(describing: error))")
                return
            }
            #expect(code == 401)
            #expect(message.hasPrefix("Invalid API key"))
        }

        @Test func anErrorResponseWithoutABodyUsesADefaultMessage() async {
            let service = makeService { _ in (500, Data()) }

            let error = await thrownError { _ = try await service.fetchPopularMovies() }

            guard case .apiError(let code, let message)? = error as? TMDbError else {
                Issue.record("Expected an apiError, got \(String(describing: error))")
                return
            }
            #expect(code == 500)
            #expect(message == "Erro desconhecido")
        }

        @Test func aBodyThatDoesNotMatchTheModelIsADecodingError() async {
            let service = makeService { _ in (200, TMDbFixtures.data("{}")) }

            let error = await thrownError { _ = try await service.fetchPopularMovies() }

            guard case .decodingError? = error as? TMDbError else {
                Issue.record("Expected a decodingError, got \(String(describing: error))")
                return
            }
        }

        @Test func transportFailuresReachTheCaller() async {
            let service = makeService { _ in throw URLError(.notConnectedToInternet) }

            let error = await thrownError { _ = try await service.fetchPopularMovies() }

            #expect((error as? URLError)?.code == .notConnectedToInternet)
        }

        @Test func withoutATokenNothingIsSent() async {
            let service = makeService(token: "") { _ in (200, TMDbFixtures.page(ids: [1])) }

            let error = await thrownError { _ = try await service.fetchPopularMovies() }

            guard case .missingCredentials? = error as? TMDbError else {
                Issue.record("Expected missingCredentials, got \(String(describing: error))")
                return
            }
            #expect(StubURLProtocol.requests.isEmpty)
        }

        @Test func everyErrorHasAReadableMessage() {
            let errors: [TMDbError] = [
                .invalidURL,
                .networkError(URLError(.timedOut)),
                .decodingError(URLError(.cannotDecodeContentData)),
                .apiError(401, "Invalid key"),
                .missingCredentials
            ]
            for error in errors {
                #expect(error.errorDescription?.isEmpty == false)
            }
            #expect(TMDbError.apiError(401, "Invalid key").errorDescription?.contains("401") == true)
        }
    }

    // MARK: - MovieListViewModel

    @MainActor
    @Suite("MovieListViewModel")
    struct ListViewModelTests {

        @Test func startsOnTheIndieSession() {
            let viewModel = MovieListViewModel(loadsOnInit: false)

            #expect(viewModel.selectedCategory == .indie)
            #expect(viewModel.movies.isEmpty)
        }

        @Test func eachCategoryReadsItsOwnEndpoint() async {
            let service = makeService(catalogHandler)
            let viewModel = MovieListViewModel(service: service, loadsOnInit: false)

            let expected: [(MovieCategory, String)] = [
                (.popular, "/3/movie/popular"),
                (.nowPlaying, "/3/movie/now_playing"),
                (.classics, "/3/discover/movie"),
                (.indie, "/3/discover/movie")
            ]
            for (category, path) in expected {
                viewModel.selectedCategory = category
                await viewModel.fetchMovies(reset: true)
                #expect(StubURLProtocol.requests.last?.path == path, "\(category.displayName)")
            }
            #expect(viewModel.movies.map(\.id) == [1])
        }

        @Test func aSearchWinsOverTheCategory() async {
            let service = makeService(catalogHandler)
            let viewModel = MovieListViewModel(service: service, loadsOnInit: false)
            viewModel.selectedCategory = .popular
            viewModel.searchQuery = "dune"

            await viewModel.fetchMovies(reset: true)

            #expect(StubURLProtocol.requests.last?.path == "/3/search/movie")
            #expect(StubURLProtocol.requests.last?.query["query"] == "dune")
        }

        @Test func aBlankSearchIsIgnored() async {
            let service = makeService(catalogHandler)
            let viewModel = MovieListViewModel(service: service, loadsOnInit: false)
            viewModel.selectedCategory = .popular
            viewModel.searchQuery = "   "

            await viewModel.fetchMovies(reset: true)

            #expect(StubURLProtocol.requests.last?.path == "/3/movie/popular")
        }

        @Test func activeFiltersUseDiscover() async {
            let service = makeService(catalogHandler)
            let viewModel = MovieListViewModel(service: service, loadsOnInit: false)
            viewModel.filters.selectedGenres = [18]

            await viewModel.fetchMovies(reset: true)

            #expect(StubURLProtocol.requests.last?.path == "/3/discover/movie")
            #expect(StubURLProtocol.requests.last?.query["with_genres"] == "18")
        }

        @Test func nextPagesAreAppendedWithoutDuplicates() async {
            let service = makeService { request in
                let page = Int(request.query["page"] ?? "1") ?? 1
                return (200, TMDbFixtures.page(ids: page == 1 ? [1, 2] : [2, 3], page: page, totalPages: 2))
            }
            let viewModel = MovieListViewModel(service: service, loadsOnInit: false)
            viewModel.selectedCategory = .popular

            await viewModel.fetchMovies(reset: true)
            #expect(viewModel.movies.map(\.id) == [1, 2])
            #expect(viewModel.canLoadMore)

            await viewModel.fetchMovies(reset: false)
            #expect(viewModel.movies.map(\.id) == [1, 2, 3])
            #expect(StubURLProtocol.requests.last?.query["page"] == "2")
            #expect(!viewModel.canLoadMore)
        }

        @Test func loadMoreDoesNothingOnTheLastPage() async {
            let service = makeService { _ in (200, TMDbFixtures.page(ids: [1], page: 1, totalPages: 1)) }
            let viewModel = MovieListViewModel(service: service, loadsOnInit: false)
            viewModel.selectedCategory = .popular
            await viewModel.fetchMovies(reset: true)
            let sent = StubURLProtocol.requests.count

            viewModel.loadMore()
            await Task.yield()

            #expect(StubURLProtocol.requests.count == sent)
        }

        @Test func aFailureOnTheFirstPageShowsTheErrorAndEmptiesTheList() async {
            let service = makeService { _ in (500, TMDbFixtures.apiError) }
            let viewModel = MovieListViewModel(service: service, loadsOnInit: false)
            viewModel.selectedCategory = .popular

            await viewModel.fetchMovies(reset: true)

            #expect(viewModel.movies.isEmpty)
            #expect(viewModel.error != nil)
            #expect(!viewModel.isLoading)
        }

        @Test func aFailureOnALaterPageKeepsTheMoviesAndRetriesTheSamePage() async {
            let service = makeService { _ in
                (200, TMDbFixtures.page(ids: [1, 2], page: 1, totalPages: 3))
            }
            let viewModel = MovieListViewModel(service: service, loadsOnInit: false)
            viewModel.selectedCategory = .popular
            await viewModel.fetchMovies(reset: true)

            StubURLProtocol.install { _ in (500, Data()) }
            await viewModel.fetchMovies(reset: false)
            #expect(viewModel.movies.map(\.id) == [1, 2])
            #expect(viewModel.error != nil)
            #expect(!viewModel.isLoadingMore)

            StubURLProtocol.install { request in
                (200, TMDbFixtures.page(ids: [3], page: Int(request.query["page"] ?? "0") ?? 0, totalPages: 3))
            }
            await viewModel.fetchMovies(reset: false)
            #expect(StubURLProtocol.requests.last?.query["page"] == "2", "The failed page is requested again")
            #expect(viewModel.movies.map(\.id) == [1, 2, 3])
            #expect(viewModel.error == nil)
        }

        @Test func genreIDsAreResolvedToNames() async {
            let service = makeService(catalogHandler)
            let viewModel = MovieListViewModel(service: service, loadsOnInit: false)

            await viewModel.fetchGenres()

            #expect(viewModel.genreName(for: 18) == "Drama")
            #expect(viewModel.genreName(for: 999) == "")
        }

        @Test func theHomeScreenLoadsGenresAndMoviesOnInit() async throws {
            let service = makeService(catalogHandler)

            let viewModel = MovieListViewModel(service: service)

            // The initial load runs in a task; give it a moment.
            for _ in 0..<100 where viewModel.movies.isEmpty || viewModel.genres.isEmpty {
                try await Task.sleep(for: .milliseconds(20))
            }
            #expect(!viewModel.movies.isEmpty)
            #expect(!viewModel.genres.isEmpty)
        }

        @Test func categoriesKeepTheirOrderAndNames() {
            #expect(MovieCategory.allCases == [.indie, .classics, .nowPlaying, .popular])
            #expect(MovieCategory.allCases.map(\.displayName) == ["Indie", "Clássicos", "Em Cartaz", "Populares"])
            #expect(Set(MovieCategory.allCases.map(\.id)).count == 4)
        }
    }

    // MARK: - MovieDetailViewModel

    @MainActor
    @Suite("MovieDetailViewModel")
    struct DetailViewModelTests {
        private let movie = Movie(
            id: 693134, title: "Duna: Parte Dois", originalTitle: "Dune: Part Two", overview: "Sinopse",
            posterPath: nil, backdropPath: nil, releaseDate: "2024-02-27", voteAverage: 8.3, voteCount: 2500,
            popularity: 150, genreIds: [878], adult: false, video: false, originalLanguage: "en"
        )

        @Test func loadFillsTheDetailTheDirectorAndTheMainCast() async {
            let service = makeService { _ in (200, TMDbFixtures.detail) }
            let viewModel = MovieDetailViewModel(movie: movie, service: service, loadsOnInit: false)
            #expect(viewModel.director == "N/A")
            #expect(viewModel.mainCast.isEmpty)

            await viewModel.load()

            #expect(viewModel.detail?.runtime == 166)
            #expect(viewModel.director == "Denis Villeneuve")
            #expect(viewModel.mainCast.count == 10, "Only the first ten cast members are shown")
            #expect(viewModel.mainCast.first?.name == "Ator 0")
            #expect(!viewModel.isLoading)
            #expect(viewModel.error == nil)
        }

        @Test func aFailureLeavesAnErrorAndNoDetail() async {
            let service = makeService { _ in (404, TMDbFixtures.data(#"{"status_message":"The resource could not be found."}"#)) }
            let viewModel = MovieDetailViewModel(movie: movie, service: service, loadsOnInit: false)

            await viewModel.load()

            #expect(viewModel.detail == nil)
            #expect(viewModel.error?.contains("404") == true)
            #expect(!viewModel.isLoading)
        }

        @Test func retryingAfterAFailureClearsTheError() async {
            let service = makeService { _ in (500, Data()) }
            let viewModel = MovieDetailViewModel(movie: movie, service: service, loadsOnInit: false)
            await viewModel.load()
            #expect(viewModel.error != nil)

            StubURLProtocol.install { _ in (200, TMDbFixtures.detail) }
            await viewModel.load()

            #expect(viewModel.error == nil)
            #expect(viewModel.detail != nil)
        }
    }
}
