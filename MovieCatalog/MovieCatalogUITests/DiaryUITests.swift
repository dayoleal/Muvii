//
//  DiaryUITests.swift
//  MovieCatalogUITests
//
//  Created by Dayô Araújo on 17/10/26.
//

import XCTest

/// "Meu diário": what the user saved shows up here and can be filtered.
final class DiaryUITests: UITestCase {

    @MainActor
    func testAnEmptyDiaryExplainsHowToFillIt() throws {
        let app = launchApp()
        assertExists(app.movie("Aftersun"))

        app.button("Meu diário").tap()

        assertExists(app.text("Nada por aqui ainda"))
        assertExists(app.button("Tudo, 0"))
        assertExists(app.button("Favoritos, 0"))
        assertExists(app.button("Assistidos, 0"))
        assertExists(app.button("Reviews, 0"))
        XCTAssertTrue(app.button("Tudo, 0").isSelected)
    }

    @MainActor
    func testWhatWasSavedAppearsInTheDiaryWithCounts() throws {
        let app = launchApp()
        openMovie("Aftersun", in: app)
        app.button("Favoritar").tap()
        assertExists(app.button("Favorito"))
        writeReview("Meu filme do ano.", in: app)
        goBack(in: app)

        app.button("Meu diário").tap()

        assertExists(app.button("Tudo, 1"))
        assertExists(app.button("Favoritos, 1"))
        assertExists(app.button("Assistidos, 1"))
        assertExists(app.button("Reviews, 1"))
        assertExists(app.element(containing: "Aftersun"))
        assertExists(app.element(containing: "Meu filme do ano."))
    }

    @MainActor
    func testFiltersShowOnlyTheMatchingMovies() throws {
        let app = launchApp()

        // Past Lives is only favorited; Aftersun is only watched.
        openMovie("Past Lives", in: app)
        app.button("Favoritar").tap()
        assertExists(app.button("Favorito"))
        goBack(in: app)

        openMovie("Aftersun", in: app)
        app.button("Assisti").tap()
        assertExists(app.button("Assistido"))
        goBack(in: app)

        app.button("Meu diário").tap()
        assertExists(app.button("Tudo, 2"))

        app.button("Favoritos, 1").tap()
        assertExists(app.element(containing: "Past Lives"))
        assertGone(app.element(containing: "Aftersun"))
        XCTAssertTrue(app.button("Favoritos, 1").isSelected)

        app.button("Assistidos, 1").tap()
        assertExists(app.element(containing: "Aftersun"))
        assertGone(app.element(containing: "Past Lives"))

        app.button("Reviews, 0").tap()
        assertExists(app.text("Nada por aqui ainda"))
    }

    @MainActor
    func testOpeningAMovieFromTheDiaryKeepsItsMarks() throws {
        let app = launchApp()
        openMovie("Aftersun", in: app)
        app.button("Favoritar").tap()
        assertExists(app.button("Favorito"))
        goBack(in: app)

        app.button("Meu diário").tap()
        let row = app.element(containing: "Aftersun")
        assertExists(row)
        row.tap()

        assertExists(app.button("Favorito"))
    }

    @MainActor
    func testUnfavoritingRemovesTheMovieFromTheDiary() throws {
        let app = launchApp()
        openMovie("Aftersun", in: app)
        app.button("Favoritar").tap()
        assertExists(app.button("Favorito"))
        app.button("Favorito").tap()
        assertExists(app.button("Favoritar"))
        goBack(in: app)

        app.button("Meu diário").tap()

        assertExists(app.text("Nada por aqui ainda"))
        assertExists(app.button("Tudo, 0"))
    }

    @MainActor
    func testAboutShowsTheRequiredTMDBCredit() throws {
        let app = launchApp()
        assertExists(app.movie("Aftersun"))
        app.button("Meu diário").tap()

        app.button("Sobre e créditos").tap()

        assertExists(app.text("Sobre"))
        assertExists(app.element(containing: "This product uses the TMDB API but is not endorsed or certified by TMDB."))
    }
}
