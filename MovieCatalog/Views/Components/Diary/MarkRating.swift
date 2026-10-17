//
//  MarkRating.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import SwiftUI

/// A 1-to-5 rating drawn with the ✶ mark of the design system.
///
/// When `rating` is a binding the marks are tappable and the control is adjustable with VoiceOver;
/// use ``MarkRatingLabel`` to only display a rating.
struct MarkRating: View {
    @Binding var rating: Int
    var size: CGFloat = 38

    var body: some View {
        HStack(spacing: size * 0.25) {
            ForEach(1...5, id: \.self) { value in
                Button {
                    rating = value
                } label: {
                    Mark(isOn: value <= rating, size: size)
                }
                .buttonStyle(.plain)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Nota")
        .accessibilityValue(rating == 0 ? "sem nota" : "\(rating) de 5")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: rating = min(rating + 1, 5)
            case .decrement: rating = max(rating - 1, 1)
            @unknown default: break
            }
        }
        .sensoryFeedback(.selection, trigger: rating)
    }
}

/// A read-only rating with ✶ marks.
struct MarkRatingLabel: View {
    let rating: Int
    var size: CGFloat = 16
    var onColor: Color = Theme.accent
    var offColor: Color = Theme.ink.opacity(0.18)

    var body: some View {
        HStack(spacing: size * 0.2) {
            ForEach(1...5, id: \.self) { value in
                Mark(isOn: value <= rating, size: size, onColor: onColor, offColor: offColor)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Nota \(rating) de 5")
    }
}

private struct Mark: View {
    let isOn: Bool
    let size: CGFloat
    var onColor: Color = Theme.accent
    var offColor: Color = Theme.ink.opacity(0.18)

    var body: some View {
        Text(Theme.mark)
            .font(.system(size: size))
            .foregroundStyle(isOn ? onColor : offColor)
            .scaleEffect(isOn ? 1 : 0.85)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: isOn)
    }
}

#Preview {
    @Previewable @State var rating = 3
    VStack(spacing: 24) {
        MarkRating(rating: $rating)
        MarkRatingLabel(rating: 4)
    }
    .padding()
    .background(PaperBackground())
}
