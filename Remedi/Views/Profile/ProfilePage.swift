import SwiftUI

/// The Profile tab. Shown by `RemediHomeView` when the Profile tab is selected.
/// It sits inside the home screen's navigation stack, and the home screen shows the tab bar,
/// so this page has neither of its own. Its rows open pages through `RemediRoute`.
struct ProfilePage: View {

    // MARK: - Theme Colours

    private let accent = Color.remediCrimson

    private let pageBackground = Color("BackgroundGrouped")

    // MARK: - State Variables

    @State private var showLogout = false
    @State private var showDelete = false

    // MARK: - Main Interface

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 24) {

                // Page Title

                Text("Profile")
                    .font(.largeTitle.bold())
                    .foregroundStyle(Color("TextPrimary"))

                // Account Information

                accountCard

                // Profile Settings

                settingsCard

                // Account Actions

                actionsCard

            }
            .padding(18)
        }
        .background(RemediBackground(baseColor: pageBackground))

        // Logout Confirmation

        .alert("Log out?", isPresented: $showLogout) {

            Button("Cancel", role: .cancel) { }

            Button("Log out", role: .destructive) {
                // Add logout functionality here
            }

        } message: {

            Text("Are you sure you want to log out?")
        }

        // Delete Account Confirmation

        .alert("Delete account?", isPresented: $showDelete) {

            Button("Cancel", role: .cancel) { }

            Button("Delete", role: .destructive) {
                // Add account deletion functionality here
            }

        } message: {

            Text("Are you sure you want to delete your account?")
        }
    }

    // MARK: - Account Card

    private var accountCard: some View {

        NavigationLink(value: RemediRoute.comingSoon("Account Information")) {

            HStack(spacing: 12) {

                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 52))
                    .foregroundStyle(accent)

                VStack(alignment: .leading, spacing: 4) {

                    Text("Sarah Parker")
                        .font(.headline)
                        .foregroundStyle(Color("TextPrimary"))

                    Text("Account info, settings")
                        .font(.caption)
                        .foregroundStyle(Color("TextSupporting"))
                }

                Spacer()
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(
                Color.white,
                in: RoundedRectangle(cornerRadius: 22)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Settings Card

    private var settingsCard: some View {

        VStack(spacing: 0) {

            settingsRow("Script Archive")

            Divider()

            settingsRow("Your Activity")

            Divider()

            settingsRow("Notification")

            Divider()

            settingsRow("Link ASL")

            Divider()

            settingsRow("About")
        }
        .padding(.horizontal, 18)
        .background(
            Color.white,
            in: RoundedRectangle(cornerRadius: 24)
        )
    }

    // MARK: - Reusable Settings Row

    private func settingsRow(_ title: String) -> some View {

        // "Script Archive" opens the real Archive page. The rest are "Coming soon" for now.
        NavigationLink(value: title == "Script Archive"
                       ? RemediRoute.archive
                       : RemediRoute.comingSoon(title)) {

            HStack {

                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color("TextPrimary"))

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color("TextSupporting"))
            }
            .padding(.vertical, 17)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Account Actions

    private var actionsCard: some View {

        VStack(spacing: 0) {

            NavigationLink(value: RemediRoute.comingSoon("Add account")) {

                HStack {

                    Text("Add account")
                        .foregroundStyle(Color("SelectedTab"))

                    Spacer()
                }
                .padding(.vertical, 17)
            }

            Divider()

            Button {

                showLogout = true

            } label: {

                HStack {

                    Text("Log out")
                        .foregroundStyle(Color("DestructiveRed"))

                    Spacer()
                }
                .padding(.vertical, 17)
            }

            Divider()

            Button {

                showDelete = true

            } label: {

                HStack {

                    Text("Delete account")
                        .foregroundStyle(Color("DestructiveRed"))

                    Spacer()
                }
                .padding(.vertical, 17)
            }
        }
        .font(.subheadline.weight(.medium))
        .buttonStyle(.plain)
        .padding(.horizontal, 18)
        .background(
            Color.white,
            in: RoundedRectangle(cornerRadius: 24)
        )
    }

}

// MARK: - Temporary Destination Screen

/// The "Coming soon" page for Profile rows that aren't built yet.
/// Opened by `RemediHomeView` for `RemediRoute.comingSoon(title)`.
struct ComingSoonPage: View {

    let title: String

    var body: some View {

        VStack(spacing: 20) {

            Image(systemName: "person.text.rectangle")
                .font(.system(size: 60))
                .foregroundStyle(Color.remediCrimson)

            Text(title)
                .font(.title.bold())
                .foregroundStyle(Color("TextPrimary"))

            Text("Coming soon")
                .foregroundStyle(Color("TextSupporting"))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(RemediBackground())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Xcode Preview

#Preview {
    NavigationStack {
        ProfilePage()
            .navigationDestination(for: RemediRoute.self) { route in
                if case .comingSoon(let title) = route { ComingSoonPage(title: title) }
            }
    }
}

