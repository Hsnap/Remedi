//
//  ScriptSnapshot.swift
//  AFPExperimentLabStudent
//
//  SHARED FILE: tick BOTH the app target and the widget target in Target Membership.
//

import Foundation
import WidgetKit
import SwiftUI

// MARK: - Snapshot

/// A small, privacy-friendly copy of a prescription that the app shares with its widgets.
/// It deliberately leaves out the medicine name, dosage, doctor and QR code,
/// because widgets can be seen without Face ID.
struct ScriptSnapshot: Codable, Identifiable {
    let id: UUID
    var nickname: String
    var repeatsLeft: Int
    var repeatsTotal: Int
    var expiry: Date
    /// The card's colour, stored as its case name (e.g. "peach"). Optional so older saved data still loads.
    var colourName: String?
    /// Whether the prescription data says a repeat is ready. Optional so older saved data still loads.
    var isRepeatReady: Bool? = nil

    /// The card colour the person picked in the app. Falls back to peach (the app's default) if it can't be found,
    /// e.g. "coral" saved before the red card colour was removed.
    var style: CardStyle {
        CardStyle.allCases.first { String(describing: $0) == colourName } ?? .peach
    }
    var deepLink: URL { URL(string: "remedi://card/\(id.uuidString)")! }

    /// Whole days from `now` until expiry. Negative once the script has expired.
    func daysLeft(from now: Date = Date()) -> Int {
        let cal = Calendar.current
        return cal.dateComponents([.day],
                                  from: cal.startOfDay(for: now),
                                  to: cal.startOfDay(for: expiry)).day ?? 0
    }
}

// MARK: - Pill status (mirrors PillStatus.swift in the app)

/// Listed most urgent first. The numbers give the widget's order (lower comes first).
enum WidgetPill: Int, Comparable {
    case expired, expiringToday, expiresSoon, repeatReady, active

    static func < (lhs: WidgetPill, rhs: WidgetPill) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

extension ScriptSnapshot {
    /// Same rules as `PrescriptionModel.pillStatus`. Keep the 14 in step with `expiryWarningDays`.
    func pill(now: Date) -> WidgetPill {
        let days = daysLeft(from: now)
        if days < 0 { return .expired }
        if days == 0 { return .expiringToday }
        if days < 14 { return .expiresSoon }
        if isRepeatReady == true { return .repeatReady }
        return .active
    }
}

extension ScriptSnapshot {
    /// Shown in widget previews and the widget gallery.
    static let samples: [ScriptSnapshot] = [
        ScriptSnapshot(id: UUID(), nickname: "Cholesterol 🥩", repeatsLeft: 1, repeatsTotal: 3, expiry: .inDays(3), colourName: "yellow"),
        ScriptSnapshot(id: UUID(), nickname: "Cardiovascular ❤️‍🩹", repeatsLeft: 2, repeatsTotal: 4, expiry: .inDays(20), colourName: "lime"),
        ScriptSnapshot(id: UUID(), nickname: "Asthma 😯", repeatsLeft: 2, repeatsTotal: 3, expiry: .inDays(45), colourName: "blue")
    ]
}

private extension Date {
    static func inDays(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: Date()) ?? Date()
    }
}

// MARK: - Shared storage

/// Lets the app and the widget share the snapshots through an App Group.
enum SharedScriptStore {
    /// Must match the App Group added in Signing & Capabilities, on BOTH the app and the widget target.
    static let appGroupID = "group.com.hasnapriyazpersonalteam.remedi"

    private static let key = "scriptSnapshots"

    /// Saves the scripts and asks the widgets to redraw.
    static func save(_ scripts: [ScriptSnapshot]) {
        guard let defaults = UserDefaults(suiteName: appGroupID),
              let data = try? JSONEncoder().encode(scripts) else { return }
        defaults.set(data, forKey: key)
        WidgetCenter.shared.reloadAllTimelines()
    }

    static func load() -> [ScriptSnapshot] {
        guard let defaults = UserDefaults(suiteName: appGroupID),
              let data = defaults.data(forKey: key),
              let scripts = try? JSONDecoder().decode([ScriptSnapshot].self, from: data) else { return [] }
        return scripts
    }
}

extension ScriptSnapshot {
    /// Same rule as the app: the card is always the colour the person picked.
    /// The team hasn't decided yet whether the status should set the colour instead.
    func cardBackground(now: Date) -> Color {
        style.background
    }
}
