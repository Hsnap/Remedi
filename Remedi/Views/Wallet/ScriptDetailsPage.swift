import SwiftUI

/// Full details of one prescription. Opened with "Prescription details" on the QR page.
/// Shows the real script, so nickname and notes changes are kept on it.
struct ScriptDetailsPage: View {

    /// The script in the wallet, so edits here show on the card too
    @Binding var script: PrescriptionModel

    @State private var showEdit = false
    @State private var draft = ""

    @Environment(\.dismiss) private var dismiss

    private let background = Color("BackgroundGrouped")

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 26) {

                header

                medicationTitle

                repeatsCard

                notesCard

                prescriptionCard

                patientCard
            }
            .padding(16)
        }
        .background(RemediBackground(baseColor: background))
        .toolbar(.hidden, for: .navigationBar)

        .alert("Edit nickname", isPresented: $showEdit) {

            // Placeholder shows the medicine name a blank nickname falls back to
            TextField(script.medication, text: $draft)

            Button("Save") {

                let trimmed = draft.trimmingCharacters(
                    in: .whitespacesAndNewlines
                )

                // Blank resets the nickname to the medicine name, like the rest of the app
                script.nickname = trimmed.isEmpty ? script.medication : trimmed
            }

            Button("Cancel", role: .cancel) { }
        }

    }

    // MARK: - Header

    private var header: some View {

        HStack {

            Button {
                dismiss()
            } label: {

                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(Color("TextPrimary"))
                    .frame(width: 44, height: 44)
                    .background(.white, in: Circle())
            }

            .accessibilityLabel("Back")

            Spacer()

            Button {

                draft = script.nickname
                showEdit = true

            } label: {

                Image(systemName: "pencil")
                    .font(.system(size: 17))
                    .foregroundStyle(Color("TextPrimary"))
                    .frame(width: 40, height: 40)
                    .background(.white, in: Circle())
            }
            .accessibilityLabel("Edit nickname")
        }
    }

    // MARK: - Medication Title

    private var medicationTitle: some View {

        VStack(alignment: .leading, spacing: 10) {

            VStack(alignment: .leading, spacing: 2) {

                Text(script.nickname)
                    .font(.largeTitle.bold())

                Text("\(script.medication) \(script.dosage)")
                    .font(.largeTitle.bold())
            }

            if let token = script.eScript?.tokenId, !token.isEmpty {
                ShareLink(item: token) {
                    Label(token, systemImage: "doc.on.doc")
                        .font(.subheadline)
                        .foregroundStyle(Color("TextMetadata"))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Share token ID")
            }

            // The same pill as the card (Active, Repeat Ready, Expires in X days…)
            PillView(script: script, size: .large)
        }
    }

    // MARK: - Prescription Repeats

    private var repeatsCard: some View {

        PrescriptionRepeatsCard(total: script.repeatsTotal, remaining: script.repeatsLeft)
    }

    // MARK: - Notes

    private var notesCard: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("Notes")
                .font(.subheadline.weight(.semibold))

            TextField(
                "Enter Notes Here...",
                text: $script.notes,
                axis: .vertical
            )
            .font(.subheadline)
            .lineLimit(1...5)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            .white,
            in: RoundedRectangle(cornerRadius: 22)
        )
    }

    // MARK: - Prescription Information

    private var prescriptionCard: some View {

        // Expiry first, with a red warning icon, then the prescription date and the dosage
        VStack(alignment: .leading, spacing: 0) {

            informationRow(
                title: "Expiry Date",
                symbol: "exclamationmark.circle.fill",
                value: fullDate(script.expiry),
                symbolColor: Color("DestructiveRed")
            )

            Divider()

            informationRow(
                title: "Prescription Date",
                symbol: "calendar.circle.fill",
                value: fullDate(script.prescribedDate)
            )

            Divider()

            informationRow(
                title: "Dosage / Strength",
                symbol: "cross.case.fill",
                value: script.dosage
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            .white,
            in: RoundedRectangle(cornerRadius: 26)
        )
    }

    /// One row: an icon, then the title (semibold) above the value (regular).
    private func informationRow(
        title: String,
        symbol: String,
        value: String,
        symbolColor: Color = Color("TextPrimary")
    ) -> some View {

        HStack(alignment: .center, spacing: 18) {

            Image(systemName: symbol)
                .font(.system(size: 28, weight: .medium))
                .foregroundStyle(symbolColor)
                .frame(width: 32, height: 32)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {

                Text(title)
                    .font(.body.weight(.semibold))

                Text(value)
                    .font(.body.weight(.regular))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(Color("TextPrimary"))
        .padding(.horizontal, 8)
        .padding(.vertical, 16)
    }

    // MARK: - Patient Information

    private var patientCard: some View {

        VStack(spacing: 0) {

            // Patient, clinic and last dispensed only come from a scanned eScript.
            // Typed-token and sample scripts show "Not provided".
            patientRow(
                title: "Patient Name",
                value: script.eScript?.patient?.name ?? notProvided
            )

            Divider()

            patientRow(
                title: "Prescriber",
                value: script.doctor
            )

            Divider()

            patientRow(
                title: "Clinic",
                value: script.eScript?.clinic?.name ?? notProvided
            )

            Divider()

            patientRow(
                title: "Last Dispensed",
                value: script.eScript?.lastDispensedDate.map(formatted) ?? notProvided
            )

            Divider()

            patientRow(
                title: "Added to Remedi",
                value: formatted(script.addedDate)
            )
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 4)
        .background(
            .white,
            in: RoundedRectangle(cornerRadius: 26)
        )
    }

    private func patientRow(
        title: String,
        value: String
    ) -> some View {

        HStack(alignment: .top) {

            Text(title)
                .font(.body.weight(.medium))

            Spacer()

            Text(value)
                .font(.body)
                .foregroundStyle(Color("TextMetadata"))
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 14)
    }

    // MARK: - Formatting

    private let notProvided = "Not provided"

    /// Dates look like "16 Oct 2026" (in the phone's own language and order).
    private func formatted(_ date: Date) -> String {
        date.formatted(.dateTime.day().month().year())
    }

    /// Dates with the full month name, like "16 October 2026" (in the phone's own language and order).
    /// Used for the Prescription Date and Expiry Date.
    private func fullDate(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.wide).year())
    }
}

