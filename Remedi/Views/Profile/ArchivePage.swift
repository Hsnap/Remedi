import SwiftUI

// MARK: - Archive Page

/// Prescriptions the user has archived. Opened from Profile → Script Archive.
/// Uses the same `PrescriptionModel` as the wallet: archiving moves a script here,
/// and restoring sends it back to the wallet.
struct ArchivePage: View {

    // MARK: - State Variables

    /// The archived scripts. They live in `RemediHomeView`, so changes here are kept.
    @Binding var archivedScripts: [PrescriptionModel]

    /// Sends restored scripts back to the wallet.
    var onRestore: ([PrescriptionModel]) -> Void

    @State private var isSelecting = false

    @State private var selectedIDs: Set<UUID> = []

    @State private var showDeleteConfirmation = false

    @State private var pendingDeleteIDs: Set<UUID> = []

    /// True when deleting from the bottom bar (the whole selection), so Select mode ends afterwards
    @State private var deleteEndsSelection = false

    // Restore asks first, the same way delete does
    @State private var showRestoreConfirmation = false

    @State private var pendingRestoreIDs: Set<UUID> = []

    /// True when restoring from the bottom bar (the whole selection), so Select mode ends afterwards
    @State private var restoreEndsSelection = false

    @Environment(\.dismiss) private var dismiss

    // MARK: - Theme Colours

    private let accent = Color.remediCrimson

    private let pageBackground = Color("BackgroundGrouped")

    // MARK: - Main Interface

    var body: some View {

        VStack(spacing: 0) {

            header

            archiveTitle

            if archivedScripts.isEmpty {

                emptyState

            } else {

                archiveList
            }

            if isSelecting {

                selectionToolbar
            }
        }
        .background(RemediBackground(baseColor: pageBackground))
        .toolbar(.hidden, for: .navigationBar)

        // The wording matches how many scripts are being deleted (one swiped row, or the selection).
        // `pendingDeleteIDs` isn't cleared on Cancel or Delete, so the text can't change while
        // the alert is closing. It's always set fresh before the alert opens.
        .alert(
            pendingDeleteIDs.count == 1
                ? "Delete prescription?"
                : "Delete \(pendingDeleteIDs.count) prescriptions?",
            isPresented: $showDeleteConfirmation
        ) {

            Button("Cancel", role: .cancel) { }

            Button("Delete", role: .destructive) {

                deletePrescriptions()
            }

        } message: {

            Text(
                pendingDeleteIDs.count == 1
                    ? "Are you sure you want the eScript to be deleted permanently? This action cannot be undone."
                    : "Are you sure you want the selected eScripts to be deleted permanently? This action cannot be undone."
            )
        }
        // Same idea as the delete alert: the wording matches how many scripts are being
        // restored, and `pendingRestoreIDs` is always set fresh before the alert opens.
        .alert(
            pendingRestoreIDs.count == 1
                ? "Restore prescription?"
                : "Restore \(pendingRestoreIDs.count) prescriptions?",
            isPresented: $showRestoreConfirmation
        ) {

            Button("Cancel", role: .cancel) { }

            Button("Restore") {

                restorePrescriptions()
            }

        } message: {

            Text(
                pendingRestoreIDs.count == 1
                    ? "Are you sure you want to restore this prescription to your wallet?"
                    : "Are you sure you want to restore the selected prescriptions to your wallet?"
            )
        }
        .sensoryFeedback(
            .selection,
            trigger: selectedIDs
        )
        // Leave Select mode when the archive empties (e.g. the last script was
        // restored by swiping), so the back button comes back
        .onChange(of: archivedScripts.isEmpty) { _, isEmpty in
            if isEmpty {
                isSelecting = false
                selectedIDs.removeAll()
            }
        }
    }

    // MARK: - Header

