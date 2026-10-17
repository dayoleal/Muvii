//
//  FiltersView.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// A sheet that lets the user narrow the catalog by order, release period, genres and original language.
///
/// Changes are kept in a local draft and only reach the list when the user taps "Aplicar filtros".
struct FiltersView: View {
    @Binding var filters: SearchFilters
    let genres: [Genre]
    let onApply: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var draft = SearchFilters()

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
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Filtros")
                            .font(Theme.marquee(56))
                            .accessibilityAddTraits(.isHeader)
                        Squiggle()
                            .stroke(Theme.mustard, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                            .frame(width: 110, height: 12)
                            .accessibilityHidden(true)
                    }
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        CircleIcon(systemName: "xmark")
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Fechar sem aplicar")
                }

                FilterSection(title: "Ordenar por") {
                    PillFlow(items: SortOption.allCases.map { ($0.rawValue, $0.displayName) },
                             isSelected: { $0 == draft.sortBy.rawValue }) { raw in
                        if let option = SortOption(rawValue: raw) { draft.sortBy = option }
                    }
                }

                FilterSection(title: "Lançamento") {
                    YearSlider(filters: $draft)
                }

                if !genres.isEmpty {
                    FilterSection(title: "Gêneros") {
                        GenrePicker(filters: $draft, genres: genres)
                    }
                }

                FilterSection(title: "Idioma original") {
                    PillFlow(items: languages.map { ($0.code, $0.name) },
                             isSelected: { $0 == draft.originalLanguage }) { code in
                        draft.originalLanguage = code
                    }
                }
            }
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.margin)
            .padding(.top, 24)
            .padding(.bottom, 24)
        }
        .background(PaperBackground())
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 10) {
                Button("Limpar") {
                    draft = SearchFilters()
                }
                .buttonStyle(CapsuleButtonStyle(prominent: false))

                Button {
                    filters = draft
                    onApply()
                    dismiss()
                } label: {
                    Text("Aplicar filtros")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(CapsuleButtonStyle(prominent: true))
            }
            .padding(.horizontal, Theme.margin)
            .padding(.vertical, 12)
            .background(Theme.paper.opacity(0.95))
        }
        .presentationDragIndicator(.visible)
        .onAppear { draft = filters }
    }
}

/// A titled block of the filters sheet.
private struct FilterSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionTitle(text: title)
            content
        }
    }
}

/// Selectable pills that wrap onto several lines.
struct PillFlow: View {
    let items: [(id: String, title: String)]
    let isSelected: (String) -> Bool
    let onSelect: (String) -> Void

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(items, id: \.id) { item in
                let selected = isSelected(item.id)
                Button {
                    onSelect(item.id)
                } label: {
                    Text(item.title)
                        .font(.subheadline.weight(selected ? .semibold : .regular))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .foregroundStyle(selected ? Theme.onInk : Theme.ink)
                        .background {
                            if selected {
                                Capsule().fill(Theme.ink)
                            } else {
                                Capsule().fill(Theme.card).overlay(Capsule().strokeBorder(Theme.ink, lineWidth: Theme.stroke))
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }
}

/// Places its subviews left to right, wrapping onto a new line when the row is full.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(subviews: subviews, width: proposal.width ?? .infinity)
        let height = rows.map(\.height).reduce(0, +) + spacing * CGFloat(max(rows.count - 1, 0))
        let width = rows.map(\.width).max() ?? 0
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in arrange(subviews: subviews, width: bounds.width) {
            var x = bounds.minX
            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += row.height + spacing
        }
    }

    private struct Row {
        var indices: [Int] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func arrange(subviews: Subviews, width: CGFloat) -> [Row] {
        var rows: [Row] = [Row()]
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let extra = rows[rows.count - 1].indices.isEmpty ? size.width : size.width + spacing
            if rows[rows.count - 1].width + extra > width, !rows[rows.count - 1].indices.isEmpty {
                rows.append(Row())
            }
            let isFirst = rows[rows.count - 1].indices.isEmpty
            rows[rows.count - 1].indices.append(index)
            rows[rows.count - 1].width += isFirst ? size.width : size.width + spacing
            rows[rows.count - 1].height = max(rows[rows.count - 1].height, size.height)
        }
        return rows.filter { !$0.indices.isEmpty }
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
            FiltersView(filters: $mockFilters, genres: mockGenres) {}
        }
    }

    return FiltersPreviewWrapper()
}
