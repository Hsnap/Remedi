//
//  RemediBottomBar.swift
//  AFPExperimentLabStudent
//

import SwiftUI

/// The tabs in the bottom bar. Alert has no page yet.
enum RemediTab {
    case wallet, alert, profile
}

/// The floating tab bar (Wallet, Alert, Profile) and the round add button beside it.
/// Legacy view retained for reference; the app uses the native TabView in RemediHomeView.
struct RemediBottomBar: View {
    @Binding var selection: RemediTab
    var onAdd: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 0) {
                tabItem("Wallet", icon: "tray.full.fill", tab: .wallet)
                tabItem("Alert", icon: "bell", tab: nil)   // no page yet, so it does nothing
                tabItem("Profile", icon: "person", tab: .profile)
            }
            .padding(6)
            .background(.regularMaterial, in: Capsule())
            .shadow(color: .black.opacity(0.08), radius: 8, y: 2)

            Button {
                onAdd()
            } label: {
                Image(systemName: "plus")
                    .font(.title2)
                    .foregroundStyle(Color("TextPrimary"))
                    .frame(width: 60, height: 60)
                    .background(.regularMaterial, in: Circle())
                    .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
            }
            .buttonStyle(.plain)
            // Without this, VoiceOver would only say "Add" (the symbol's name)
            .accessibilityLabel("Add a script")
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 4)
    }

    /// One tab. `tab` is nil for tabs that don't have a page yet.
    private func tabItem(_ title: String, icon: String, tab: RemediTab?) -> some View {
        let selected = tab == selection
        return Button {
            if let tab {
                withAnimation(.easeInOut(duration: 0.2)) { selection = tab }
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.title3)
                Text(title)
                    .font(.caption2.weight(.semibold))
            }
            .foregroundStyle(selected ? Color("SelectedTab") : Color("UnselectedTab"))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(Capsule().fill(selected ? Color("TextPrimary").opacity(0.08) : Color.clear))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var tab = RemediTab.wallet
    RemediBottomBar(selection: $tab, onAdd: {})
}
