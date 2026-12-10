import SwiftUI

/// Text-based status badges shared by the stack, list, QR, and details pages.
struct PillView: View {
    enum Size {
        case small, large
    }

    let script: PrescriptionModel
    var size: Size = .small

    private var label: String {
        if script.archivedDate != nil { return "Archived" }
        switch script.pillStatus {
        case .expired: return "Expired"
        case .expiringToday: return "Expiring today"
        case .expiresSoon:
            return script.daysLeft == 1 ? "Expires in 1 day" : "Expires in \(script.daysLeft) days"
        case .repeatReady: return "Repeat Ready"
        case .active: return "Active"
        }
    }

    private var isExpiry: Bool {
        script.archivedDate == nil &&
            (script.pillStatus == .expired || script.pillStatus == .expiringToday || script.pillStatus == .expiresSoon)
    }

    private var fill: Color {
        if script.archivedDate != nil { return Color("ArchivedCard") }
        if isExpiry { return Color("Surface") }
        return Color(script.pillStatus == .repeatReady ? "RepeatBlue" : "SuccessGreen")
    }

    private var ink: Color {
        if script.archivedDate != nil { return Color("TextPrimary") }
        return isExpiry ? Color("ExpiryText") : .white
    }

    var body: some View {
        Text(label)
            .font(size == .small ? .footnote : .subheadline)
            // Bold so the status is easier to read
            .fontWeight(.bold)
            .foregroundStyle(ink)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, size == .small ? 10 : 12)
            .padding(.vertical, size == .small ? 4 : 6)
            .background(fill, in: Capsule())
            .overlay {
                Capsule()
                    .stroke(isExpiry ? Color("ExpiryBorder") : Color.clear, lineWidth: 1.5)
            }
            .accessibilityLabel(label)
    }
}

#Preview {
    VStack {
        ForEach(samplePrescriptions) { PillView(script: $0) }
    }
}
