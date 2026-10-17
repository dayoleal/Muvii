//
//  LoadingView.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import SwiftUI

/// Shown while movies or details are loading: the ✶ mark turning slowly, like a reel.
struct LoadingView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isTurning = false

    var body: some View {
        VStack(spacing: 16) {
            Text(Theme.mark)
                .font(.system(size: 64))
                .foregroundStyle(Theme.accent)
                .rotationEffect(.degrees(isTurning ? 360 : 0))
                .accessibilityHidden(true)

            Text("Carregando filmes")
                .font(Theme.marquee(30))
                .foregroundStyle(Theme.ink)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
                isTurning = true
            }
        }
    }
}

#Preview {
    LoadingView()
        .frame(height: 420)
        .background(PaperBackground())
}
