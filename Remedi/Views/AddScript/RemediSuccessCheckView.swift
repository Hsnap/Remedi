//
//  RemediSuccessCheckView.swift
//  AFPExperimentLabStudent
//

import SwiftUI

// MARK: - Success tick

/// Shown after Add to Wallet: a green checkmark SF Symbol that draws itself on.
/// The draw-on effect needs iOS 26 or later.
struct RemediSuccessCheckView: View {
    @State private var isDrawn = false

    var body: some View {
        ZStack {
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Image(systemName: "checkmark.square")
                    .font(.system(size: 110, weight: .bold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(Color("SuccessGreen"))
                    // Starts undrawn, then draws on when isDrawn flips to true
                    .symbolEffect(.drawOn, isActive: !isDrawn)

                Text("Added to Wallet")
                    .font(.headline)
            }
        }
        .task {
            // A short pause so the blur appears first, then the symbol draws itself
            try? await Task.sleep(for: .milliseconds(200))
            isDrawn = true
        }
    }
}

#Preview {
    RemediSuccessCheckView()
}
