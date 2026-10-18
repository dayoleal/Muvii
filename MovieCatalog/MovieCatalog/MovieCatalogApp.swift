//
//  MovieCatalogApp.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftData
import SwiftUI

@main
struct MovieCatalogApp: App {
    private let container: ModelContainer
    @State private var library: LibraryStore

    init() {
        let container: ModelContainer
        do {
            if LaunchArguments.isUITesting {
                let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
                container = try ModelContainer(for: SavedMovie.self, configurations: configuration)
            } else {
                container = try ModelContainer(for: SavedMovie.self)
            }
        } catch {
            fatalError("Could not open the diary database: \(error)")
        }
        self.container = container
        _library = State(initialValue: LibraryStore(container: container))
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(library)
        }
        .modelContainer(container)
    }
}
