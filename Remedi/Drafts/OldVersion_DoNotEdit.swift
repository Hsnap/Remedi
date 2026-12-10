// DRAFT #1, kept for reference only. Not used by the app.
// The live code is in Models/, Views/ and Helpers/.
// `#if false` switches everything below off. To use it again, delete the
// `#if false` line here and the `#endif` line at the bottom.
#if false

import LocalAuthentication
import SwiftUI

// MARK: - Model

struct WalletScript: Identifiable {
    let id = UUID()
    let medication: String
    var nickname: String
    let dosage: String
    let doctor: String
    let repeatsLeft: Int
    let repeatsTotal: Int
    let expiry: Date

    var daysLeft: Int {
        let cal = Calendar.current
        return cal.dateComponents([.day],
                                  from: cal.startOfDay(for: Date()),
                                  to: cal.startOfDay(for: expiry)).day ?? 0
    }
}

let sampleWalletScripts: [WalletScript] = [
    WalletScript(medication: "Omeprazole", nickname: "Tummy Healers 😩", dosage: "20 mg",
                 doctor: "Dr. Lee", repeatsLeft: 4, repeatsTotal: 5,
                 expiry: Date().addingTimeInterval(60 * 60 * 24 * 120)),
    WalletScript(medication: "Sertraline", nickname: "Anti-Sadman 🤺", dosage: "50 mg",
                 doctor: "Dr. Brown", repeatsLeft: 5, repeatsTotal: 6,
                 expiry: Date().addingTimeInterval(60 * 60 * 24 * 80)),
    WalletScript(medication: "Ventolin", nickname: "Asthma 😯", dosage: "100 mcg",
                 doctor: "Dr. Patel", repeatsLeft: 2, repeatsTotal: 3,
                 expiry: Date().addingTimeInterval(60 * 60 * 24 * 45)),
    WalletScript(medication: "Metoprolol", nickname: "Cardiovascular ❤️‍🩹", dosage: "50 mg",
                 doctor: "Dr. Chen", repeatsLeft: 2, repeatsTotal: 4,
                 expiry: Date().addingTimeInterval(60 * 60 * 24 * 20)),
    WalletScript(medication: "Atorvastatin", nickname: "Cholesterol 🥩", dosage: "20 mg",
                 doctor: "Dr. Huang", repeatsLeft: 1, repeatsTotal: 3,
                 expiry: Date().addingTimeInterval(60 * 60 * 24 * 3))
]

// MARK: - Urgency colours

enum WalletUrgency {
    case critical, high, medium, low, minimal

    init(daysLeft: Int) {
        switch daysLeft {
        case ...7:  self = .critical   // red
        case ...30: self = .high       // orange
        case ...60: self = .medium     // teal
        case ...90: self = .low        // green
        default:    self = .minimal    // indigo
        }
    }

    var background: Color {
        switch self {
        case .critical: return Color(red: 0.69, green: 0.19, blue: 0.15)
        case .high:     return Color(red: 0.83, green: 0.57, blue: 0.22)
        case .medium:   return Color(red: 0.20, green: 0.52, blue: 0.45)
        case .low:      return Color(red: 0.36, green: 0.55, blue: 0.28)
        case .minimal:  return Color(red: 0.40, green: 0.42, blue: 0.75)
        }
    }

    var text: Color { .white }

    var pillFill: Color {
        switch self {
        case .critical: return Color(red: 1.0, green: 0.91, blue: 0.91)
        case .high:     return Color(red: 1.0, green: 0.95, blue: 0.85)
        default:        return .white.opacity(0.25)
        }
    }

    var pillText: Color {
        switch self {
        case .critical: return Color(red: 0.69, green: 0.19, blue: 0.15)
        case .high:     return Color(red: 0.55, green: 0.33, blue: 0.08)
        default:        return .white
        }
    }
}

// MARK: - Card

struct WalletCardView: View {
    let script: WalletScript

    private var urgency: WalletUrgency { WalletUrgency(daysLeft: script.daysLeft) }

    
    /// This is my documentation
    private var pillLabel: String {
        switch urgency {
        case .critical:
            if script.daysLeft < 0 {
                return "Expired"
            } else if script.daysLeft == 0 {
                return "Expires today"
            } else if script.daysLeft == 1 {
                return "Expires in 1 day"
            } else {
                return "Expires in \(script.daysLeft) days"
            }
        case .high:
            if script.repeatsLeft > 0 {
                return "Repeat Ready"
            } else {
                return "Expires in \(script.daysLeft) days"
            }
        default:
            return "Active"
        }
    }
    
//PROGRESS BAR
    
    /// This is how to use this function blah blah
    private var progress: Double {
        guard script.repeatsTotal > 0 else { return 0 }
        return Double(script.repeatsLeft) / Double(script.repeatsTotal)
    }

    private var repeatsLabel: String {
        script.repeatsLeft == 1 ? "1 repeat left" : "\(script.repeatsLeft) repeats left"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(script.nickname)
                    .font(.title3.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 8)
                Text(pillLabel)
                    .font(.caption.bold())
                    .foregroundStyle(urgency.pillText)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(urgency.pillFill))
                    .overlay(Capsule().stroke(urgency.pillText, lineWidth: 1.5))
            }

            Text("\(script.medication) \(script.dosage)")
                .font(.subheadline)

            Spacer()

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(urgency.text.opacity(0.2))
                    Capsule()
                        .fill(urgency.text.opacity(0.6))
                        .frame(width: geo.size.width * progress)
                }
            }
            .frame(height: 10)

            Text(repeatsLabel)
                .font(.footnote)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .foregroundStyle(urgency.text)
        .padding(20)
        .frame(height: 200)
        .background(urgency.background.opacity(0.80), in: RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.4), radius: 8, x: 0, y: -4)
        // VoiceOver reads the whole card as one item instead of each text separately
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Sheet

