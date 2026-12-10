import SwiftUI
import UIKit

// MARK: - Card colour menu

/// The 🎨 palette button. Opens a menu of the 5 card colours, each with a coloured dot
/// beside its name and a tick next to the current one.
/// Used on the QR page and the "Script found" page.
struct CardColourMenu: View {
    @Binding var selection: CardStyle

    var body: some View {
        Menu {
            Picker("Card colour", selection: $selection) {
                ForEach(CardStyle.allCases, id: \.self) { colour in
                    Label {
                        Text(colour.name)
                    } icon: {
                        swatch(for: colour)
                    }
                    .tag(colour)
                }
            }
        } label: {
            Label("Card colour", systemImage: "paintpalette")
        }
    }

    /// A dot in the card's colour.
    private func swatch(for colour: CardStyle) -> Image {
        guard let symbol = UIImage(systemName: "circle.fill") else {
            return Image(systemName: "circle")
        }
        // Menus can ignore foregroundStyle on icons, so the colour is baked into the image
        // ("original" rendering) instead of letting the menu tint it.
        let tintedSymbol = symbol.withTintColor(UIColor(colour.background), renderingMode: .alwaysOriginal)
        return Image(uiImage: tintedSymbol).renderingMode(.original)
    }
}

#Preview {
    @Previewable @State var colour = CardStyle.lavender
    CardColourMenu(selection: $colour)
}
