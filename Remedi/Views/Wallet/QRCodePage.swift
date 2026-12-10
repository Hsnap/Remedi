import SwiftUI

// MARK: - Sheet

/// The page that slides up after Face ID: details, QR code, and nickname editing.
/// "Prescription details" opens the full `ScriptDetailsPage`.
struct QRCodePage: View {
    // Points at the original script in the wallet, so nickname edits show on the card too
    @Binding var script: PrescriptionModel
    /// Called when the script is archived from the QR page
    var onArchive: () -> Void = {}
    @State private var showEdit = false
    @State private var draft = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    CardView(script: script, pillSize: .large)

                    HStack {
                        VStack(alignment: .leading) {
                            Text("PRESCRIBER").font(.caption2).foregroundStyle(Color("TextSupporting"))
                            Text(script.doctor).font(.footnote.bold())
                        }
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text("EXPIRES").font(.caption2).foregroundStyle(Color("TextSupporting"))
                            Text(script.expiry, format: .dateTime.day().month().year())
                                .font(.footnote.bold())
                        }
                    }

                    // Sample QR code (the same for every script for now).
                    // The white border lets scanners find the code, even in dark mode.
                    Image("QRCode_Sarah")
                        .resizable()
                        .scaledToFit()
                        .padding(12)
                        .frame(width: 180, height: 180)
                        .background(.white, in: RoundedRectangle(cornerRadius: 16))
                        .accessibilityLabel("QR code for this script")
                    Text("Show this to your pharmacist")
                        .font(.footnote)
                        .foregroundStyle(Color("TextSupporting"))

                    // A wider teal "Prescription details" button, with the compact
                    // outlined Archive button below it.
                    VStack(spacing: 16) {
                        // Full details: repeats, notes, patient and clinic
                        NavigationLink {
                            ScriptDetailsPage(script: $script)
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "info.circle")
                                    .font(.system(size: 16, weight: .semibold))
                                    .accessibilityHidden(true)
                                Text("Prescription details")
                                    .font(.system(size: 16, weight: .semibold))
                                    .tracking(-0.4)
                            }
                            .frame(width: 208, height: 48)
                            .foregroundStyle(Color.white)
                            .background(Capsule().fill(Color("RemediTeal")))
                        }
                        .buttonStyle(.plain)

                        ArchiveScriptButton(onArchive: onArchive)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
            }
            .background(RemediBackground(baseColor: Color("BackgroundWallet")))
            .navigationTitle("Script")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Colour picker. The card above updates straight away, and so does the card in the wallet
                ToolbarItem(placement: .topBarTrailing) {
                    CardColourMenu(selection: $script.cardColour)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Edit nickname", systemImage: "pencil") {
                        draft = script.nickname
                        showEdit = true
                    }
                }
            }
            .alert("Edit nickname", isPresented: $showEdit) {
                // Placeholder shows the medicine name a blank nickname falls back to
                TextField(script.medication, text: $draft)
                Button("Save") {
                    let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
                    // Blank resets the nickname to the medicine name
                    script.nickname = trimmed.isEmpty ? script.medication : trimmed
                }
                Button("Cancel", role: .cancel) { }
            }
        }
    }
}

#Preview {
    QRCodePage(script: .constant(samplePrescriptions[4]))
}
