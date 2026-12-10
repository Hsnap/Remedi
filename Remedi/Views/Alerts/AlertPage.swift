import SwiftUI

// MARK: - Alert Model

/// One alert, made from a script in the wallet.
private struct RemediAlert: Identifiable {

    /// The script's ID plus the kind of alert, so it stays the same while the app is open
    let id: String
    let title: String
    let message: String
    let date: String
    let icon: String
    let isUrgent: Bool
}

// MARK: - Alert Page

/// The Alerts tab. Builds alerts from the scripts in the wallet, most urgent first:
/// expired and expiring today (Urgent), then expiring soon and Repeat Ready (Other updates).
/// Read / unread is remembered while the app is open.
struct AlertPage: View {

    // Receive prescriptions from the wallet

    let scripts: [PrescriptionModel]

    @State private var readAlertIDs: Set<String> = []

    // MARK: - Theme Colours

    /// Urgent alerts use the app's red
    private let urgent = Color("UrgentRed")

    /// Other updates and the unread dots use the app's teal
    private let accent = Color.remediCrimson

    private let pageBackground = Color("BackgroundGrouped")

    // MARK: - Generate Alerts

    private var alerts: [RemediAlert] {

        var results: [RemediAlert] = []

        let sortedScripts = scripts.sorted {
            $0.daysLeft < $1.daysLeft
        }

        for script in sortedScripts {

            let name = script.nickname.isEmpty
                ? script.medication
                : script.nickname

            let days = script.daysLeft

            let expiryDate = script.expiry.formatted(
                .dateTime.day().month().year()
            )

            let scriptID = script.id.uuidString

            // Expired prescriptions

            if days < 0 {

                results.append(
                    RemediAlert(
                        id: "\(scriptID)-expired",
                        title: "Your prescription has expired",
                        message: "Just letting you know, your \(name) prescription has expired. Reach out to your doctor if you need a new one.",
                        date: "Expired \(expiryDate)",
                        icon: "exclamationmark.circle.fill",
                        isUrgent: true
                    )
                )
            }

            // Prescriptions expiring today

            else if days == 0 {

                results.append(
                    RemediAlert(
                        id: "\(scriptID)-today",
                        title: "Don't forget — expires today!",
                        message: "Your \(name) prescription expires today. Contact your pharmacy if you still need a refill.",
                        date: "Today",
                        icon: "clock.fill",
                        isUrgent: true
                    )
                )
            }

            // Upcoming expiry (same 14 days as the "Expires in X days" pill)

            else if days < PrescriptionModel.expiryWarningDays {

                let remaining = days == 1
                    ? "1 day"
                    : "\(days) days"

                results.append(
                    RemediAlert(
                        id: "\(scriptID)-upcoming",
                        title: "A little reminder!",
                        message: "Your \(name) prescription expires in \(remaining). Remember to organise your refill before then if you need one.",
                        date: "Expires \(expiryDate)",
                        icon: "calendar",
                        isUrgent: false
                    )
                )
            }

            // Repeat ready for collection

            if days > 0 &&
                script.isRepeatReady &&
                script.repeatsLeft > 0 {

                results.append(
                    RemediAlert(
                        id: "\(scriptID)-repeat",
                        title: "Time for a refill!",
                        message: "Your \(name) repeat is ready to collect. Pop into your pharmacy when you're ready.",
                        date: "Repeat available",
                        icon: "checkmark.circle.fill",
                        isUrgent: false
                    )
                )
            }
        }

        return results
    }

    // MARK: - Alert Categories

    private var urgentAlerts: [RemediAlert] {

        alerts.filter { $0.isUrgent }
    }

    private var otherAlerts: [RemediAlert] {

        alerts.filter { !$0.isUrgent }
    }

    private var unreadCount: Int {

        alerts.filter {
            !readAlertIDs.contains($0.id)
        }.count
    }

    // MARK: - Main Interface

