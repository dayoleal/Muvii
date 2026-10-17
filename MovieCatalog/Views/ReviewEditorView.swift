//
//  ReviewEditorView.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import SwiftUI

/// The sheet where the user rates a movie with ✶ marks and writes what they thought of it.
struct ReviewEditorView: View {
    @State private var viewModel: ReviewEditorViewModel
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isTextFocused: Bool
    @State private var isConfirmingDelete = false

    /// Creates the editor.
    ///
    /// - Parameter viewModel: Holds the draft review and saves it.
    init(viewModel: ReviewEditorViewModel) {
        _viewModel = State(wrappedValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(viewModel.isEditing ? "Editar review" : "Sua review")
                            .font(Theme.marquee(52))
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Squiggle()
                            .stroke(Theme.mustard, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                            .frame(width: 120, height: 12)
                            .accessibilityHidden(true)
                    }
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        CircleIcon(systemName: "xmark")
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Fechar sem salvar")
                }

                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(viewModel.movie.title)
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    if !viewModel.movie.releaseYear.isEmpty {
                        Text(viewModel.movie.releaseYear)
                            .font(Theme.numeral(15))
                            .foregroundStyle(Theme.inkMuted)
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    SectionTitle(text: "Nota")
                    MarkRating(rating: $viewModel.rating)
                    Text(ratingCaption)
                        .font(.subheadline)
                        .foregroundStyle(Theme.inkMuted)
                }

                VStack(alignment: .leading, spacing: 12) {
                    SectionTitle(text: "O que você achou?")

                    TextEditor(text: Binding(get: { viewModel.text }, set: { viewModel.updateText($0) }))
                        .focused($isTextFocused)
                        .font(Theme.reading)
                        .foregroundStyle(Theme.ink)
                        .scrollContentBackground(.hidden)
                        .frame(minHeight: 180)
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Theme.card)
                                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Theme.ink, lineWidth: Theme.stroke))
                        )
                        .overlay(alignment: .topLeading) {
                            if viewModel.text.isEmpty {
                                Text("Cenas, atuações, a trilha, o que ficou na cabeça…")
                                    .font(Theme.reading)
                                    .foregroundStyle(Theme.inkMuted)
                                    .padding(.horizontal, 19)
                                    .padding(.vertical, 22)
                                    .allowsHitTesting(false)
                            }
                        }
                        .accessibilityLabel("Texto da review")

                    Text("\(viewModel.remainingCharacters) caracteres restantes")
                        .font(Theme.printed(12))
                        .foregroundStyle(Theme.inkMuted)
                }
            }
            .padding(.horizontal, Theme.margin)
            .padding(.top, 24)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(PaperBackground())
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 10) {
                if viewModel.isEditing {
                    Button("Apagar") {
                        isConfirmingDelete = true
                    }
                    .buttonStyle(CapsuleButtonStyle(prominent: false))
                }

                Button {
                    if viewModel.save() { dismiss() }
                } label: {
                    Text(viewModel.isEditing ? "Salvar alterações" : "Salvar review")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(CapsuleButtonStyle(prominent: true))
                .disabled(!viewModel.canSave)
                .opacity(viewModel.canSave ? 1 : 0.4)
            }
            .padding(.horizontal, Theme.margin)
            .padding(.vertical, 12)
            .background(Theme.paper.opacity(0.95))
        }
        .confirmationDialog("Apagar a sua review?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button("Apagar review", role: .destructive) {
                viewModel.delete()
                dismiss()
            }
        } message: {
            Text("A nota e o texto serão removidos. O filme continua marcado como assistido.")
        }
        .presentationDragIndicator(.visible)
    }

    private var ratingCaption: String {
        switch viewModel.rating {
        case 1: return "Não gostei"
        case 2: return "Tem seus momentos"
        case 3: return "Gostei"
        case 4: return "Gostei muito"
        case 5: return "Virou favorito da vida"
        default: return "Toque nas marcas para dar a sua nota"
        }
    }
}

#Preview {
    let movie = Movie(
        id: 693134, title: "Duna: Parte Dois", originalTitle: "Dune: Part Two",
        overview: "", posterPath: nil, backdropPath: nil,
        releaseDate: "2024-02-27", voteAverage: 8.3, voteCount: 2500, popularity: 150,
        genreIds: [878], adult: false, video: false, originalLanguage: "en"
    )
    ReviewEditorView(viewModel: ReviewEditorViewModel(movie: movie, store: .preview))
}
