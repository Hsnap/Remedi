//
//  RemediScriptFoundPage.swift
//  AFPExperimentLabStudent
//

import SwiftUI

/// Page 3: "Script found". Shows the script on a card with nickname and notes boxes,
/// and the Add to Wallet button underneath. The 🎨 button picks the card's colour,
/// and the card previews it, so you see exactly what will be added.
struct RemediScriptFoundPage: View {
    let script: PrescriptionModel
    @Binding var nickname: String
    @Binding var notes: String
    @Binding var cardColour: CardStyle
    var onAddToWallet: () -> Void

    private let crimson = Color.remediCrimson

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.square")
                        .font(.system(size: 24))
                        .foregroundStyle(Color("SuccessGreen"))
                        .frame(width: 64, height: 64)
                        .background(Circle().fill(Color("RestoreMint")))
                    Text("Script found")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color("TextPrimary"))
                        .tracking(-0.43)
                }

                foundCard
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .scrollDismissesKeyboard(.interactively)
        .background(RemediBackground())
        .safeAreaInset(edge: .bottom) {
            Button {
                onAddToWallet()
            } label: {
                HStack(spacing: 8) {
                    Text("Add to Wallet")
                    Image(systemName: "tray.full.fill")
                }
                .font(.body.weight(.semibold))
                .tracking(-0.4)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .tint(crimson)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
        .toolbar(.hidden, for: .tabBar)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                CardColourMenu(selection: $cardColour)
            }
        }
    }

    // MARK: - The card

    private var foundCard: some View {
        let days = script.daysLeft
        // Use the card palette ink for the title, fields, and metadata.
        let ink = cardColour.text

        return VStack(alignment: .leading, spacing: 14) {
            TextField("",
                      text: $nickname,
                      prompt: Text("Add Nickname… (optional)")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(ink))
                .font(.body.weight(.semibold))
                .tracking(-0.43)
                .foregroundStyle(ink)
                .tint(ink)
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(Capsule().fill(Color("CardInput").opacity(0.25)))
                .overlay(Capsule().stroke(Color.white.opacity(0.8), lineWidth: 1))

            Text("\(script.medication) \(script.dosage)")
                .font(.title2.weight(.semibold))
                .tracking(0.41)

            RepeatProgressBar(total: script.repeatsTotal,
                              remaining: script.repeatsLeft,
                              ink: ink)

            HStack {
                Text(days == 1 ? "1 day left" : "\(days) days left")
                Spacer()
                Text(script.repeatsLeft == 1 ? "1 repeat left" : "\(script.repeatsLeft) repeats left")
            }

            infoRow("Prescriber", Text(script.doctor))
            infoRow("Prescribed date",
                    Text(script.prescribedDate,
                         format: .dateTime.day(.twoDigits).month(.twoDigits).year()))

            TextField("",
                      text: $notes,
                      prompt: Text("Add Notes… (optional)")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(ink))
                .font(.body.weight(.semibold))
                .tracking(-0.43)
                .foregroundStyle(ink)
                .tint(ink)
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(Capsule().fill(Color("CardInput").opacity(0.25)))
                .overlay(Capsule().stroke(Color.white.opacity(0.8), lineWidth: 1))

            // Sample QR code (the same for every script for now)
            Image("QRCode_Sarah")
                .resizable()
                .scaledToFit()
                .padding(18)
                .frame(width: 180, height: 180)
                .background(.white, in: RoundedRectangle(cornerRadius: 20))
                .accessibilityLabel("QR code for this script")
                .frame(maxWidth: .infinity)
        }
        .font(.body.weight(.semibold))
        .tracking(-0.23)
        .foregroundStyle(ink)
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(cardColour.background, in: RoundedRectangle(cornerRadius: 20))
        .animation(.wallet, value: cardColour)
        .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
    }

    private func infoRow(_ title: String, _ value: Text) -> some View {
        HStack {
            Text(title)
            Spacer()
            value
        }
    }
}

#Preview {
    NavigationStack {
        RemediScriptFoundPage(
            script: PrescriptionModel(medication: "Atorvastatin", nickname: "", dosage: "20 mg", doctor: "Dr. Huang",
                                      repeatsLeft: 3, repeatsTotal: 3, expiry: .daysFromNow(14)),
            nickname: .constant(""),
            notes: .constant(""),
            cardColour: .constant(.peach),
            onAddToWallet: {}
        )
    }
}