struct WalletDetailSheet: View {
    @Binding var script: WalletScript
    @State private var showEdit = false
    @State private var draft = """
        
        Line 1
        Lien 2 
        Line 3
        """

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                WalletCardView(script: script)

                HStack {
                    VStack(alignment: .leading) {
                        Text("PRESCRIBER").font(.caption2).foregroundStyle(.secondary)
                        Text(script.doctor).font(.footnote.bold())
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text("EXPIRES").font(.caption2).foregroundStyle(.secondary)
                        Text(script.expiry, format: .dateTime.day().month().year())
                            .font(.footnote.bold())
                    }
                }

                Image(systemName: "qrcode")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 180, height: 180)
                Text("Show this to your pharmacist")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding()
            .navigationTitle("Script")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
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

// MARK: - Wallet

struct ScriptWalletFinalView: View {
    // Least urgent first (back), most urgent last (front of the stack)
    @State private var scripts = sampleWalletScripts.sorted { $0.daysLeft > $1.daysLeft }
    @State private var selectedID: WalletScript.ID?
    @State private var detailScript: WalletScript?

    private let cardHeight: CGFloat = 200

    var body: some View {
        NavigationStack {
            ScrollView {
                ZStack(alignment: .top) {
                    ForEach(Array(scripts.enumerated()), id: \.element.id) { index, script in
                        let base = yOffset(for: script, index: index)

                        WalletCardView(script: script)
                            .visualEffect { content, proxy in
                                let scroll = proxy.frame(in: .scrollView).minY
                                let top = base + scroll
                                let progress = min(max(-top, 0) / 200, 1)
                                let lag = -scroll * 0.12 * CGFloat(index)

                                return content
                                    .offset(y: base + lag)
                                    .scaleEffect(1 - progress * 0.1, anchor: .top)
                                    .rotation3DEffect(.degrees(-progress * 12),
                                                      axis: (x: 1, y: 0, z: 0),
                                                      anchor: .top,
                                                      perspective: 0.3)
                                    .opacity(1 - progress * 0.3)
                            }
                            .zIndex(selectedID == script.id ? 100 : Double(index))
                            .onTapGesture { handleTap(on: script) }
                            // Announce the card as a button and say what tapping it will do
                            .accessibilityAddTraits(.isButton)
                            .accessibilityHint(selectedID == script.id
                                               ? "Verifies it's you, then shows the script details."
                                               : "Brings this script to the front.")
                            .accessibilityAction { handleTap(on: script) }
                    }
                }
                .frame(height: stackHeight + 300, alignment: .top)
                .padding()
                .background {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                                selectedID = nil
                            }
                        }
                }
            }
            .navigationTitle("My Scripts")
            // Re-sort when the day changes (e.g. midnight) so the most urgent card stays at the front.
            // If the app is in the background at midnight, iOS delivers this when it comes back.
            .task {
                for await _ in NotificationCenter.default.notifications(named: UIApplication.significantTimeChangeNotification) {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                        scripts.sort { $0.daysLeft > $1.daysLeft }
                    }
                }
            }
            // Only buzz when a card is selected or the sheet opens, not when they're cleared
            .sensoryFeedback(.impact(weight: .medium), trigger: selectedID) { _, newValue in
                newValue != nil
            }
            .sensoryFeedback(.success, trigger: detailScript?.id) { _, newValue in
                newValue != nil
            }
            .sheet(item: $detailScript, onDismiss: {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                    selectedID = nil
                }
            }) { script in
                if let index = scripts.firstIndex(where: { $0.id == script.id }) {
                    WalletDetailSheet(script: $scripts[index])
                        .presentationDetents([.large])
                }
            }
        }
    }

    /// First tap lifts the card; tapping the lifted card unlocks it.
    private func handleTap(on script: WalletScript) {
        if selectedID == script.id {
            authenticateThenShow(script)
        } else {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                selectedID = script.id
            }
        }
    }

    private func authenticateThenShow(_ script: WalletScript) {
        let context = LAContext()
        var error: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else { return }

        Task { @MainActor in
            do {
                let success = try await context.evaluatePolicy(
                    .deviceOwnerAuthentication,
                    localizedReason: "Verify it's you to view this script"
                )
                if success { detailScript = script }
            } catch {
                // Cancelled or failed: the sheet stays closed
            }
        }
    }

    private func yOffset(for script: WalletScript, index: Int) -> CGFloat {
        guard let selectedID else { return CGFloat(index) * 70 }
        if script.id == selectedID { return 0 }
        let others = scripts.filter { $0.id != selectedID }
        let rank = others.firstIndex { $0.id == script.id } ?? 0
        return 320 + CGFloat(rank) * 60
    }

    private var stackHeight: CGFloat {
        let n = CGFloat(scripts.count)
        if selectedID == nil { return cardHeight + (n - 1) * 70 }
        return 320 + max(n - 2, 0) * 60 + cardHeight
    }
}

// MARK: - Previews

#Preview("Wallet") {
    ScriptWalletFinalView()
}

#Preview("Sheet") {
    WalletDetailSheet(script: .constant(sampleWalletScripts[4]))
}

#endif


