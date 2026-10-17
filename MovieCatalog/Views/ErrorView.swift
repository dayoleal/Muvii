//
//  ErrorView.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// Shown when a network or decoding error prevents the content from loading: a pink ticket stamped "cancelada".
struct ErrorView: View {
    let message: String
    let onRetry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Sessão interrompida")
                    .font(Theme.marquee(38))
                Text(message)
                    .font(.subheadline)
                    .opacity(0.75)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(22)
            .padding(.trailing, 60)
            .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)

            PerforationLine(color: Theme.stockInk)
                .padding(.horizontal, 22)

            Button(action: onRetry) {
                Label("Tentar de novo", systemImage: "arrow.clockwise")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(22)
            }
            .buttonStyle(.plain)
        }
        .foregroundStyle(Theme.stockInk)
        .background(
            GeometryReader { proxy in
                TicketBackground(
                    notchPosition: min(1, 150 / max(proxy.size.height, 1)),
                    fill: TicketStock.pinkQuartz.fill,
                    outline: TicketStock.pinkQuartz.outline
                )
            }
        )
        .overlay(alignment: .topTrailing) {
            WordStamp(text: "CANCELADA", angle: 14, color: Theme.tealStock)
                .offset(x: -10, y: 18)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.margin)
    }
}

#Preview {
    ErrorView(message: "Erro de rede: A conexão com a Internet parece estar offline.") {}
        .background(PaperBackground())
}
