//
//  UITestCase.swift
//  MovieCatalogUITests
//
//  Created by Dayô Araújo on 17/10/26.
//

import XCTest

/// Shared setup and helpers for the UI tests.
///
/// The app is launched with `UI_TESTING`: the diary lives in memory and the network is answered by the fixtures
/// in `UITestingSupport` (Indie: Aftersun and Past Lives; Clássicos: Tokyo Story and Stalker; Em Cartaz:
/// Poor Things; Populares: Dune: Part Two). Nothing here needs a TMDb token or an internet connection.
class UITestCase: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// Launches the app with the fixtures.
    ///
    /// - Parameter arguments: Extra launch arguments, such as `UI_TESTING_NETWORK_FAILURE`.
    @MainActor
    func launchApp(arguments: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["UI_TESTING"] + arguments
        app.launch()
        return app
    }

    // MARK: - Waiting

    @MainActor
    func assertExists(
        _ element: XCUIElement,
        _ message: @autoclosure () -> String = "",
        timeout: TimeInterval = 10,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertTrue(
            element.waitForExistence(timeout: timeout),
            "Expected to find \(element) \(message())",
            file: file,
            line: line
        )
    }

    @MainActor
    func assertGone(
        _ element: XCUIElement,
        _ message: @autoclosure () -> String = "",
        timeout: TimeInterval = 10,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let gone = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: element)
        XCTAssertEqual(
            XCTWaiter().wait(for: [gone], timeout: timeout),
            .completed,
            "Expected \(element) to disappear \(message())",
            file: file,
            line: line
        )
    }

    // MARK: - Flows

    /// Taps the back button of the navigation bar.
    @MainActor
    func goBack(in app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        let back = app.navigationBars.buttons.element(boundBy: 0)
        assertExists(back, "(back button)", file: file, line: line)
        back.tap()
    }

    /// Opens a movie from the home list and waits for its details to load.
    @MainActor
    func openMovie(_ title: String, in app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        let row = app.movie(title)
        assertExists(row, "(\(title) on the home screen)", file: file, line: line)
        row.tap()
        assertExists(app.button("Favoritar"), "(the details of \(title))", file: file, line: line)
    }

    /// From the movie details: opens the editor, rates with the 4th mark, types the text and saves.
    @MainActor
    func writeReview(_ text: String, in app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        app.button("Escrever review").tap()

        let save = app.button("Salvar review")
        assertExists(save, "(review editor)", file: file, line: line)
        XCTAssertFalse(save.isEnabled, "A review needs a rating before it can be saved", file: file, line: line)

        // The marks are drawn inside one accessibility element, so the 4th is tapped by position.
        let rating = app.ratingMarks
        assertExists(rating, "(rating marks)", file: file, line: line)
        rating.coordinate(withNormalizedOffset: CGVector(dx: 0.71, dy: 0.5)).tap()
        XCTAssertEqual(rating.value as? String, "4 de 5", file: file, line: line)
        XCTAssertTrue(save.isEnabled, file: file, line: line)

        let editor = app.textViews.matching(NSPredicate(format: "label == %@", "Texto da review")).firstMatch
        assertExists(editor, "(review text)", file: file, line: line)
        editor.tap()
        editor.typeText(text)

        save.tap()
        assertExists(app.button("Editar review"), "(saved review card)", file: file, line: line)
    }
}

extension XCUIApplication {

    /// A button by its accessibility label.
    @MainActor
    func button(_ label: String) -> XCUIElement {
        buttons.matching(NSPredicate(format: "label == %@", label)).firstMatch
    }

    /// The 1-to-5 marks of the review editor. The "Nota" section title has the same label, so the value tells them apart.
    @MainActor
    var ratingMarks: XCUIElement {
        descendants(matching: .any)
            .matching(NSPredicate(format: "label == %@ AND (value == %@ OR value ENDSWITH %@)", "Nota", "sem nota", "de 5"))
            .firstMatch
    }

    /// A static text by its label.
    @MainActor
    func text(_ label: String) -> XCUIElement {
        staticTexts.matching(NSPredicate(format: "label == %@", label)).firstMatch
    }

    /// Any element by its accessibility label.
    @MainActor
    func element(labeled label: String) -> XCUIElement {
        descendants(matching: .any).matching(NSPredicate(format: "label == %@", label)).firstMatch
    }

    /// Any element whose label or value contains the text.
    @MainActor
    func element(containing text: String) -> XCUIElement {
        descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS[c] %@ OR value CONTAINS[c] %@", text, text))
            .firstMatch
    }

    /// A movie ticket on the home screen. Its label starts with the title ("Aftersun, 2022, Drama, nota 7.7 de 10").
    @MainActor
    func movie(_ title: String) -> XCUIElement {
        descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@", "\(title),"))
            .firstMatch
    }
}
