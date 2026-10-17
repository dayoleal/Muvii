//
//  TicketShape.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import SwiftUI

/// A rounded rectangle with a half-circle notch cut on each side, like a ticket that can be torn in two.
nonisolated struct TicketShape: Shape {

    /// Corner radius. Matches ``Theme/ticketRadius`` by default.
    var cornerRadius: CGFloat = 22

    /// Radius of the side notches.
    var notchRadius: CGFloat = 10

    /// Vertical position of the notches, from 0 (top) to 1 (bottom).
    var notchPosition: CGFloat = 0.7

    func path(in rect: CGRect) -> Path {
        let notchY = rect.minY + rect.height * notchPosition
        let radius = min(cornerRadius, rect.height / 2, rect.width / 2)

        var path = Path()
        path.move(to: CGPoint(x: rect.minX + radius, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - radius, y: rect.minY))
        path.addArc(center: CGPoint(x: rect.maxX - radius, y: rect.minY + radius), radius: radius,
                    startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
        path.addLine(to: CGPoint(x: rect.maxX, y: notchY - notchRadius))
        path.addArc(center: CGPoint(x: rect.maxX, y: notchY), radius: notchRadius,
                    startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: true)
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - radius))
        path.addArc(center: CGPoint(x: rect.maxX - radius, y: rect.maxY - radius), radius: radius,
                    startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        path.addLine(to: CGPoint(x: rect.minX + radius, y: rect.maxY))
        path.addArc(center: CGPoint(x: rect.minX + radius, y: rect.maxY - radius), radius: radius,
                    startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        path.addLine(to: CGPoint(x: rect.minX, y: notchY + notchRadius))
        path.addArc(center: CGPoint(x: rect.minX, y: notchY), radius: notchRadius,
                    startAngle: .degrees(90), endAngle: .degrees(-90), clockwise: true)
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + radius))
        path.addArc(center: CGPoint(x: rect.minX + radius, y: rect.minY + radius), radius: radius,
                    startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        path.closeSubpath()
        return path
    }
}

/// The paper ticket of the design system: card fill with an ink outline.
struct TicketBackground: View {

    /// Vertical position of the notches, from 0 (top) to 1 (bottom).
    var notchPosition: CGFloat

    /// Fill of the ticket.
    var fill: Color = Theme.card

    /// Color of the outline.
    var outline: Color = Theme.ink

    var body: some View {
        let shape = TicketShape(notchPosition: notchPosition)
        shape
            .fill(fill)
            .overlay(shape.stroke(outline, lineWidth: Theme.stroke))
    }
}

/// The dashed line where a ticket is torn.
struct PerforationLine: View {
    var color: Color = Theme.ink

    var body: some View {
        Line()
            .stroke(color.opacity(0.5), style: StrokeStyle(lineWidth: 1.4, lineCap: .round, dash: [2, 6]))
            .frame(height: 1.4)
            .accessibilityHidden(true)
    }

    private nonisolated struct Line: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            return path
        }
    }
}
