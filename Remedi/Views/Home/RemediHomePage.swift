//
//  RemediHomePage.swift
//  AFPExperimentLabStudent
//

import SwiftUI

/// The first screen when the wallet is empty: illustration, short pitch, and the Add a script button.
struct RemediHomePage: View {
    var onAddScript: () -> Void
    var onHelp: () -> Void

    private let crimson = Color.remediCrimson

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            RemediEmptyIllustration()
                .padding(.bottom, 24)

            Text("Add your first script")
                .font(.system(size: 24, weight: .bold))

            Text("Keep every prescription in one place,\nwith expiry and repeat reminders.")
                .font(.callout)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color("TextSupporting"))
                .padding(.horizontal, 32)

            Button {
                onAddScript()
            } label: {
                Text("Add a script")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .tint(crimson)
            .padding(.horizontal, 88)
            .padding(.top, 16)

            Button {
                onHelp()
            } label: {
                Text("How do I find my eScript?")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color("TextPrimary"))
            }
            .buttonStyle(.plain)

            Spacer()
            Spacer()
        }
    }
}

#Preview {
    RemediHomePage(onAddScript: {}, onHelp: {})
        .background(RemediBackground())
}
