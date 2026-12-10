//
//  RemediParentView.swift
//  AFPExperimentLabStudent
//
//  Created by Andrew Assenso on 3/12/2026.
//

import SwiftUI

// MARK: - Wallet

/// Coordinates the wallet stack or grouped list, with shared authentication and QR presentation.
struct RemediParentView: View {
    // The list lives in RemediHomeView. Kept in wallet order (see `sortedForWallet()`)
    @Binding var scripts: [PrescriptionModel]
    /// Set when a widget link asks for a specific card (see `openFromWidget`)
    @Binding var pendingCardID: UUID?
    /// Moves a script to the archive. `RemediHomeView` does the moving.
    var onArchive: (PrescriptionModel) -> Void = { _ in }
    @State private var selectedID: PrescriptionModel.ID?
    @State private var detailScript: PrescriptionModel?
    @State private var openingScriptID: PrescriptionModel.ID?
    /// A script waiting to be archived once the QR page has finished closing
    @State private var archiveAfterClose: PrescriptionModel.ID?

    var isListView = false

    // Stack layout
    private let cardHeight: CGFloat = 185
    private let stackSpacing: CGFloat = 70    // gap between cards when none is selected
    private let selectedGap: CGFloat = 300    // where the other cards start below a selected card
    private let belowSpacing: CGFloat = 60    // gap between the cards below a selected card
    private let scrollRoom: CGFloat = 300     // extra space at the bottom for the scroll effect

    var body: some View {
        Group {
            if isListView {
                PrescriptionListView(scripts: scripts,
                                     openingScriptID: openingScriptID,
                                     onShowQR: authenticateThenShow)
            } else {
                ScrollView {
                    ZStack(alignment: .top) {
                        ForEach(Array(scripts.enumerated()), id: \.element.id) { index, script in
                            CardView(script: script,
                                     isSelected: selectedID == script.id,
                                     onShowQR: { authenticateThenShow(script) })
                                .walletScrollEffect(baseOffset: yOffset(for: script, index: index), index: index)
                                .zIndex(selectedID == script.id ? 100 : Double(index))
                                // New cards slide up from the bottom and fade in
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                                .onTapGesture { handleTap(on: script) }
                                // Announce the card as a button and say what tapping it will do
                                .accessibilityAddTraits(.isButton)
                                .accessibilityHint(selectedID == script.id
                                                   ? "Verifies it's you, then shows the script details."
                                                   : "Brings this script to the front.")
                                .accessibilityAction { handleTap(on: script) }
                        }
                    }
                    .frame(height: stackHeight + scrollRoom, alignment: .top)
                    // When a card is added or removed, the others glide to their new places
                    .animation(.wallet, value: scripts.map(\.id))
                    .padding()
                    .background {
                        // Tapping empty space puts the cards back into the stack
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                withAnimation(.wallet) { selectedID = nil }
                            }
                    }
                }
            }
        }
        // Re-sort when the day changes (e.g. midnight) so the most urgent card stays at the front.
        // If the app is in the background at midnight, iOS delivers this when it comes back.
        .task {
            for await _ in NotificationCenter.default.notifications(named: UIApplication.significantTimeChangeNotification) {
                withAnimation(.wallet) {
                    scripts = scripts.sortedForWallet()
                }
            }
        }
        // A widget row was tapped: lift that card and go through Face ID
        .onChange(of: pendingCardID) { _, id in openFromWidget(id) }
        .onAppear { openFromWidget(pendingCardID) }
        // Only buzz when a card is selected or the sheet opens, not when they're cleared.
        // .heavy is iOS's strongest tap
        .sensoryFeedback(.impact(weight: .heavy), trigger: selectedID) { _, newValue in
            newValue != nil
        }
        .sensoryFeedback(.success, trigger: detailScript?.id) { _, newValue in
            newValue != nil
        }
        .sheet(item: $detailScript, onDismiss: {
            withAnimation(.wallet) { selectedID = nil }
            // Archive only after the page has closed. Removing the script while its page
            // is still open would leave the page pointing at a script that's gone.
            if let id = archiveAfterClose,
               let script = scripts.first(where: { $0.id == id }) {
                archiveAfterClose = nil
                onArchive(script)
            }
        }) { script in
            if let index = scripts.firstIndex(where: { $0.id == script.id }) {
                QRCodePage(script: $scripts[index],
                               onArchive: {
                                   archiveAfterClose = script.id
                                   detailScript = nil   // closes the QR page
                               })
                    .presentationDetents([.large])
            }
        }
    }

    /// First tap lifts the card; tapping the lifted card unlocks it.
    private func handleTap(on script: PrescriptionModel) {
        if selectedID == script.id {
            authenticateThenShow(script)
        } else {
            withAnimation(.wallet) { selectedID = script.id }
        }
    }

    /// Called when a widget link asks for a specific card.
    /// Lifts the card, then goes through the same Face ID step as a normal tap.
    private func openFromWidget(_ id: UUID?) {
        guard let id,
              let script = scripts.first(where: { $0.id == id }) else { return }
        pendingCardID = nil
        detailScript = nil
        withAnimation(.wallet) { selectedID = id }
        Task {
            // Face ID can get cancelled if it appears while the app is still coming to the front
            try? await Task.sleep(for: .seconds(0.6))
            authenticateThenShow(script)
        }
    }

    /// Opens the detail sheet only after Face ID (or the passcode) succeeds.
    private func authenticateThenShow(_ script: PrescriptionModel) {
        guard openingScriptID == nil else { return }
        openingScriptID = script.id
        Task { @MainActor in
            // Restore the row after authentication succeeds, fails, or is cancelled.
            defer { openingScriptID = nil }
            if await authenticateOwner(reason: "Verify it's you to view this script") {
                detailScript = script
            }
        }
    }

    /// How far down the stack a card sits. A selected card moves to the top and the rest line up below it.
    private func yOffset(for script: PrescriptionModel, index: Int) -> CGFloat {
        guard let selectedID else { return CGFloat(index) * stackSpacing }
        if script.id == selectedID { return 0 }
        let others = scripts.filter { $0.id != selectedID }
        let rank = others.firstIndex { $0.id == script.id } ?? 0
        return selectedGap + CGFloat(rank) * belowSpacing
    }

    /// The height of the whole stack, so the scroll view knows how far it can scroll.
    private var stackHeight: CGFloat {
        let n = CGFloat(scripts.count)
        if selectedID == nil { return cardHeight + max(n - 1, 0) * stackSpacing }
        return selectedGap + max(n - 2, 0) * belowSpacing + cardHeight
    }
}

#Preview {
    @Previewable @State var scripts = samplePrescriptions.sortedForWallet()
    NavigationStack {
        RemediParentView(scripts: $scripts, pendingCardID: .constant(nil))
            .navigationTitle("My Scripts")
    }
}
