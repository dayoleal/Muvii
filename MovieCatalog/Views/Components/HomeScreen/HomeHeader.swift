//
//  HomeHeader.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import SwiftUI

/// The top of the home screen: today's date, the marquee title, the search field and the category pills.
struct HomeHeader: View {
    @Bindable var viewModel: MovieListViewModel
    @Environment(LibraryStore.self) private var library

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .center) {
                HStack(spacing: 6) {
                    Text(Theme.mark)
                        .foregroundStyle(Theme.accent)
                        .accessibilityHidden(true)
                    Text(Self.today)
                        .foregroundStyle(Theme.inkMuted)
                }
                .font(.subheadline)

                Spacer()

                NavigationLink {
                    DiaryView(store: library)
                } label: {
                    CircleIcon(systemName: "book.closed")
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Meu diário")

                Button {
                    viewModel.showFilters = true
                } label: {
                    CircleIcon(systemName: "slider.horizontal.3", style: viewModel.filters.hasActiveFilters ? .filled : .outline)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(viewModel.filters.hasActiveFilters ? "Filtros, ativos" : "Filtros")
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Theme.marquee(68))
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                    .contentTransition(.opacity)
                    .animation(.easeOut(duration: 0.2), value: title)

                Squiggle()
                    .stroke(underlineColor, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    .frame(width: 150, height: 12)
                    .accessibilityHidden(true)
            }

            SearchField(text: $viewModel.searchQuery)

            if viewModel.filters.hasActiveFilters {
                ActiveFiltersBar {
                    viewModel.filters = SearchFilters()
                    viewModel.onFiltersChanged()
                } onEdit: {
                    viewModel.showFilters = true
                }
            } else {
                CategoryPicker(selection: viewModel.selectedCategory, isDimmed: isSearching) { category in
                    select(category)
                }
            }
        }
        .padding(.horizontal, Theme.margin)
        .padding(.top, 8)
    }

    /// The underline takes the color of the session's ticket stock, so the title and the tickets read as a set.
    private var underlineColor: Color {
        if isSearching || viewModel.filters.hasActiveFilters { return Theme.accent }
        return viewModel.selectedCategory.ticketStock.fill
    }

    private var isSearching: Bool {
        !viewModel.searchQuery.trimmingCharacters(in: .whitespaces).isEmpty
    }

    /// The marquee shows what the list is about right now.
    private var title: String {
        if isSearching { return "Busca" }
        if viewModel.filters.hasActiveFilters { return "Sua seleção" }
        return viewModel.selectedCategory.displayName
    }

    private func select(_ category: MovieCategory) {
        viewModel.selectedCategory = category
        if isSearching {
            // Clearing the text triggers a new fetch through `onSearchQueryChanged`.
            viewModel.searchQuery = ""
        } else {
            viewModel.onCategoryChanged()
        }
    }

    private static var today: String {
        Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(Locale(identifier: "pt_BR")))
            .capitalizedFirstLetter
    }
}

/// A capsule text field with a magnifying glass and a clear button.
struct SearchField: View {
    @Binding var text: String
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Theme.ink)

            TextField("Buscar filmes", text: $text)
                .focused($isFocused)
                .submitLabel(.search)
                .autocorrectionDisabled()
                .foregroundStyle(Theme.ink)

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Theme.inkMuted)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Limpar busca")
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(
            Capsule()
                .fill(Theme.card)
                .overlay(Capsule().strokeBorder(Theme.ink, lineWidth: Theme.stroke))
        )
        .onTapGesture { isFocused = true }
    }
}

/// Categories as plain words, each with a swatch of its ticket stock. The selected one is circled by hand.
struct CategoryPicker: View {
    let selection: MovieCategory

    /// Dims the categories while a search is active, since the search ignores the category.
    var isDimmed = false

    let onSelect: (MovieCategory) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 26) {
                ForEach(MovieCategory.allCases) { category in
                    let isSelected = category == selection && !isDimmed
                    Button {
                        onSelect(category)
                    } label: {
                        HStack(spacing: 7) {
                            // A swatch of the session's ticket stock: the categories double as a color legend.
                            Circle()
                                .fill(category.ticketStock.fill)
                                .overlay(Circle().strokeBorder(Theme.ink, lineWidth: 1))
                                .frame(width: 11, height: 11)
                                .accessibilityHidden(true)
                            Text(category.displayName)
                                .font(.subheadline.weight(isSelected ? .semibold : .regular))
                                .foregroundStyle(isSelected ? Theme.ink : Theme.inkMuted)
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 4)
                            .background {
                                if isSelected {
                                    HandDrawnCircle()
                                        .transition(.opacity.combined(with: .scale(scale: 0.8)))
                                }
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .padding(.horizontal, Theme.margin + 8)
            .padding(.vertical, 12)
        }
        // The hand-drawn circle is drawn outside the label; without this the scroll view would cut it.
        .scrollClipDisabled()
        .padding(.horizontal, -Theme.margin)
        .opacity(isDimmed ? 0.5 : 1)
        .animation(.easeOut(duration: 0.2), value: selection)
    }
}

/// Replaces the category pills while filters are applied.
struct ActiveFiltersBar: View {
    let onClear: () -> Void
    let onEdit: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button("Editar filtros", action: onEdit)
                .buttonStyle(CapsuleButtonStyle(prominent: true))
            Button("Limpar", action: onClear)
                .buttonStyle(CapsuleButtonStyle(prominent: false))
        }
        .font(.subheadline)
    }
}

extension String {
    /// The string with only its first character uppercased.
    var capitalizedFirstLetter: String {
        self.prefix(1).uppercased() + self.dropFirst()
    }
}

#Preview {
    NavigationStack {
        HomeHeader(viewModel: MovieListViewModel())
            .background(Theme.paper)
    }
    .environment(LibraryStore.preview)
}
