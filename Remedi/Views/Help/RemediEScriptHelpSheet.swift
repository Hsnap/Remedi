//
//  RemediEScriptHelpSheet.swift
//  AFPExperimentLabStudent
//

import SwiftUI

// MARK: - How do I find my eScript? sheet

/// Opens from "How do I find my eScript?" on the home screen.
/// Explains that the doctor sends a message, with a mock of that message.
struct RemediEScriptHelpSheet: View {
    @Environment(\.dismiss) private var dismiss
    private let crimson = Color.remediCrimson

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    VStack(alignment: .leading, spacing: 20) {
                        step(icon: "message.fill",
                             title: "Check your SMS or email",
                             detail: "When your doctor issues an eScript, they send a message to your phone or email.")
                        step(icon: "text.viewfinder",
                             title: "Find your token ID",
                             detail: "It's a code made of letters and numbers, like 2KJ8 4T9P 7XQ1.")
                        step(icon: "qrcode.viewfinder",
                             title: "Type it in or scan the QR code",
                             detail: "Enter the token ID in Remedi, or tap Scan QR code and point your camera at the code in the message.")
                    }

                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "questionmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(crimson)
                        Text("Can't find it? Check your junk or spam folder, or ask your doctor or pharmacy to send it again.")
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
            .navigationTitle("Finding your eScript")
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
    RemediEScriptHelpSheet()
}
