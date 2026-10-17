//
//  EmptyView.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// Shown when a search or filter returns no movies.
struct EmptyView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Stamp(size: 84, angle: -8) {
                Text("?")
                    .font(Theme.marquee(40))
            }
            .accessibilityHidden(true)

            Text("Nenhum filme nesta sessão")
                .font(Theme.marquee(40))
                .foregroundStyle(Theme.ink)

            Text("Tente outro título ou afrouxe os filtros.")
                .font(Theme.reading)
                .foregroundStyle(Theme.inkMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Theme.margin)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    EmptyView()
        .background(PaperBackground())
}
