//
//  ButtonStyles.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import SwiftUI

/// Presses a ticket in slightly, like a stub under a thumb.
struct TicketPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

/// A capsule button: solid ink when `prominent`, outlined otherwise.
struct CapsuleButtonStyle: ButtonStyle {
    var prominent = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .padding(.horizontal, 22)
            .padding(.vertical, 14)
            .foregroundStyle(prominent ? Theme.onInk : Theme.ink)
            .background {
                if prominent {
                    Capsule().fill(Theme.ink)
                } else {
                    Capsule().fill(Theme.card).overlay(Capsule().strokeBorder(Theme.ink, lineWidth: Theme.stroke))
                }
            }
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}
