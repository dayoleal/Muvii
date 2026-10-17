//
//  LibraryActions.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import SwiftUI

/// The diary section of the movie details screen: favorite and watched toggles, plus the user's review.
struct LibraryActions: View {
    @Bindable var viewModel: MovieLibraryViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 10) {
                ToggleCapsule(
                    title: viewModel.isFavorite ? "Favorito" : "Favoritar",
                    systemImage: viewModel.isFavorite ? "heart.fill" : "heart",
                    isOn: viewModel.isFavorite,
                    action: viewModel.toggleFavorite
                )
                ToggleCapsule(
                    title: viewModel.isWatched ? "Assistido" : "Assisti",
                    systemImage: viewModel.isWatched ? "eye.fill" : "eye",
                    isOn: viewModel.isWatched,
                    action: viewModel.toggleWatched
                )
            }

            if viewModel.hasReview {
                ReviewCard(viewModel: viewModel)
            } else {
                Button(action: viewModel.startReview) {
                    Label("Escrever review", systemImage: "pencil.line")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(CapsuleButtonStyle(prominent: false))
            }
        }
        .padding(.horizontal, Theme.margin)
        .sheet(isPresented: $viewModel.isEditingReview) {
            ReviewEditorView(viewModel: viewModel.makeReviewEditor())
        }
    }
}

/// A capsule that is outlined when off and filled with ink when on.
struct ToggleCapsule: View {
    let title: String
    let systemImage: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.subheadline.weight(.semibold))
                .contentTransition(.symbolEffect(.replace))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .foregroundStyle(isOn ? Theme.onInk : Theme.ink)
                .background {
                    if isOn {
                        Capsule().fill(Theme.ink)
                    } else {
                        Capsule().fill(Theme.card).overlay(Capsule().strokeBorder(Theme.ink, lineWidth: Theme.stroke))
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .sensoryFeedback(.impact(weight: .light), trigger: isOn)
        .animation(.easeOut(duration: 0.15), value: isOn)
    }
}

/// The user's review, printed on a paper ticket: rating and date above the perforation, the text below.
struct ReviewCard: View {
    var viewModel: MovieLibraryViewModel

    private static let topHeight: CGFloat = 78

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Sua review")
                        .font(Theme.marquee(24))
                        .foregroundStyle(Theme.ink)
                    MarkRatingLabel(rating: viewModel.reviewRating, size: 18)
                }
                Spacer()
                Button(action: viewModel.startReview) {
                    CircleIcon(systemName: "pencil", size: 40)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Editar review")
            }
            .padding(.horizontal, 18)
            .frame(height: Self.topHeight)

            PerforationLine()
                .padding(.horizontal, 18)

            VStack(alignment: .leading, spacing: 10) {
                if !viewModel.reviewText.isEmpty {
                    Text(viewModel.reviewText)
                        .font(Theme.reading)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let date = viewModel.reviewDate {
                    Text(date)
                        .font(Theme.printed(12, weight: .semibold))
                        .foregroundStyle(Theme.inkMuted)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(GeometryReader { proxy in
            TicketBackground(notchPosition: min(1, Self.topHeight / max(proxy.size.height, 1)))
        })
        .overlay(alignment: .topTrailing) {
            if viewModel.isWatched {
                WordStamp(text: "VISTO", angle: 10)
                    .offset(x: -64, y: 22)
                    .accessibilityHidden(true)
            }
        }
    }
}

#Preview {
    let movie = Movie(
        id: 693134, title: "Duna: Parte Dois", originalTitle: "Dune: Part Two",
        overview: "Paul Atreides se une a Chani e aos Fremen.", posterPath: nil, backdropPath: nil,
        releaseDate: "2024-02-27", voteAverage: 8.3, voteCount: 2500, popularity: 150,
        genreIds: [878, 12], adult: false, video: false, originalLanguage: "en"
    )
    LibraryActions(viewModel: MovieLibraryViewModel(movie: movie, store: .preview))
        .padding(.vertical)
        .background(PaperBackground())
}
