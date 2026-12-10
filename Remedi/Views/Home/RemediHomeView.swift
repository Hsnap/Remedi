//
//  RemediHomeView.swift
//  AFPExperimentLabStudent
//
//  Created by Andrew Assenso on 3/12/2026.
//

import SwiftUI

// MARK: - Navigation

/// The pages pushed on top of the home screen.
/// `.preview` carries the script that was found, so that page has it from its very first frame.
enum RemediRoute: Hashable {
    // Adding a script
    case enterToken
    case preview(PrescriptionModel)
    // From the Profile tab
    case archive
    case comingSoon(String)
}

// MARK: - Home

/// Owns the state and the add-script flow. Each screen lives in its own file:
/// - `RemediHomePage`        the empty "Add your first script" screen
/// - `RemediEnterTokenPage`  page 2: type the token or scan the QR code
/// - `RemediScriptFoundPage` page 3: nickname, notes, Add to Wallet
/// - `RemediEScriptHelpSheet` / `RemediTokenHelpSheet`  the two help sheets
/// - `RemediSuccessCheckView` the tick animation
/// - `RemediParentView`      the stack/list wallet and shared QR presentation
/// - `ProfilePage`           the Profile tab (Views/Profile/ folder)
/// - `ArchivePage`           archived scripts, from Profile → Script Archive (Views/Profile/ folder)
struct RemediHomeView: View {
    // Starts empty. To open the app with test cards, use `samplePrescriptions.sortedForWallet()` instead.
    @State private var scripts: [PrescriptionModel] = []
    /// Scripts moved out of the wallet, newest first. Shown on the Archive page.
    @State private var archivedScripts: [PrescriptionModel] = []
    private enum AppTab: Hashable {
        case wallet, alerts, profile, add
    }

    @State private var tab: AppTab = .wallet
    @State private var path: [RemediRoute] = []
    @State private var tokenText = ""
    @State private var nickname = ""
    @State private var notes = ""
    @State private var cardColour: CardStyle = .peach
    @State private var showSuccess = false
    @State private var showHelp = false
    @State private var showScanError = false
    @State private var mockIndex = 0
    @State private var isListView = false
    /// Set when a widget link asks for a card. RemediParentView opens it.
    @State private var pendingCardID: UUID?

