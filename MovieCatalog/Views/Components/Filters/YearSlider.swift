//
//  YearSlider.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// Two sliders that define the range of release years, with the years set in large numerals.
struct YearSlider: View {
    @Binding var filters: SearchFilters

    /// The current calendar year, used as the upper limit of the sliders.
    private let currentYear = Calendar.current.component(.year, from: Date())

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline, spacing: 24) {
                YearLabel(caption: "de", year: filters.minYear)
                YearLabel(caption: "até", year: filters.maxYear)
            }

            Slider(
                value: Binding(
                    get: { Double(filters.minYear) },
                    set: { filters.minYear = min(Int($0), filters.maxYear) }
                ),
                in: 1900...Double(currentYear),
                step: 1
            )
            .accessibilityLabel("Ano mínimo")
            .accessibilityValue(String(filters.minYear))

            Slider(
                value: Binding(
                    get: { Double(filters.maxYear) },
                    set: { filters.maxYear = max(Int($0), filters.minYear) }
                ),
                in: 1900...Double(currentYear),
                step: 1
            )
            .accessibilityLabel("Ano máximo")
            .accessibilityValue(String(filters.maxYear))
        }
        .tint(Theme.ink)
    }
}

private struct YearLabel: View {
    let caption: String
    let year: Int

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(caption)
                .font(.subheadline)
                .foregroundStyle(Theme.inkMuted)
            Text(String(year))
                .font(Theme.numeral(30))
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    struct YearPreviewWrapper: View {
        @State private var mockFilters = SearchFilters()

        var body: some View {
            YearSlider(filters: $mockFilters)
                .padding()
        }
    }

    return YearPreviewWrapper()
}
