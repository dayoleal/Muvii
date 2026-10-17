//
//  CircleIcon.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import SwiftUI

/// An SF Symbol inside a circle: the shape of every icon action in the app.
struct CircleIcon: View {

    /// How the circle is painted.
    enum Style {
        /// An ink outline.
        case outline
        /// A solid ink disc with a paper symbol. Used for active states.
        case filled
    }

    let systemName: String
    var style: Style = .outline
    var size: CGFloat = 44

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: size * 0.38, weight: .semibold))
            .frame(width: size, height: size)
            .foregroundStyle(style == .filled ? Theme.onInk : Theme.ink)
            .background {
                if style == .filled {
                    Circle().fill(Theme.ink)
                } else {
                    Circle().fill(Theme.card).overlay(Circle().strokeBorder(Theme.ink, lineWidth: Theme.stroke))
                }
            }
            .contentShape(Circle())
    }
}

#Preview {
    HStack {
        CircleIcon(systemName: "arrow.up.right")
        CircleIcon(systemName: "slider.horizontal.3", style: .filled)
    }
    .padding()
    .background(PaperBackground())
}
