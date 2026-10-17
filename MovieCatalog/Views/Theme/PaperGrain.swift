//
//  PaperGrain.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import SwiftUI

/// A fine, static speckle that makes flat backgrounds read as printed paper.
///
/// The pattern is generated from a fixed seed, so it never flickers between renders.
struct PaperGrain: View {

    /// Strength of the grain.
    var intensity: Double = 0.07

    var body: some View {
        let ink = Theme.ink
        Canvas { context, size in
            var generator = SeededGenerator(seed: 0x5EED)
            let count = Int(size.width * size.height / 70)
            for _ in 0..<count {
                let x = Double.random(in: 0..<max(size.width, 1), using: &generator)
                let y = Double.random(in: 0..<max(size.height, 1), using: &generator)
                let side = Double.random(in: 0.6...1.4, using: &generator)
                let alpha = Double.random(in: 0.2...1, using: &generator)
                context.fill(
                    Path(CGRect(x: x, y: y, width: side, height: side)),
                    with: .color(ink.opacity(alpha))
                )
            }
        }
        .opacity(intensity)
        .drawingGroup()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The app's background: paper with grain.
struct PaperBackground: View {
    var body: some View {
        Theme.paper
            .overlay(PaperGrain())
            .ignoresSafeArea()
    }
}

/// A small deterministic random generator (SplitMix64).
nonisolated struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var value = state
        value = (value ^ (value >> 30)) &* 0xBF58476D1CE4E5B9
        value = (value ^ (value >> 27)) &* 0x94D049BB133111EB
        return value ^ (value >> 31)
    }
}

#Preview {
    PaperBackground()
}