#Preview {
    @Previewable @State var script = samplePrescriptions[3]
    NavigationStack {
        ScriptDetailsPage(script: $script)
    }
    .preferredColorScheme(.light)
}


private struct PrescriptionRepeatsCard: View {
    let total: Int
    let remaining: Int
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var repeatCount: Int { max(total, 0) }
    private var remainingCount: Int { min(max(remaining, 0), repeatCount) }

    /// Icons get smaller as the number of repeats grows, so up to 5 fit in one row
    private var iconWidth: CGFloat {
        switch repeatCount {
        case 1...3: return 40
        case 4: return 34
        default: return 28
        }
    }

    /// Label size for the number of repeats, at the default text size
    private var labelSize: CGFloat {
        repeatCount >= 5 ? 13 : (repeatCount == 4 ? 14 : 15)
    }

    /// Up to 5 per row. At the largest (accessibility) text sizes, up to 3, so the bigger labels fit.
    private var columnCount: Int {
        min(repeatCount, dynamicTypeSize.isAccessibilitySize ? 3 : 5)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Prescription Repeats")
                Spacer()
                Text("\(remainingCount)/\(repeatCount) Left")
            }
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 24)

            if repeatCount == 0 {
                Text("No repeats")
                    .font(.subheadline)
                    .foregroundStyle(Color("TextSupporting"))
                    .padding(.horizontal, 24)
            } else {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0, alignment: .top),
                                         count: columnCount),
                          spacing: 16) {
                    // Used repeats first, then the ones still available
                    ForEach(0..<repeatCount, id: \.self) { index in
                        RepeatIllustration(isUsed: index < repeatCount - remainingCount,
                                           iconWidth: iconWidth,
                                           labelSize: labelSize)
                    }
                }
                .padding(.horizontal, 8)
            }
        }
        .padding(.vertical, 24)
        .background(Color("Surface"), in: RoundedRectangle(cornerRadius: 28))
    }
}

private struct RepeatIllustration: View {
    let isUsed: Bool
    let iconWidth: CGFloat
    let labelSize: CGFloat
    /// 1 at the default text size. Grows (or shrinks) with the person's text size setting,
    /// so the icon and label scale with it.
    @ScaledMetric(relativeTo: .subheadline) private var textScale: CGFloat = 1

    var body: some View {
        VStack(spacing: 10) {
            // Both images are 292 x 289 pixels: the icon at the top and a label baked in below.
            // Show only the icon part; the label is real text underneath.
            Image(isUsed ? "UsedRepeat" : "UnusedRepeat")
                .renderingMode(.original)
                .resizable()
                .scaledToFit()
                .frame(width: iconWidth * textScale * 292 / 132,
                       height: iconWidth * textScale * 289 / 132)
                .frame(width: iconWidth * textScale,
                       height: iconWidth * textScale * 168 / 132,
                       alignment: .top)
                .clipped()
                .accessibilityHidden(true)

            Text(isUsed ? "Used" : "Not Used")
                .font(.system(size: labelSize * textScale, weight: .semibold))
                .foregroundStyle(Color("TextPrimary"))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, alignment: .top)
        // VoiceOver reads each one as a single item
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isUsed ? "Used repeat" : "Not used repeat")
    }
}
