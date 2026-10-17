//
//  LibraryTests.swift
//  MovieCatalogTests
//
//  Created by Dayô Araújo on 17/10/26.
//

import Foundation
import Testing
@testable import MovieCatalog

@MainActor
private func makeMovie(id: Int = 1, title: String = "Duna", genres: [Int] = [878]) -> Movie {
    Movie(
        id: id,
        title: title,
        originalTitle: title,
        overview: "Sinopse",
        posterPath: "/poster.jpg",
        backdropPath: nil,
        releaseDate: "2024-02-27",
        voteAverage: 8.3,
        voteCount: 100,
        popularity: 10,
        genreIds: genres,
        adult: false,
        video: false,
        originalLanguage: "en"
    )
}

@MainActor
@Suite("LibraryStore")
struct LibraryStoreTests {

    @Test func startsEmpty() {
        #expect(LibraryStore.inMemory().entries.isEmpty)
    }

    @Test func favoritingCreatesAnEntryAndUnfavoritingRemovesIt() {
        let store = LibraryStore.inMemory()
        let movie = makeMovie()

        store.toggleFavorite(movie)
        #expect(store.entry(for: movie.id)?.isFavorite == true)
        #expect(store.entries.count == 1)

        store.toggleFavorite(movie)
        #expect(store.entry(for: movie.id) == nil, "An entry with no marks is removed")
    }

    @Test func watchedKeepsTheDate() {
        let store = LibraryStore.inMemory()
        let movie = makeMovie()

        store.toggleWatched(movie)

        let entry = store.entry(for: movie.id)
        #expect(entry?.isWatched == true)
        #expect(entry?.watchedAt != nil)
    }

    @Test func marksAreIndependent() {
        let store = LibraryStore.inMemory()
        let movie = makeMovie()

        store.toggleFavorite(movie)
        store.toggleWatched(movie)
        store.toggleFavorite(movie)

        let entry = store.entry(for: movie.id)
        #expect(entry?.isFavorite == false)
        #expect(entry?.isWatched == true)
    }

    @Test func savingAReviewClampsTheRatingTrimsTheTextAndMarksAsWatched() {
        let store = LibraryStore.inMemory()
        let movie = makeMovie()

        store.saveReview(for: movie, rating: 9, text: "  Lindo.  \n")

        let entry = store.entry(for: movie.id)
        #expect(entry?.reviewRating == 5)
        #expect(entry?.reviewText == "Lindo.")
        #expect(entry?.isWatched == true)
        #expect(entry?.reviewedAt != nil)
    }

    @Test func deletingTheReviewKeepsTheOtherMarks() {
        let store = LibraryStore.inMemory()
        let movie = makeMovie()
        store.toggleFavorite(movie)
        store.saveReview(for: movie, rating: 4, text: "Bom")

        store.deleteReview(for: movie.id)

        let entry = store.entry(for: movie.id)
        #expect(entry?.hasReview == false)
        #expect(entry?.reviewText == "")
        #expect(entry?.isFavorite == true)
        #expect(entry?.isWatched == true)
    }

    @Test func thereIsOneEntryPerMovie() {
        let store = LibraryStore.inMemory()
        let movie = makeMovie()

        store.toggleFavorite(movie)
        store.toggleWatched(movie)
        store.saveReview(for: movie, rating: 3, text: "")

        #expect(store.entries.count == 1)
    }

    @Test func mostRecentlyChangedComesFirst() {
        let store = LibraryStore.inMemory()
        store.toggleFavorite(makeMovie(id: 1, title: "A"))
        store.toggleFavorite(makeMovie(id: 2, title: "B"))

        store.toggleWatched(makeMovie(id: 1, title: "A"))

        #expect(store.entries.map(\.movieID) == [1, 2])
    }

    @Test func entryRebuildsTheMovie() {
        let store = LibraryStore.inMemory()
        let movie = makeMovie(id: 42, title: "Paris, Texas", genres: [18])

        store.toggleFavorite(movie)

        let rebuilt = store.entry(for: 42)?.asMovie
        #expect(rebuilt?.id == 42)
        #expect(rebuilt?.title == "Paris, Texas")
        #expect(rebuilt?.genreIds == [18])
        #expect(rebuilt?.posterPath == "/poster.jpg")
    }
}

@MainActor
@Suite("Diary view models")
struct DiaryViewModelTests {

    @Test func libraryViewModelReflectsTheStore() {
        let store = LibraryStore.inMemory()
        let viewModel = MovieLibraryViewModel(movie: makeMovie(), store: store)

        #expect(viewModel.isFavorite == false)
        viewModel.toggleFavorite()
        #expect(viewModel.isFavorite == true)
        viewModel.toggleWatched()
        #expect(viewModel.isWatched == true)
        #expect(viewModel.hasReview == false)
    }

    @Test func editorStartsFromTheExistingReview() {
        let store = LibraryStore.inMemory()
        let movie = makeMovie()
        store.saveReview(for: movie, rating: 4, text: "Muito bom")

        let editor = ReviewEditorViewModel(movie: movie, store: store)

        #expect(editor.isEditing)
        #expect(editor.rating == 4)
        #expect(editor.text == "Muito bom")
    }

    @Test func editorNeedsARatingToSave() {
        let store = LibraryStore.inMemory()
        let editor = ReviewEditorViewModel(movie: makeMovie(), store: store)

        #expect(editor.canSave == false)
        #expect(editor.save() == false)
        #expect(store.entries.isEmpty)

        editor.rating = 3
        #expect(editor.save())
        #expect(store.entries.first?.reviewRating == 3)
    }

    @Test func editorCutsLongTexts() {
        let editor = ReviewEditorViewModel(movie: makeMovie(), store: .inMemory())

        editor.updateText(String(repeating: "a", count: ReviewEditorViewModel.maxLength + 50))

        #expect(editor.text.count == ReviewEditorViewModel.maxLength)
        #expect(editor.remainingCharacters == 0)
    }

    @Test func editorDeletesTheReview() {
        let store = LibraryStore.inMemory()
        let movie = makeMovie()
        store.saveReview(for: movie, rating: 2, text: "Meh")

        ReviewEditorViewModel(movie: movie, store: store).delete()

        #expect(store.entry(for: movie.id)?.hasReview == false)
    }

    @Test func diaryFiltersAndCounts() {
        let store = LibraryStore.inMemory()
        store.toggleFavorite(makeMovie(id: 1))
        store.toggleWatched(makeMovie(id: 2))
        store.saveReview(for: makeMovie(id: 3), rating: 5, text: "")

        let diary = DiaryViewModel(store: store)

        #expect(diary.count(for: .all) == 3)
        #expect(diary.count(for: .favorites) == 1)
        #expect(diary.count(for: .watched) == 2, "Reviewing also marks as watched")
        #expect(diary.count(for: .reviewed) == 1)

        diary.filter = .favorites
        #expect(diary.items.map(\.movieID) == [1])
    }
}
