//
//  AboutView.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 24/10/26.
//

import SwiftUI

/// "Sobre": what the app is and the credits owed to The Movie Database (TMDB).
///
/// The notice below is the exact wording TMDB requires for every app that uses its API, and it must live in an
/// "About" or "Credits" section. The logo is TMDB's approved "primary short" logo, unmodified, and is kept smaller
/// than the app's own mark so it does not read as an endorsement.
struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    /// TMDB's required attribution notice. Do not translate or reword it.
    static let tmdbNotice = "This product uses the TMDB API but is not endorsed or certified by TMDB."

    private static let tmdbURL = URL(string: "https://www.themoviedb.org")

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    header
                    aboutSection
                    creditsSection
                }
                .padding(.horizontal, Theme.margin)
                .padding(.top, 8)
                .padding(.bottom, 40)
            }
            .background(PaperBackground())
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fechar") { dismiss() }
                        .foregroundStyle(Theme.ink)
                }
            }
        }
        .tint(Theme.ink)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Sobre")
                .font(Theme.marquee(64))
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Squiggle()
                .stroke(Theme.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                .frame(width: 120, height: 12)
                .accessibilityHidden(true)
        }
    }

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("\(Theme.mark) Muvi")
                .font(Theme.marquee(30))
                .foregroundStyle(Theme.ink)

            Text("Descubra filmes, guarde o que você assistiu e escreva suas próprias reviews no seu diário.")
                .font(Theme.reading)
                .foregroundStyle(Theme.ink)

            Text("Versão \(Self.version)")
                .font(Theme.printed(12))
                .foregroundStyle(Theme.inkMuted)

            Text("Feito por Dayô Araújo.")
                .font(.subheadline)
                .foregroundStyle(Theme.inkMuted)
        }
    }

    private var creditsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Créditos")
                .font(Theme.marquee(30))
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)

            Image("TMDBLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 150)
                .accessibilityLabel("The Movie Database (TMDB)")

            Text(Self.tmdbNotice)
                .font(Theme.reading)
                .foregroundStyle(Theme.ink)

            Text("Todas as informações e imagens de filmes, elenco e equipe vêm do TMDB.")
                .font(.subheadline)
                .foregroundStyle(Theme.inkMuted)

            if let url = Self.tmdbURL {
                Link(destination: url) {
                    Text("themoviedb.org")
                }
                .buttonStyle(CapsuleButtonStyle(prominent: false))
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Theme.ticketRadius)
                .fill(Theme.card)
                .overlay(RoundedRectangle(cornerRadius: Theme.ticketRadius).strokeBorder(Theme.ink, lineWidth: Theme.stroke))
        )
    }

    private static var version: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}

#Preview {
    AboutView()
}
