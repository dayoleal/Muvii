//
//  MovieDetailsUITests.swift
//  MovieCatalogUITests
//
//  Created by Dayô Araújo on 17/10/26.
//

import XCTest

/// The movie details screen: information, favorite/watched marks and the review editor.
final class MovieDetailsUITests: UITestCase {

    @MainActor
    func testDetailsShowTheDirectorAndTheCast() throws {
        let app = launchApp()

        openMovie("Aftersun", in: app)

        assertExists(app.element(containing: "Charlotte Wells"), "(director)")
        assertExists(app.element(containing: "Paul Mescal"), "(cast)")
        XCTAssertTrue(app.button("Escrever review").exists)
    }

    @MainActor
    func testGoingBackReturnsToTheList() throws {
        let app = launchApp()
        openMovie("Past Lives", in: app)

        goBack(in: app)

        assertExists(app.movie("Past Lives"))
        assertExists(app.movie("Aftersun"))
    }

    @MainActor
    func testFavoritingAndUnfavoriting() throws {
        let app = launchApp()
        openMovie("Aftersun", in: app)

        app.button("Favoritar").tap()
        assertExists(app.button("Favorito"))
        XCTAssertTrue(app.button("Favorito").isSelected)

        app.button("Favorito").tap()
        assertExists(app.button("Favoritar"))
        XCTAssertFalse(app.button("Favorito").exists)
    }

    @MainActor
    func testMarkingAsWatchedAndUndoing() throws {
        let app = launchApp()
        openMovie("Aftersun", in: app)

        app.button("Assisti").tap()
        assertExists(app.button("Assistido"))
        XCTAssertTrue(app.button("Assistido").isSelected)

        app.button("Assistido").tap()
        assertExists(app.button("Assisti"))
    }

    @MainActor
    func testMarksSurviveLeavingAndReopeningTheMovie() throws {
        let app = launchApp()
        openMovie("Aftersun", in: app)
        app.button("Favoritar").tap()
        assertExists(app.button("Favorito"))

        goBack(in: app)
        openMovie("Aftersun", in: app)

        assertExists(app.button("Favorito"))
    }

    @MainActor
    func testClosingTheEditorWithoutSavingKeepsTheMovieWithoutReview() throws {
        let app = launchApp()
        openMovie("Aftersun", in: app)

        app.button("Escrever review").tap()
        let close = app.button("Fechar sem salvar")
        assertExists(close)
        close.tap()

        assertGone(close)
        assertExists(app.button("Escrever review"))
        XCTAssertFalse(app.button("Editar review").exists)
    }

    @MainActor
    func testWritingAReviewShowsItOnTheMovieAndMarksItAsWatched() throws {
        let app = launchApp()
        openMovie("Aftersun", in: app)

        writeReview("Lindo e triste.", in: app)

        assertExists(app.element(containing: "Lindo e triste."))
        assertExists(app.text("Sua review"))
        assertExists(app.button("Assistido"), "Reviewing also marks the movie as watched")
        XCTAssertFalse(app.button("Escrever review").exists)
    }

    @MainActor
    func testEditingAReview() throws {
        let app = launchApp()
        openMovie("Aftersun", in: app)
        writeReview("Primeira impressão.", in: app)

        app.button("Editar review").tap()
        assertExists(app.button("Salvar alterações"))
        XCTAssertTrue(app.button("Apagar").exists)

        let editor = app.textViews.matching(NSPredicate(format: "label == %@", "Texto da review")).firstMatch
        assertExists(editor)
        editor.tap()
        editor.typeText(" Revi e mudei de ideia.")
        app.button("Salvar alterações").tap()

        assertExists(app.element(containing: "Revi e mudei de ideia."))
    }

    @MainActor
    func testDeletingAReviewKeepsTheWatchedMark() throws {
        let app = launchApp()
        openMovie("Aftersun", in: app)
        writeReview("Para apagar.", in: app)

        app.button("Editar review").tap()
        let delete = app.button("Apagar")
        assertExists(delete)
        delete.tap()
        let confirm = app.button("Apagar review")
        assertExists(confirm, "(confirmation)")
        confirm.tap()

        assertExists(app.button("Escrever review"))
        assertGone(app.button("Editar review"))
        XCTAssertTrue(app.button("Assistido").exists, "The movie stays watched")
    }
}
