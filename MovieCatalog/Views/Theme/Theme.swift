//
//  Theme.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import SwiftUI

/// The design system of the app: the printed program of an independent cinema club.
///
/// - **Color:** seashell paper and muted-black ink, plus four *ticket stocks* (mustard, lavender, teal and pink
///   quartz). Each stock has one job: it tells which session the user is browsing, like color-coded tickets at a
///   box office. Teal doubles as the accent for small marks. Values live in `Assets.xcassets/Palette`.
/// - **Type:** a compressed marquee face for titles, wide numerals for numbers, a typewriter face only for
///   what a ticket printer would print (serial numbers and stamps), and the system face for reading.
/// - **Graphics:** tickets, perforations, rubber stamps, tape, hand-drawn circles and underlines, a ✶ mark and
///   paper grain. Genres are told apart by symbols, not by color.
///
/// See `DESIGN_SYSTEM.md` at the root of the repository for the full guide.
enum Theme {

    // MARK: Neutrals (Assets.xcassets/Palette)

    /// Background of every screen: seashell paper.
    static let paper = Color(.paper)

    /// Surface of neutral tickets, cards and inputs: a lighter sheet over the paper.
    static let card = Color(.card)

    /// Text, strokes and solid controls: muted black.
    static let ink = Color(.ink)

    /// Secondary text.
    static let inkMuted = Color(.inkMuted)

    /// Text placed over `ink` fills.
    static let onInk = Color(.paper)

    // MARK: Colors

    /// Accent for small marks: stamps, the ✶, tape, the hand-drawn circle and the detail duotone.
    /// Never used for large fills on screen.
    static let accent = Color(.accentTeal)

    /// Ticket stock of the "Populares" session and of the technical sheet.
    static let mustard = Color(.mustard)

    /// Ticket stock of the "Em Cartaz" session.
    static let lavender = Color(.lavender)

    /// Ticket stock of the "Mais Bem Avaliados" session.
    static let tealStock = Color(.stockTeal)

    /// Ticket stock of the "Em Breve" session.
    static let pinkQuartz = Color(.pinkQuartz)

    /// Text printed on colored stocks. Stays dark in both appearances, like real ink on paper.
    static let stockInk = Color(.stockInk)

    /// Text printed on the teal stock.
    static let seashell = Color(.seashell)

    // MARK: Type

    /// Compressed heavy face for screen and movie titles, like a cinema marquee.
    static func marquee(_ size: CGFloat) -> Font {
        .system(size: size, weight: .black).width(.compressed)
    }

    /// Wide numerals for ratings, years and runtimes.
    static func numeral(_ size: CGFloat) -> Font {
        .system(size: size, weight: .semibold).width(.expanded)
    }

    /// Typewriter face, reserved for what a ticket printer would print: serial numbers and stamps.
    static func printed(_ size: CGFloat, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }

    /// Text for synopses, taglines and longer messages.
    static let reading = Font.system(.body)

    // MARK: Metrics

    /// Horizontal margin of every screen.
    static let margin: CGFloat = 20

    /// Corner radius of tickets and large cards.
    static let ticketRadius: CGFloat = 22

    /// Width of ink outlines (tickets, pills, circles).
    static let stroke: CGFloat = 1.4

    /// The mark used as a bullet and as decoration.
    static let mark = "✶"
}

/// The paper a ticket is printed on: its fill, the color of its text and the color of its marks (stamp, tape).
struct TicketStock: Equatable {
    let fill: Color
    let text: Color
    let mark: Color

    /// Color of the ticket outline and perforation.
    var outline: Color {
        self == .paper ? Theme.ink : Theme.stockInk
    }

    /// Neutral stock, used for search results and filtered lists.
    static let paper = TicketStock(fill: Theme.card, text: Theme.ink, mark: Theme.accent)

    /// Mustard stock with teal marks.
    static let mustard = TicketStock(fill: Theme.mustard, text: Theme.stockInk, mark: Theme.tealStock)

    /// Lavender stock with ink marks (teal would not have enough contrast).
    static let lavender = TicketStock(fill: Theme.lavender, text: Theme.stockInk, mark: Theme.stockInk)

    /// Teal stock with seashell text and mustard marks.
    static let teal = TicketStock(fill: Theme.tealStock, text: Theme.seashell, mark: Theme.mustard)

    /// Pink quartz stock with teal marks.
    static let pinkQuartz = TicketStock(fill: Theme.pinkQuartz, text: Theme.stockInk, mark: Theme.tealStock)
}

extension MovieCategory {

    /// The ticket stock of each session.
    var ticketStock: TicketStock {
        switch self {
        case .popular: return .mustard
        case .nowPlaying: return .lavender
        case .topRated: return .teal
        case .upcoming: return .pinkQuartz
        }
    }
}

/// Tells genres apart with a symbol, like the pictograms of a printed cinema program.
///
/// Keyed by the stable TMDb genre identifiers, so it does not depend on the language of the names.
enum GenreSymbol {

    private static let symbols: [Int: String] = [
        28: "bolt",                       // Ação
        12: "safari",                     // Aventura
        16: "scribble.variable",          // Animação
        35: "theatermasks",               // Comédia
        80: "magnifyingglass",            // Crime
        99: "camera",                     // Documentário
        18: "cloud.rain",                 // Drama
        10751: "house",                   // Família
        14: "wand.and.stars",             // Fantasia
        36: "scroll",                     // História
        27: "eye",                        // Terror
        10402: "music.note",              // Música
        9648: "questionmark",             // Mistério
        10749: "heart",                   // Romance
        878: "globe.americas",            // Ficção científica
        10770: "tv",                      // Cinema TV
        53: "exclamationmark.triangle",   // Thriller
        10752: "flag",                    // Guerra
        37: "sun.dust"                    // Faroeste
    ]

    /// SF Symbol for a genre, or a film frame when the genre is unknown.
    static func name(for genreID: Int?) -> String {
        genreID.flatMap { symbols[$0] } ?? "film"
    }
}
