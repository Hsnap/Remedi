import SwiftUI

// MARK: - Card style

/// The card colours, and the text, button and shadow that go with each.
/// Pill colours don't come from here; they follow the pill (see `PillView`).
/// Each script has its own colour (`cardColour` in PrescriptionModel), picked on the QR page.
/// It doesn't change with expiry.
/// There's no red card colour: the team decided to remove it (9 Dec 2026).
enum CardStyle: CaseIterable {
    case peach, yellow, lime, blue, lavender

    /// The name shown in the colour picker
    var name: String {
        switch self {
        case .peach:    return "Orange"
        case .yellow:   return "Yellow"
        case .lime:     return "Green"
        case .blue:     return "Blue"
        case .lavender: return "Lavender"
        }
    }

    var background: Color {
        switch self {
        case .peach:    return Color("CardPeach")
        case .yellow:   return Color("CardYellow")
        case .lime:     return Color("CardLime")
        case .blue:     return Color("CardBlue")
        case .lavender: return Color("CardLavender")
        }
    }

    // Dark ink on every card, matching the supplied palette.
    var text: Color { Color("CardText") }

    // Teal buttons on every card.
    var buttonFill: Color { Color("RemediTeal") }
    var buttonText: Color { .white }

    // A soft shadow on every card; the peach card's is a little wider
    var shadowOpacity: Double { 0.10 }
    var shadowY: CGFloat { -4 }
    var shadowRadius: CGFloat { self == .peach ? 12 : 6 }
}
