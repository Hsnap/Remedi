import SwiftUI

/// The Archive button, drawn in code to match the supplied artwork, with the same confirmation
/// wherever it appears. A compact outlined button below the wider "Prescription details" button
/// on the QR page. (The old `ArchiveButton` image is still in Assets.xcassets but no longer used.)
struct ArchiveScriptButton: View {
    var onArchive: () -> Void
    @State private var showConfirmation = false

    var body: some View {
        Button {
            showConfirmation = true
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "archivebox")
                    .font(.system(size: 16, weight: .medium))
                    .accessibilityHidden(true)
                Text("Archive")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundStyle(Color("UrgentRed"))
            .frame(width: 124, height: 44)
            .background(Color("ArchiveTint"), in: Capsule())
            .overlay {
                Capsule()
                    .stroke(Color("ArchiveBorder"), lineWidth: 1)
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Archive prescription")
        .alert("Archive prescription?", isPresented: $showConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Archive", role: .destructive, action: onArchive)
        } message: {
            Text("Do you want to move this prescription to your archive?")
        }
    }
}
