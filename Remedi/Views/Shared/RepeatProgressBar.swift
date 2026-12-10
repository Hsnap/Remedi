import SwiftUI

/// One segment per prescribed repeat, with dividers in the card's text color.
/// Filled segments are used repeats; unfilled ones are still available
/// (matching "Used" / "Not Used" on the details page). A new script starts empty.
struct RepeatProgressBar: View {
    let total: Int
    let remaining: Int
    let ink: Color

    private var count: Int { max(total, 0) }
    /// The share of repeats already used
    private var fraction: Double {
        guard count > 0 else { return 0 }
        let remainingCount = min(max(remaining, 0), count)
        return Double(count - remainingCount) / Double(count)
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                ink.opacity(0.25)
                Color.white
                    .frame(width: geometry.size.width * fraction)
                Canvas { context, size in
                    guard count > 1 else { return }
                    var dividers = Path()
                    for index in 1..<count {
                        let x = size.width * CGFloat(index) / CGFloat(count)
                        dividers.move(to: CGPoint(x: x, y: 0))
                        dividers.addLine(to: CGPoint(x: x, y: size.height))
                    }
                    context.stroke(dividers, with: .color(ink), lineWidth: 1)
                }
            }
            .clipShape(Capsule())
        }
        .frame(height: 12)
        .accessibilityLabel("Prescription repeats")
        .accessibilityValue("\(min(max(remaining, 0), count)) of \(count) remaining")
    }
}
