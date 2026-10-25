//
//  DiaryView.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import SwiftUI

/// "Meu diário": every movie the user favorited, watched or reviewed, filterable by each of those marks.
struct DiaryView: View {
    @State private var viewModel: DiaryViewModel
    @State private var showAbout = false

    /// Creates the screen.
    ///
    /// - Parameter store: The user's diary.
    init(store: LibraryStore) {
        _viewModel = State(wrappedValue: DiaryViewModel(store: store))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Meu diário")
                        .font(Theme.marquee(64))
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Squiggle()
                        .stroke(Theme.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                        .frame(width: 140, height: 12)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, Theme.margin)

                filterBar

                if viewModel.items.isEmpty {
                    emptyState
                } else {
                    LazyVStack(spacing: 20) {
                        ForEach(Array(viewModel.items.enumerated()), id: \.element.movieID) { index, entry in
                            NavigationLink {
                                MovieDetailsView(movie: entry.asMovie)
                            } label: {
                                DiaryRow(entry: entry)
                            }
                            .buttonStyle(TicketPressStyle())
                            .rotationEffect(.degrees(index.isMultiple(of: 2) ? -0.5 : 0.5))
                        }
                    }
                    .padding(.horizontal, Theme.margin)
                    .padding(.bottom, 32)
                }
            }
            .padding(.top, 8)
        }
        .background(PaperBackground())
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAbout = true
                } label: {
                    Image(systemName: "info.circle")
                        .foregroundStyle(Theme.ink)
                }
                .accessibilityLabel("Sobre e créditos")
            }
        }
        .sheet(isPresented: $showAbout) {
            AboutView()
        }
        .alert("Ops!", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    /// Filters as plain words with their counts; the selected one is circled by hand.
    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 26) {
                ForEach(DiaryFilter.allCases) { filter in
                    let isSelected = filter == viewModel.filter
                    Button {
                        viewModel.filter = filter
                    } label: {
                        HStack(alignment: .firstTextBaseline, spacing: 5) {
                            Text(filter.title)
                                .font(.subheadline.weight(isSelected ? .semibold : .regular))
                            Text(String(viewModel.count(for: filter)))
                                .font(Theme.printed(11, weight: .semibold))
                        }
                        .foregroundStyle(isSelected ? Theme.ink : Theme.inkMuted)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 4)
                        .background {
                            if isSelected {
                                HandDrawnCircle()
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(filter.title), \(viewModel.count(for: filter))")
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .padding(.horizontal, Theme.margin + 8)
            .padding(.vertical, 12)
        }
        .scrollClipDisabled()
        .animation(.easeOut(duration: 0.2), value: viewModel.filter)
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 14) {
            Stamp(size: 84, angle: -8) {
                Text(Theme.mark)
                    .font(.system(size: 34))
            }
            .accessibilityHidden(true)

            Text("Nada por aqui ainda")
                .font(Theme.marquee(38))
                .foregroundStyle(Theme.ink)

            Text(viewModel.filter.emptyMessage)
                .font(Theme.reading)
                .foregroundStyle(Theme.inkMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Theme.margin)
        .padding(.top, 12)
    }
}

#Preview {
    NavigationStack {
        DiaryView(store: .preview)
    }
    .environment(LibraryStore.preview)
}
