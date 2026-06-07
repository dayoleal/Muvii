//
//  FiltersView.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// A form view that allows the user to customize their movie search
///
/// `FiltersView` provides inputs for sorting options, release year ranges, genres and
/// original languages
struct FiltersView: View {
    @Binding var filters: SearchFilters
    let genres: [Genre]
    let onApply: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    private let languages: [(code: String, name: String)] = [
        ("", "Todos"),
        ("en", "Inglês"),
        ("pt", "Português"),
        ("es", "Espanhol"),
        ("fr", "Francês"),
        ("de", "Alemão"),
        ("it", "Italiano"),
        ("ja", "Japonês"),
        ("ko", "Coreano"),
        ("zh", "Chinês")
    ]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Ordenar por") {
                    Picker("Ordenação", selection: $filters.sortBy) {
                        ForEach(SortOption.allCases, id: \.self) { option in
                            Text(option.displayName).tag(option)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Section {
                    YearSlider(filters: $filters)
                } header: {
                    Text("Período de Lançamento")
                }
                
                if !genres.isEmpty {
                    Section {
                        GenrePicker(filters: $filters, genres: genres)
                    } header: {
                        Text("Gêneros")
                    }
                }
                
                Section("Idioma Original") {
                    Picker("Idioma", selection: $filters.originalLanguage) {
                        ForEach(languages, id: \.code) { lang in
                            Text(lang.name).tag(lang.code)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Section {
                    Button(role: .destructive) {
                        filters = SearchFilters()
                    } label: {
                        Text("Limpar todos os filtros")
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .navigationTitle("Filtros")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Aplicar") {
                        onApply()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}


#Preview {
    struct FiltersPreviewWrapper: View {
        @State private var mockFilters = SearchFilters()
        
        let mockGenres = [
            Genre(id: 28, name: "Ação"),
            Genre(id: 12, name: "Aventura"),
            Genre(id: 16, name: "Animação"),
            Genre(id: 35, name: "Comédia"),
            Genre(id: 80, name: "Crime"),
            Genre(id: 99, name: "Documentário"),
            Genre(id: 18, name: "Drama"),
            Genre(id: 10751, name: "Família"),
            Genre(id: 14, name: "Fantasia"),
            Genre(id: 36, name: "História"),
            Genre(id: 27, name: "Terror")
        ]
        
        var body: some View {
            FiltersView(
                filters: $mockFilters,
                genres: mockGenres,
                onApply: {
                    print("Botão Aplicar pressionado! Filtros: \(mockFilters)")
                }
            )
        }
    }
    
    return FiltersPreviewWrapper()
}
