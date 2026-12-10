import SwiftUI

/// Status-grouped presentation of the wallet.
struct PrescriptionListView: View {
    let scripts: [PrescriptionModel]
    var openingScriptID: PrescriptionModel.ID? = nil
    var onShowQR: (PrescriptionModel) -> Void

    var body: some View {
        List {
            ForEach(PrescriptionListSection.allCases) { section in
                let matchingScripts = scripts.filter { section.contains($0.pillStatus) }
                if !matchingScripts.isEmpty {
                    Section {
                        ForEach(matchingScripts) { script in
                            PrescriptionListRow(script: script, isOpening: openingScriptID == script.id) {
                                onShowQR(script)
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                        }
                    } header: {
                        Text(section.title)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }
}

private enum PrescriptionListSection: Int, CaseIterable, Identifiable {
    case expired, expiring, ready, active

    var id: Self { self }

    var title: String {
        switch self {
        case .expired: return "Expired"
        case .expiring: return "Expiring Soon"
        case .ready: return "Repeat ready"
        case .active: return "Active"
        }
    }

    func contains(_ status: PillStatus) -> Bool {
        switch self {
        case .expired: return status == .expired
        case .expiring: return status == .expiresSoon || status == .expiringToday
        case .ready: return status == .repeatReady
        case .active: return status == .active
        }
    }
}

private struct PrescriptionListRow: View {
    let script: PrescriptionModel
    let isOpening: Bool
    var onShowQR: () -> Void

    var body: some View {
        Button(action: onShowQR) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(script.nickname.isEmpty ? script.medication : script.nickname)
                        .font(.title3.weight(.semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)

                    PillView(script: script)
                }

                Text("\(script.medication) \(script.dosage)")
                    .font(.subheadline.weight(.regular))

                Text(script.repeatsLeft == 1 ? "1 repeat left" : "\(script.repeatsLeft) repeats left")
                    .font(.subheadline)
            }
            .foregroundStyle(script.cardColour.text)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(script.cardColour.background, in: RoundedRectangle(cornerRadius: 22))
            .contentShape(RoundedRectangle(cornerRadius: 22))
        }
        .buttonStyle(PrescriptionRowButtonStyle(isOpening: isOpening))
        .accessibilityElement(children: .combine)
        .accessibilityHint("Verifies it's you, then shows the QR code and prescription details.")
    }
}

#Preview {
    PrescriptionListView(scripts: samplePrescriptions.sortedForWallet(), onShowQR: { _ in })
        .background(RemediBackground())
}

private struct PrescriptionRowButtonStyle: ButtonStyle {
    let isOpening: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed || isOpening ? 0.65 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed || isOpening)
    }
}
