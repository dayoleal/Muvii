//
//  MovieCatalogUITests.swift
//  MovieCatalogUITests
//
//  Created by Dayô Araújo on 07/06/26.
//

import XCTest

/// The home screen: sessions, search, filters and the error state.
final class MovieCatalogUITests: UITestCase {

    @MainActor
    func testHomeOpensOnTheIndieSession() throws {
        let app = launchApp()

        assertExists(app.movie("Aftersun"))
        assertExists(app.movie("Past Lives"))
        XCTAssertFalse(app.movie("Tokyo Story").exists, "Classics belong to another session")
        XCTAssertFalse(app.movie("Dune: Part Two").exists, "Blockbusters are not on the first session")
        XCTAssertTrue(app.button("Indie").isSelected)
        XCTAssertFalse(app.button("Clássicos").isSelected)
    }

    @MainActor
    func testEverySessionShowsItsOwnFilms() throws {
        let app = launchApp()
        assertExists(app.movie("Aftersun"))

        app.button("Clássicos").tap()
        assertExists(app.movie("Tokyo Story"))
        assertExists(app.movie("Stalker"))
        assertGone(app.movie("Aftersun"))
        XCTAssertTrue(app.button("Clássicos").isSelected)
        XCTAssertFalse(app.button("Indie").isSelected)

        app.button("Em Cartaz").tap()
        assertExists(app.movie("Poor Things"))
        assertGone(app.movie("Tokyo Story"))

        app.button("Populares").tap()
        assertExists(app.movie("Dune: Part Two"))
        assertGone(app.movie("Poor Things"))

        app.button("Indie").tap()
        assertExists(app.movie("Past Lives"))
    }

    @MainActor
    func testSearchReplacesTheListAndCanBeCleared() throws {
        let app = launchApp()
        assertExists(app.movie("Past Lives"))

        let field = app.textFields["Buscar filmes"]
        assertExists(field)
        field.tap()
        field.typeText("tokyo")

        // Search ignores the session, so a classic shows up from the Indie session.
        assertExists(app.movie("Tokyo Story"))
        assertGone(app.movie("Past Lives"))
        assertExists(app.text("Busca"))

        app.button("Limpar busca").tap()
        assertExists(app.movie("Past Lives"))
        assertGone(app.movie("Tokyo Story"))
    }

    @MainActor
    func testSearchWithoutResultsShowsTheEmptyState() throws {
        let app = launchApp()
        let field = app.textFields["Buscar filmes"]
        assertExists(field)

        field.tap()
        field.typeText("zzzzzz")

        assertExists(app.element(containing: "Nenhum filme nesta sessão"))
        assertGone(app.movie("Aftersun"))
    }

    @MainActor
    func testFiltersSheetOpensAndClosesWithoutChangingTheList() throws {
        let app = launchApp()
        assertExists(app.movie("Aftersun"))

        app.button("Filtros").tap()
        let close = app.button("Fechar sem aplicar")
        assertExists(close)

        close.tap()
        assertGone(close)
        assertExists(app.movie("Aftersun"))
        XCTAssertFalse(app.button("Filtros, ativos").exists)
    }

    @MainActor
    func testNetworkFailureShowsTheErrorAndKeepsAnOptionToTryAgain() throws {
        let app = launchApp(arguments: ["UI_TESTING_NETWORK_FAILURE"])

        assertExists(app.text("Sessão interrompida"))
        let retry = app.button("Tentar de novo")
        assertExists(retry)

        retry.tap()
        assertExists(app.text("Sessão interrompida"), "The error stays while the network is down")
        XCTAssertFalse(app.movie("Aftersun").exists)
    }
}
