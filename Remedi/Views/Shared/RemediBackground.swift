import SwiftUI

/// Shared screen background. The glow is decorative and never intercepts touches.
struct RemediBackground: View {
    var baseColor: Color = Color("BackgroundGrouped")

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                baseColor
                Image("faceid-glow-peach")
                    .resizable()
                    .scaledToFit()
                    .frame(width: max(geometry.size.width, geometry.size.height))
                    .opacity(0.3)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
