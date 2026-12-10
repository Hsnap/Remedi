import LocalAuthentication
import SwiftUI

// MARK: - Colours

extension Color {
    /// Remedi's main button colour (CTA colour from the Figma design). Change it here to change it everywhere.
    static let remediCrimson = Color("RemediTeal")
}

// MARK: - Animation

extension Animation {
    /// The springy animation used whenever cards move.
    static let wallet = Animation.spring(response: 0.45, dampingFraction: 0.8)
}

// MARK: - Face ID

/// Asks for Face ID, Touch ID or the passcode.
/// Returns `false` if the device can't check, or the person cancels or fails.
@MainActor
func authenticateOwner(reason: String) async -> Bool {
    let context = LAContext()
    var error: NSError?
    guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else { return false }

    do {
        return try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)
    } catch {
        return false
    }
}

// MARK: - Scroll effect

extension View {
    /// Places a card in the stack and folds it away as it scrolls off the top.
    /// - Parameters:
    ///   - baseOffset: how far down the stack the card sits
    ///   - index: the card's position in the stack (0 is the back)
    func walletScrollEffect(baseOffset: CGFloat, index: Int) -> some View {
        visualEffect { content, proxy in
            let scroll = proxy.frame(in: .scrollView).minY
            // 0 while the card is on screen, rising to 1 over its first 200 points past the top
            let progress = min(max(-(baseOffset + scroll), 0) / 200, 1)
            // Cards further back trail behind the scroll. The speed is capped at 50% so back cards
            // never move against your finger, and the distance at 100 points so they stay in the scroll area.
            let speed = min(0.12 * CGFloat(index), 0.5)
            let lag = min(max(-scroll * speed, -100), 100)

            return content
                .offset(y: baseOffset + lag)
                .scaleEffect(1 - progress * 0.1, anchor: .top)
                .rotation3DEffect(.degrees(-progress * 12),
                                  axis: (x: 1, y: 0, z: 0),
                                  anchor: .top,
                                  perspective: 0.3)
                .opacity(1 - progress * 0.3)
        }
    }
}