    var body: some View {

        VStack(spacing: 0) {

            header

            if alerts.isEmpty {

                emptyState

            } else {

                ScrollView {

                    VStack(
                        alignment: .leading,
                        spacing: 24
                    ) {

                        if !urgentAlerts.isEmpty {

                            alertSection(
                                title: "Urgent",
                                items: urgentAlerts,
                                colour: urgent,
                                icon: "exclamationmark.circle"
                            )
                        }

                        if !otherAlerts.isEmpty {

                            alertSection(
                                title: "Other updates",
                                items: otherAlerts,
                                colour: accent,
                                icon: "bell"
                            )
                        }
                    }
                    .padding(18)
                }
                .scrollIndicators(.hidden)
            }
        }
        .background(RemediBackground(baseColor: pageBackground))
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - Header

    private var header: some View {

        VStack(alignment: .leading, spacing: 8) {

            HStack(alignment: .center) {

                Text("Alerts")
                    .font(.largeTitle.bold())
                    .foregroundStyle(Color("TextPrimary"))

                Spacer()

                if unreadCount > 0 {

                    Text("\(unreadCount) unread")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(accent)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            accent.opacity(0.10),
                            in: Capsule()
                        )
                }
            }

            HStack {

                Text("Your prescription updates")
                    .font(.subheadline)
                    .foregroundStyle(Color("TextSupporting"))

                Spacer()

                if unreadCount > 0 {

                    Button("Mark all as read") {

                        markAllAsRead()
                    }
                    .font(.caption.weight(.medium))
                    .foregroundStyle(accent)
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    // MARK: - Alert Section

    private func alertSection(
        title: String,
        items: [RemediAlert],
        colour: Color,
        icon: String
    ) -> some View {

        VStack(alignment: .leading, spacing: 10) {

            HStack(spacing: 6) {

                Image(systemName: icon)

                Text(title)

                Spacer()

                Text("\(items.count)")
                    .font(.caption)
            }
            .font(.headline)
            .foregroundStyle(colour)

            ForEach(items) { alert in

                alertCard(alert)
            }
        }
    }

    // MARK: - Individual Alert Card

    private func alertCard(
        _ alert: RemediAlert
    ) -> some View {

        let colour = alert.isUrgent ? urgent : accent

        let isUnread = !readAlertIDs.contains(alert.id)

        return Button {

            markAsRead(alert.id)

        } label: {

            HStack(alignment: .top, spacing: 12) {

                Image(systemName: alert.icon)
                    .font(.system(
                        size: 20,
                        weight: .medium
                    ))
                    .foregroundStyle(colour)
                    .frame(width: 44, height: 44)
                    .background(
                        colour.opacity(0.10),
                        in: RoundedRectangle(
                            cornerRadius: 12
                        )
                    )

                VStack(alignment: .leading, spacing: 6) {

                    Text(alert.title)
                        .font(.subheadline.bold())
                        .foregroundStyle(Color("TextPrimary"))

                    Text(alert.message)
                        .font(.subheadline)
                        .foregroundStyle(Color("TextSupporting"))
                        .fixedSize(
                            horizontal: false,
                            vertical: true
                        )

                    Text(alert.date)
                        .font(.caption2)
                        .foregroundStyle(colour)
                }

                Spacer(minLength: 4)

                if isUnread {

                    Circle()
                        .fill(accent)
                        .frame(width: 8, height: 8)
                        .padding(.top, 5)
                }
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .padding(14)
            .background(
                Color.white,
                in: RoundedRectangle(
                    cornerRadius: 18
                )
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // The dot is only visual, so VoiceOver says "Unread" too
        .accessibilityValue(isUnread ? "Unread" : "")
        .accessibilityHint(isUnread ? "Marks this alert as read" : "")
    }

    // MARK: - Mark Alert As Read

    private func markAsRead(_ id: String) {

        withAnimation(.easeInOut(duration: 0.2)) {

            // `insert` also returns whether it was new; that isn't needed here
            _ = readAlertIDs.insert(id)
        }
    }

    // MARK: - Mark All Alerts As Read

    private func markAllAsRead() {

        withAnimation(.easeInOut(duration: 0.2)) {

            readAlertIDs.formUnion(
                alerts.map { $0.id }
            )
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {

        VStack(spacing: 16) {

            Spacer()

            Image(systemName: "bell.badge")
                .font(.system(size: 55))
                .foregroundStyle(accent)
                .frame(width: 100, height: 100)
                .background(
                    accent.opacity(0.08),
                    in: Circle()
                )

            Text("You're all caught up!")
                .font(.title3.bold())
                .foregroundStyle(Color("TextPrimary"))

            Text("Nothing to worry about here. We'll keep you updated with your prescription reminders.")
                .font(.subheadline)
                .foregroundStyle(Color("TextSupporting"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 35)

            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Preview

#Preview("Prescription Alerts") {

    AlertPage(scripts: samplePrescriptions)
}

#Preview("No Alerts") {

    AlertPage(scripts: [])
}
