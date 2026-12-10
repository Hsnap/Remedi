import SwiftUI

/// The supplied illustration for an empty prescription wallet.
struct RemediEmptyIllustration: View {
    var body: some View {
        Image("remedi-logo-dashed")
            .resizable()
            .scaledToFit()
            .frame(width: 176, height: 170)
            .accessibilityHidden(true)
    }
}

#Preview {
    RemediEmptyIllustration()
}
