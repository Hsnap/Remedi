//
//  RemediWidget.swift
//  AFPExperimentLabStudent
//
//  WIDGET ONLY. The widget's settings, its data, and when it refreshes.
//

import SwiftUI
import WidgetKit

// MARK: - Entry

/// One snapshot in time: the scripts to show, most urgent first.
struct RemediEntry: TimelineEntry {
    let date: Date
    let scripts: [ScriptSnapshot]
}

// MARK: - Provider

struct RemediProvider: TimelineProvider {
    func placeholder(in context: Context) -> RemediEntry {
        let now = Date()
        return RemediEntry(date: now, scripts: mostUrgentFirst(ScriptSnapshot.samples, now: now))
    }

    func getSnapshot(in context: Context, completion: @escaping (RemediEntry) -> Void) {
        let now = Date()
        let saved = SharedScriptStore.load()
        let scripts = (context.isPreview && saved.isEmpty) ? ScriptSnapshot.samples : saved
        completion(RemediEntry(date: now, scripts: mostUrgentFirst(scripts, now: now)))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<RemediEntry>) -> Void) {
        let now = Date()
        let entry = RemediEntry(date: now,
                                scripts: mostUrgentFirst(SharedScriptStore.load(), now: now))

        // "Days left" changes at midnight, so refresh just after it
        let nextRefresh = Calendar.current.nextDate(after: now,
                                                    matching: DateComponents(hour: 0, minute: 5),
                                                    matchingPolicy: .nextTime)
            ?? now.addingTimeInterval(6 * 60 * 60)

        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }

    /// Same order as the app's wallet (`sortedForWallet`), front card first:
    /// by pill (Expired → Expiring today → Expires soon → Repeat Ready → Active), then fewest days left.
    private func mostUrgentFirst(_ scripts: [ScriptSnapshot], now: Date) -> [ScriptSnapshot] {
        scripts.sorted {
            let pill0 = $0.pill(now: now), pill1 = $1.pill(now: now)
            if pill0 != pill1 { return pill0 < pill1 }
            return $0.daysLeft(from: now) < $1.daysLeft(from: now)
        }
    }
}

// MARK: - Widget

struct RemediWidget: Widget {
    let kind = "RemediWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: RemediProvider()) { entry in
            RemediWidgetView(entry: entry)
        }
        .configurationDisplayName("My Scripts")
        .description("See which prescription needs attention next.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular])
        .contentMarginsDisabled()
    }
}
// MARK: - Previews

#Preview("Small", as: .systemSmall) {
    RemediWidget()
} timeline: {
    RemediEntry(date: .now, scripts: ScriptSnapshot.samples.sorted { $0.expiry < $1.expiry })
}

#Preview("Medium", as: .systemMedium) {
    RemediWidget()
} timeline: {
    RemediEntry(date: .now, scripts: ScriptSnapshot.samples.sorted { $0.expiry < $1.expiry })
}

#Preview("Lock screen", as: .accessoryRectangular) {
    RemediWidget()
} timeline: {
    RemediEntry(date: .now, scripts: ScriptSnapshot.samples.sorted { $0.expiry < $1.expiry })
}

#Preview("Empty", as: .systemSmall) {
    RemediWidget()
} timeline: {
    RemediEntry(date: .now, scripts: [])
}

#Preview("Large", as: .systemLarge) {
    RemediWidget()
} timeline: {
    RemediEntry(date: .now, scripts: ScriptSnapshot.samples.sorted { $0.expiry < $1.expiry })
}
