import SwiftUI

// MARK: - Card

/// One prescription card. Shows a "Show QR Code" button when it's the selected card.
struct CardView: View {
    let script: PrescriptionModel
    var isSelected: Bool = false
    var pillSize: PillView.Size = .small
    var onShowQR: (() -> Void)? = nil

    private var style: CardStyle { script.cardColour }

    private var repeatsLabel: String {
        script.repeatsLeft == 1 ? "1 repeat left" : "\(script.repeatsLeft) repeats left"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 8) {
                Text(script.nickname)
                    .font(.title2.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 8)
                PillView(script: script, size: pillSize)
                    .layoutPriority(1)
            }

            // At most 2 lines, so long medicine names can't push the bar out of the card
            Text("\(script.medication) \(script.dosage)")
                .font(.body)
                .lineLimit(2)

            Spacer()

            RepeatProgressBar(total: script.repeatsTotal,
                              remaining: script.repeatsLeft,
                              ink: style.text)

            Text(repeatsLabel)
                .font(.subheadline)
                .frame(maxWidth: .infinity, alignment: .trailing)

            if isSelected {
                Button {
                    onShowQR?()
                } label: {
                    Label("Show QR Code", systemImage: "qrcode")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(style.buttonText)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 14)
                        .background(Capsule().fill(style.buttonFill))
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)
                .transition(.opacity.combined(with: .scale(scale: 0.9)))
            }
        }
        .foregroundStyle(style.text)
        .padding(20)
        .frame(height: isSelected ? 250 : 185)
        .background(style.background, in: RoundedRectangle(cornerRadius: 20))
        .compositingGroup()
        .shadow(color: .black.opacity(style.shadowOpacity),
                radius: style.shadowRadius, x: 0, y: style.shadowY)
        // VoiceOver reads the whole card as one item instead of each text separately
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    CardView(script: samplePrescriptions[4], isSelected: true)
        .padding()
}