    var body: some View {
        TabView(selection: $tab) {
            Tab("Wallet", systemImage: "tray.full", value: AppTab.wallet) {
                wallet
            }
            Tab("Alerts", systemImage: "bell", value: AppTab.alerts) {
                NavigationStack {
                    // Alerts are made from the scripts in the wallet (Views/Alerts folder)
                    AlertPage(scripts: scripts)
                }
            }
            Tab("Profile", systemImage: "person", value: AppTab.profile) {
                NavigationStack {
                    ProfilePage()
                        .toolbar(.hidden, for: .navigationBar)
                        .navigationDestination(for: RemediRoute.self) { route in
                            switch route {
                            case .archive:
                                ArchivePage(archivedScripts: $archivedScripts, onRestore: restore)
                            case .comingSoon(let title):
                                ComingSoonPage(title: title)
                            case .enterToken, .preview:
                                EmptyView()
                            }
                        }
                }
            }
            if #available(iOS 27.0, *) {
                Tab("Add", systemImage: "plus", value: AppTab.add, role: .prominent) {
                    Color.clear
                }
            } else {
                Tab("Add", systemImage: "plus", value: AppTab.add) {
                    Color.clear
                }
            }
        }
        .tint(Color("SelectedTab"))
        .onChange(of: tab) { _, selection in
            guard selection == .add else { return }
            // Let the native tab selection finish before returning to the wallet.
            // Changing navigation inside the selection setter can be overwritten by TabView.
            tab = .wallet
            tokenText = ""
            Task { @MainActor in
                await Task.yield()
                path = [.enterToken]
            }
        }
        // Keep the widgets in step with the wallet (add, edit, archive, restore).
        // `initial: true` also syncs on launch, so the widget doesn't show scripts the app no longer has.
        .onChange(of: scripts, initial: true) { _, _ in syncWidgets() }
        // Widget links look like remedi://card/<script id>
        .onOpenURL { url in
            guard url.scheme?.lowercased() == "remedi" else { return }
            let parts = [url.host(), url.lastPathComponent].compactMap { $0 }
            guard let id = parts.compactMap({ UUID(uuidString: $0) }).first else { return }
            path = []           // leave any add-script pages
            showHelp = false
            tab = .wallet       // leave the Alerts or Profile tab
            pendingCardID = id
        }
    }

    private var wallet: some View {
        NavigationStack(path: $path) {
            ZStack {
                RemediParentView(scripts: $scripts, pendingCardID: $pendingCardID,
                                 onArchive: archive, isListView: isListView)

                if scripts.isEmpty {
                    RemediHomePage(onAddScript: startAdding,
                                   onHelp: { showHelp = true })
                        .background(RemediBackground())
                        .transition(.opacity)
                }
            }
            .background(RemediBackground())
            .navigationTitle("My Scripts")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {

                    Button {
                        isListView.toggle()
                    } label: {
                        Image(systemName: isListView ? "rectangle.stack" : "list.bullet")
                    }
                    .accessibilityLabel(isListView ? "Show card stack" : "Show grouped list")
                }
            }
            .navigationDestination(for: RemediRoute.self) { step in
                switch step {
                case .enterToken:
                    RemediEnterTokenPage(tokenText: $tokenText,
                                         onAddScript: { showFoundScript(makeMockScript(tokenText)) },
                                         onScanQR: showScannedScript)
                case .preview(let script):
                    RemediScriptFoundPage(script: script,
                                          nickname: $nickname,
                                          notes: $notes,
                                          cardColour: $cardColour,
                                          onAddToWallet: { addToWallet(script) })
                case .archive:
                    ArchivePage(archivedScripts: $archivedScripts, onRestore: restore)
                case .comingSoon(let title):
                    ComingSoonPage(title: title)
                }
            }
            // Only buzz when the tick appears, not again when it disappears
            .sensoryFeedback(.success, trigger: showSuccess) { _, newValue in
                newValue
            }
        }
        .tint(Color("TextPrimary"))
        .sheet(isPresented: $showHelp) {
            RemediEScriptHelpSheet()
        }
        .alert("Couldn't read this QR code", isPresented: $showScanError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("This QR code isn't a compatible eScript. Check that you're scanning your eScript and try again.")
        }
        .overlay {
            if showSuccess {
                RemediSuccessCheckView()
                    .transition(.opacity)
            }
        }
    }

    // MARK: - Logic

    private func startAdding() {
        tokenText = ""
        path.append(.enterToken)
    }

    /// Shares the scripts with the widgets.
    private func syncWidgets() {
        SharedScriptStore.save(scripts.map { ScriptSnapshot($0) })
    }

    /// The QR code holds the eScript JSON itself. Shows an error if it can't be read.
    private func showScannedScript(_ value: String) {
        do {
            let eScript = try EScript.decode(from: value)
            showFoundScript(PrescriptionModel(eScript: eScript))
        } catch {
            print("=> Couldn't decode eScript: \(error)")
            showScanError = true
        }
    }

    private func showFoundScript(_ found: PrescriptionModel) {
        nickname = ""
        notes = ""
        // Start from the script's own colour (peach unless the data says otherwise)
        cardColour = found.cardColour
        path.append(.preview(found))
    }

    private func addToWallet(_ script: PrescriptionModel) {
        var edited = script
        // Spaces and line breaks only count as blank, so it falls back to the medicine name
        let trimmed = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        edited.nickname = trimmed.isEmpty ? script.medication : trimmed
        edited.cardColour = cardColour
        edited.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        edited.addedDate = Date()
        let finished = edited

        // 1. Show the tick
        withAnimation(.easeIn(duration: 0.2)) { showSuccess = true }

        Task { @MainActor in
            // 2. Hold the tick for a moment, then hide it and go back to the wallet
            try? await Task.sleep(for: .seconds(1.4))
            withAnimation(.easeOut(duration: 0.25)) { showSuccess = false }
            path = []
            tab = .wallet   // in case the + was pressed on the Profile tab

            // 3. Wait for the page to finish sliding away so the card's entrance is visible
            try? await Task.sleep(for: .seconds(0.5))

            // 4. Add the card, sorted so it lands in the right place in the stack
            withAnimation(.wallet) {
                scripts = (scripts + [finished]).sortedForWallet()
            }
        }
    }

    // MARK: - Archive

    /// Moves a script from the wallet to the archive (newest first).
    private func archive(_ script: PrescriptionModel) {
        var archived = script
        archived.archivedDate = Date()
        withAnimation(.wallet) {
            scripts.removeAll { $0.id == script.id }
        }
        archivedScripts.insert(archived, at: 0)
    }

    /// Sends scripts from the archive back to the wallet, sorted into the right place.
    private func restore(_ restored: [PrescriptionModel]) {
        let backInWallet = restored.map { script -> PrescriptionModel in
            var script = script
            script.archivedDate = nil
            return script
        }
        scripts = (scripts + backInWallet).sortedForWallet()
    }

    // Stand-in for a real token lookup (scanning a QR code uses the real eScript instead).
    // Cycles through 5 scripts in order, so testing shows a different pill each time:
    // Expiring today, Repeat Ready, Expires in 5 days, then Active twice. Then it starts again.
    // All start peach (the default), since the card colour has nothing to do with the pill.
    // A new script has all its repeats left, so repeatsTotal matches repeatsLeft.
    private func makeMockScript(_ value: String) -> PrescriptionModel {
        let options: [PrescriptionModel] = [
            PrescriptionModel(medication: "Omeprazole", nickname: "", dosage: "20 mg", doctor: "Dr. Lee",
                              repeatsLeft: 1, repeatsTotal: 1, expiry: .daysFromNow(0)),
            PrescriptionModel(medication: "Atorvastatin", nickname: "", dosage: "20 mg", doctor: "Dr. Huang",
                              repeatsLeft: 3, repeatsTotal: 3, expiry: .daysFromNow(20),
                              isRepeatReady: true),
            PrescriptionModel(medication: "Amoxicillin", nickname: "", dosage: "500 mg", doctor: "Dr. Singh",
                              repeatsLeft: 0, repeatsTotal: 0, expiry: .daysFromNow(5)),
            PrescriptionModel(medication: "Ventolin", nickname: "", dosage: "100 mcg", doctor: "Dr. Patel",
                              repeatsLeft: 2, repeatsTotal: 2, expiry: .daysFromNow(30)),
            PrescriptionModel(medication: "Metformin", nickname: "", dosage: "500 mg", doctor: "Dr. Nguyen",
                              repeatsLeft: 5, repeatsTotal: 5, expiry: .daysFromNow(60))
        ]
        // Hand back this turn's script, then move on to the next one (back to the 1st after the 5th)
        defer { mockIndex = (mockIndex + 1) % options.count }
        return options[mockIndex]
    }
}

#Preview {
    RemediHomeView()
}