    private var header: some View {

        HStack {

            if isSelecting {

                Button {

                    if selectedIDs.count ==
                        archivedScripts.count {

                        selectedIDs.removeAll()

                    } else {

                        selectedIDs = Set(
                            archivedScripts.map { $0.id }
                        )
                    }

                } label: {

                    Text(
                        selectedIDs.count ==
                        archivedScripts.count
                        ? "Deselect All"
                        : "Select All"
                    )
                    .font(.subheadline)
                    .foregroundStyle(accent)
                }

            } else {

                Button {

                    dismiss()

                } label: {

                    Image(systemName: "chevron.left")
                        .font(.system(
                            size: 18,
                            weight: .medium
                        ))
                        .foregroundStyle(Color("TextPrimary"))
                        .frame(width: 40, height: 40)
                        .background(
                            Color.white,
                            in: Circle()
                        )
                }
            }

            Spacer()

            Button {

                withAnimation(.easeInOut(duration: 0.2)) {

                    isSelecting.toggle()

                    selectedIDs.removeAll()
                }

            } label: {

                Text(isSelecting ? "Done" : "Select")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color("TextPrimary"))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        Color.white,
                        in: Capsule()
                    )
            }
            .disabled(archivedScripts.isEmpty)
            // The text colour is fixed above, so fade it to show when it can't be tapped
            .opacity(archivedScripts.isEmpty ? 0.4 : 1)
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }

    // MARK: - Archive Title

    private var archiveTitle: some View {

        VStack(alignment: .leading, spacing: 5) {

            Text("Archive")
                .font(.largeTitle.bold())
                .foregroundStyle(Color("TextPrimary"))

            HStack(spacing: 5) {

                Image(systemName: "archivebox")

                Text(archivedScripts.count == 1 ? "1 Item" : "\(archivedScripts.count) Items")
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(Color("TextSupporting"))
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .padding(.horizontal, 18)
        .padding(.top, 12)
        .padding(.bottom, 10)
    }

    // MARK: - Archive List

    private var archiveList: some View {

        List {

            ForEach(archivedScripts) { script in

                archiveRow(script)

                    // Swipe right to restore

                    .swipeActions(
                        edge: .leading,
                        allowsFullSwipe: false
                    ) {

                        Button {

                            pendingRestoreIDs = [script.id]

                            // Only this row: keep any other selected rows and stay in Select mode
                            restoreEndsSelection = false

                            showRestoreConfirmation = true

                        } label: {

                            Label(
                                "Restore",
                                systemImage:
                                    "arrow.counterclockwise"
                            )
                        }
                        .tint(Color("SuccessGreen"))
                    }

                    // Swipe left to delete. A full swipe starts Delete straight away
                    // (the confirmation still appears).

                    .swipeActions(
                        edge: .trailing,
                        allowsFullSwipe: true
                    ) {

                        Button(role: .destructive) {

                            pendingDeleteIDs = [script.id]

                            // Only this row: keep any other selected rows and stay in Select mode
                            deleteEndsSelection = false

                            showDeleteConfirmation = true

                        } label: {

                            Label(
                                "Delete",
                                systemImage: "trash"
                            )
                        }
                        // Without this the button takes the app's blue tint (RemediHomeView)
                        .tint(Color("DestructiveRed"))
                    }

                    .listRowSeparator(.hidden)

                    .listRowBackground(Color.clear)

                    .listRowInsets(
                        EdgeInsets(
                            top: 4,
                            leading: 16,
                            bottom: 4,
                            trailing: 16
                        )
                    )
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    // MARK: - Individual Archive Card

    private func archiveRow(
        _ script: PrescriptionModel
    ) -> some View {

        HStack(spacing: 12) {

            if isSelecting {

                Image(
                    systemName:
                        selectedIDs.contains(script.id)
                        ? "checkmark.circle.fill"
                        : "circle"
                )
                .font(.title2)
                .foregroundStyle(
                    selectedIDs.contains(script.id)
                    ? accent
                    : Color.gray
                )
            }

            VStack(alignment: .leading, spacing: 5) {

                HStack(alignment: .top) {

                    Text(script.nickname)
                        .font(.subheadline.bold())

                    Spacer()

                    Text(archivedTime(script))
                        .font(.caption2)
                        .foregroundStyle(Color("TextSupporting"))
                }

                Text(description(script))
                    .font(.caption)
                    .foregroundStyle(Color("TextSupporting"))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(
            Color.white,
            in: RoundedRectangle(cornerRadius: 22)
        )
        .contentShape(Rectangle())

        .onTapGesture {

            if isSelecting {

                toggleSelection(script.id)
            }
        }
    }

    // MARK: - Selection Logic

    private func toggleSelection(_ id: UUID) {

        withAnimation(.easeInOut(duration: 0.15)) {

            if selectedIDs.contains(id) {

                selectedIDs.remove(id)

            } else {

                selectedIDs.insert(id)
            }
        }
    }

    // MARK: - Multiple Selection Toolbar

    private var selectionToolbar: some View {

        HStack {

            Button {

                pendingRestoreIDs = selectedIDs

                // The whole selection: Select mode ends afterwards
                restoreEndsSelection = true

                showRestoreConfirmation = true

            } label: {

                Label(
                    "Restore",
                    systemImage: "arrow.counterclockwise"
                )
            }
            // A tint (unlike a fixed colour) greys out when the button is disabled, like the bin
            .tint(Color("SuccessGreen"))
            .disabled(selectedIDs.isEmpty)
            // Restore, the count and the bin get equal-width slots, so the count sits in the middle
            .frame(maxWidth: .infinity, alignment: .leading)

            Text("\(selectedIDs.count) Selected")
                .font(.caption)
                .foregroundStyle(Color("TextSupporting"))
                .frame(maxWidth: .infinity)

            Button(role: .destructive) {

                pendingDeleteIDs = selectedIDs

                // The whole selection: Select mode ends afterwards
                deleteEndsSelection = true

                showDeleteConfirmation = true

            } label: {

                Image(systemName: "trash")
                    .font(.title2)
            }
            .disabled(selectedIDs.isEmpty)
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(20)
        .background(.ultraThinMaterial)
    }

    // MARK: - Restore Function

    /// Runs after the person taps Restore in the confirmation.
    private func restorePrescriptions() {

        let restored = archivedScripts.filter {

            pendingRestoreIDs.contains($0.id)
        }

        withAnimation(
            .spring(
                response: 0.4,
                dampingFraction: 0.8
            )
        ) {

            // Back to the wallet
            onRestore(restored)

            archivedScripts.removeAll {

                pendingRestoreIDs.contains($0.id)
            }

            // Unselect only the restored rows; any other selected rows stay selected
            selectedIDs.subtract(pendingRestoreIDs)

            // Restoring from the bottom bar ends Select mode; a single swipe doesn't
            if restoreEndsSelection {

                isSelecting = false
            }
        }
    }

    // MARK: - Delete Function

    private func deletePrescriptions() {

        withAnimation {

            archivedScripts.removeAll {

                pendingDeleteIDs.contains($0.id)
            }

            // Unselect only the deleted rows; any other selected rows stay selected
            selectedIDs.subtract(pendingDeleteIDs)

            // Deleting from the bottom bar ends Select mode; a single swipe doesn't
            if deleteEndsSelection {

                isSelecting = false
            }
        }
    }

    // MARK: - Empty Archive

    private var emptyState: some View {

        VStack(spacing: 16) {

            Spacer()

            Image(systemName: "archivebox")
                .font(.system(size: 65))
                .foregroundStyle(accent.opacity(0.6))

            Text("No archived prescriptions")
                .font(.title3.bold())

            Text(
                "Your archived prescriptions will appear here."
            )
            .font(.subheadline)
            .foregroundStyle(Color("TextSupporting"))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 30)

            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Row Text

    /// e.g. "Paracetamol · Expired 18 Nov 2026", worked out from the real expiry date.
    private func description(_ script: PrescriptionModel) -> String {

        let date = script.expiry.formatted(.dateTime.day().month().year())

        return script.daysLeft < 0
            ? "\(script.medication) · Expired \(date)"
            : "\(script.medication) · Expires \(date)"
    }

    /// e.g. "10 days ago", counted from when the script was archived, so it stays correct.
    private func archivedTime(_ script: PrescriptionModel) -> String {

        guard let archived = script.archivedDate else { return "" }

        let cal = Calendar.current
        let days = cal.dateComponents([.day],
                                      from: cal.startOfDay(for: archived),
                                      to: cal.startOfDay(for: Date())).day ?? 0

        switch days {
        case ...0: return "Today"
        case 1:    return "Yesterday"
        default:   return "\(days) days ago"
        }
    }
}

// MARK: - Preview

#Preview {

    // Sample scripts archived 0, 10 and 20 days ago
    @Previewable @State var archived: [PrescriptionModel] =
        samplePrescriptions.prefix(3).enumerated().map { index, script in
            var archivedScript = script
            archivedScript.archivedDate = .daysFromNow(-10 * index)
            return archivedScript
        }

    NavigationStack {

        ArchivePage(archivedScripts: $archived, onRestore: { _ in })
    }
}

