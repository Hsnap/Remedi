//
//  RemediTokenHelpSheet.swift
//  AFPExperimentLabStudent
//

import SwiftUI

// MARK: - Where do I find my token? sheet

/// Opens from "Where do I find my token?" on the Enter token ID page.
/// Focuses on the token ID printed under the QR code, with a mock of an opened eScript.
struct RemediTokenHelpSheet: View {
    @Environment(\.dismiss) private var dismiss
    private let crimson = Color.remediCrimson

    private var dashed: StrokeStyle {
        StrokeStyle(lineWidth: 1.5, dash: [5, 4])
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Your token ID is a short code of letters and numbers that links your eScript to Remedi.")
                        .font(.body)
                        .foregroundStyle(Color("TextSupporting"))


                    VStack(alignment: .leading, spacing: 20) {
                        step(icon: "link",
                             title: "Open your eScript",
                             detail: "Tap the link in the SMS or email you were sent to open your eScript.")
                        step(icon: "qrcode",
                             title: "Look under the QR code",
                             detail: "Your token ID is printed directly beneath the QR code, in groups of letters and numbers like 2KJ8 4T9P 7XQ1.")
                        step(icon: "doc.on.clipboard",
                             title: "Paste or type it into Remedi",
                             detail: "Tap Paste to drop it into the Token ID box, or type it in. You can also tap Scan QR code instead.")
                    }

                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "magnifyingglass.circle.fill")
                            .font(.title3)
                            .foregroundStyle(crimson)
                        Text("Not under the QR code? Check the text of the message itself, or a printed copy if you were given one. Still stuck? Ask your doctor or pharmacy to send your eScript again.")
                            .font(.subheadline)
                            .foregroundStyle(Color("TextSupporting"))
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(crimson.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
                }
                .padding(20)
            }
            .background(RemediBackground())
            .navigationTitle("Finding your token ID")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .tint(Color("TextPrimary"))
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }


    private func step(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(crimson)
                .frame(width: 44, height: 44)
                .background(Circle().fill(crimson.opacity(0.12)))
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(Color("TextSupporting"))
            }
        }
    }
}

#Preview {
    RemediTokenHelpSheet()
}
