//
//  Graphics.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import SwiftUI

// The hand-made marks of the design system. All of them are drawn in `Theme.accent` or `Theme.ink`.

/// A wavy underline, as if drawn with a marker under a title.
nonisolated struct Squiggle: Shape {
    var amplitude: CGFloat = 3
    var wavelength: CGFloat = 16

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let midY = rect.midY
        path.move(to: CGPoint(x: rect.minX, y: midY))
        var x = rect.minX
        while x < rect.maxX {
            let next = min(x + wavelength / 2, rect.maxX)
            let control = CGPoint(x: (x + next) / 2, y: midY + (Int((x - rect.minX) / (wavelength / 2)).isMultiple(of: 2) ? -amplitude : amplitude) * 2)
            path.addQuadCurve(to: CGPoint(x: next, y: midY), control: control)
            x = next
        }
        return path
    }
}

/// A loose ellipse drawn around something to mark it as chosen.
struct HandDrawnCircle: View {
    var color: Color = Theme.accent

    var body: some View {
        ZStack {
            Ellipse()
                .stroke(color, lineWidth: 1.6)
                .rotationEffect(.degrees(-4))
            Ellipse()
                .stroke(color.opacity(0.6), lineWidth: 1)
                .scaleEffect(x: 1.03, y: 0.94)
                .rotationEffect(.degrees(3))
        }
        .padding(-7)
        .accessibilityHidden(true)
    }
}

/// A round rubber stamp, slightly tilted, with a dashed outer ring.
struct Stamp<Content: View>: View {
    var size: CGFloat = 76
    var angle: Double = -10
    var color: Color = Theme.accent
    @ViewBuilder var content: Content

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(color, style: StrokeStyle(lineWidth: 1.5, dash: [3, 3]))
            Circle()
                .inset(by: size * 0.08)
                .strokeBorder(color, lineWidth: 1.2)
            content
                .foregroundStyle(color)
        }
        .frame(width: size, height: size)
        .rotationEffect(.degrees(angle))
    }
}

/// The rating of a movie as a stamp.
struct RatingStamp: View {
    let rating: Double
    var size: CGFloat = 74
    var angle: Double = -10
    var color: Color = Theme.accent

    var body: some View {
        Stamp(size: size, angle: angle, color: color) {
            VStack(spacing: 0) {
                Text(rating.ratingText)
                    .font(Theme.numeral(size * 0.27))
                Text("nota")
                    .font(Theme.printed(size * 0.13, weight: .semibold))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Nota \(rating.ratingText) de 10")
    }
}

/// A rectangular stamp with a word, such as "Cancelada".
struct WordStamp: View {
    let text: String
    var angle: Double = -12
    var color: Color = Theme.accent

    var body: some View {
        Text(text)
            .font(Theme.printed(15, weight: .bold))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .foregroundStyle(color)
            .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(color, lineWidth: 1.6))
            .rotationEffect(.degrees(angle))
    }
}

/// A strip of translucent tape, used to "stick" posters onto the page.
struct Tape: View {
    var width: CGFloat = 54
    var angle: Double = -32
    var color: Color = Theme.accent

    var body: some View {
        Rectangle()
            .fill(color.opacity(0.4))
            .overlay(alignment: .leading) { TapeEdge() }
            .overlay(alignment: .trailing) { TapeEdge().scaleEffect(x: -1) }
            .frame(width: width, height: 16)
            .rotationEffect(.degrees(angle))
            .accessibilityHidden(true)
    }

    /// The torn end of the tape.
    private struct TapeEdge: View {
        var body: some View {
            VStack(spacing: 0) {
                ForEach(0..<4, id: \.self) { _ in
                    Triangle()
                        .fill(Theme.paper)
                        .frame(width: 3, height: 4)
                }
            }
        }
    }

    private nonisolated struct Triangle: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
            return path
        }
    }
}

/// A section title with the ✶ mark, used inside screens.
struct SectionTitle: View {
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(Theme.mark)
                .font(.system(size: 20))
                .foregroundStyle(Theme.accent)
                .accessibilityHidden(true)
            Text(text)
                .font(Theme.marquee(30))
                .foregroundStyle(Theme.ink)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

extension Double {
    /// A rating with one decimal place in Brazilian format, for example `8,3`.
    var ratingText: String {
        formatted(.number.precision(.fractionLength(1)).locale(Locale(identifier: "pt_BR")))
    }
}

#Preview {
    VStack(spacing: 30) {
        SectionTitle(text: "Sinopse")
        Squiggle().stroke(Theme.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round)).frame(width: 180, height: 12)
        Text("Populares").padding(.horizontal, 6).background(HandDrawnCircle())
        RatingStamp(rating: 8.3)
        WordStamp(text: "CANCELADA")
        Tape()
    }
    .padding()
    .background(PaperBackground())
}
