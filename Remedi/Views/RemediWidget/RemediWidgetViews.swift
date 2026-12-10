//
//  RemediWidgetViews.swift
//  AFPExperimentLabStudent
//
//  WIDGET ONLY. What each widget size looks like.
//  Also needs CardStyle.swift, Palette.swift and the app's Assets.xcassets in the widget target.
//

import SwiftUI
import WidgetKit

// MARK: - Shared shape values

enum WidgetShape {
    /// Approximate corner radius of an iPhone widget.
    static let outerRadius: CGFloat = 24
    /// Gap between the widget's edge and the rows (also the gap between rows).
    static let mediumInset: CGFloat = 8
    /// Concentric: outer radius minus the gap.
    static var mediumRowRadius: CGFloat { outerRadius - mediumInset }
}

// MARK: - Status pill (same look as the pills on the cards in the app)

struct StatusPill: View {
    let script: ScriptSnapshot
    let now: Date
    var font: Font = .caption.weight(.semibold)

    private enum Kind { case urgent, repeatReady, active }

    /// Same rules as `statusLabel(now:)`, so the colour always matches the words.
    private var kind: Kind {
        switch script.pill(now: now) {
        case .expired, .expiringToday, .expiresSoon: return .urgent
        case .repeatReady: return .repeatReady
        case .active: return .active
        }
    }

    // Same colours as PillView in the app
    private var fill: Color {
        switch kind {
        case .urgent:      return Palette.surface
        case .repeatReady: return Palette.repeatBlue
        case .active:      return Palette.successGreen
        }
    }

    private var textColour: Color {
        kind == .urgent ? Palette.expiryText : .white
    }

    var body: some View {
        Text(script.statusLabel(now: now))
            .font(font)
            .foregroundStyle(textColour)
            .lineLimit(1)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Capsule().fill(fill))
            .overlay(Capsule().stroke(kind == .urgent ? Palette.expiryBorder : .clear, lineWidth: 1.5))
            .fixedSize()    // the pill keeps its full width; the nickname shrinks instead
    }
}

// MARK: - Picks the layout for the widget's size

struct RemediWidgetView: View {
    let entry: RemediEntry
    @Environment(\.widgetFamily) private var family

    /// Margins are turned off in RemediWidget.swift, so each size sets its own.
    private var contentPadding: CGFloat {
        switch family {
        case .systemSmall:  return 16
        case .systemMedium: return WidgetShape.mediumInset
        case .systemLarge:  return 12      // new
        default:            return 0
        }
    }

    var body: some View {
        Group {
            if let script = entry.scripts.first {
                switch family {
                case .systemSmall:
                    SmallScriptView(script: script, now: entry.date)
                case .systemMedium:
                    MediumScriptsView(
                        scripts: Array(entry.scripts.prefix(3)),
                        now: entry.date
                    )
                case .systemLarge:
                    LargeScriptsView(
                        scripts: Array(entry.scripts.prefix(5)),
                        now: entry.date
                    )
                default:
                    LockScreenScriptView(script: script, now: entry.date)
                }
            } else {
                EmptyWidgetView()
            }
        }
        .padding(contentPadding)
        .containerBackground(for: .widget) { background }
    }

    /// The small widget takes the colour of its card, like in the app.
    @ViewBuilder
    private var background: some View {
        if family == .systemSmall, let script = entry.scripts.first {
            script.cardBackground(now: entry.date)
        } else if family == .systemMedium || family == .systemLarge {
            Color(.systemGroupedBackground)
        } else {
            Color.clear
        }
    }
}

// MARK: - Small: the most urgent script

struct SmallScriptView: View {
    let script: ScriptSnapshot
    let now: Date

    var body: some View {
        let days = script.daysLeft(from: now)
        let ink = Palette.cardText

        VStack(alignment: .leading, spacing: 2) {
            Text(script.nickname)
                .font(.headline)
                .lineLimit(2)

            Spacer(minLength: 0)

            Text(days < 0 ? "Expired" : "\(days)")
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.6)
                .lineLimit(1)

            if days >= 0 {
                Text(days == 1 ? "day left" : "days left")
                    .font(.subheadline)
            }

            Text(script.repeatsLabel)
                .font(.caption)
                .opacity(0.8)
        }
        .foregroundStyle(ink)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Medium: the three most urgent scripts

struct MediumScriptsView: View {
    let scripts: [ScriptSnapshot]
    let now: Date

    // Fewer scripts = more room = bigger text
    private var nameFont: Font {
        switch scripts.count {
        case 1:  return .title.weight(.bold)
        case 2:  return .title3.weight(.semibold)
        default: return .subheadline.weight(.semibold)
        }
    }

    private var statusFont: Font {
        switch scripts.count {
        case 1:  return .title3.weight(.semibold)
        case 2:  return .subheadline.weight(.semibold)
        default: return .caption.weight(.semibold)
        }
    }

    var body: some View {
        VStack(spacing: WidgetShape.mediumInset) {      // was: spacing: 8
            
            ForEach(scripts) { script in
                let ink = Palette.cardText
                let fill = script.cardBackground(now: now)

                Link(destination: script.deepLink) {
                    Group {
                        if scripts.count == 1 {
                            // One script: stacked, like the small widget
                            VStack(alignment: .leading, spacing: 2) {
                                Text(script.nickname)
                                    .font(nameFont)
                                    .lineLimit(2)
                                    .minimumScaleFactor(0.7)
                                Spacer(minLength: 0)
                                // was: Text(script.statusLabel(now: now)).font(statusFont)
                                StatusPill(script: script, now: now, font: statusFont)
                                Text(script.repeatsLabel)
                                    .font(.subheadline)
                                    .opacity(0.8)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        } else {
                            // Two or three scripts: name on the left, status on the right
                            HStack {
                                Text(script.nickname)
                                    .font(nameFont)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                                Spacer(minLength: 8)
                                // was: Text(script.statusLabel(now: now)).font(statusFont).lineLimit(1).minimumScaleFactor(0.7)
                                StatusPill(script: script, now: now, font: statusFont)
                            }
                        }
                    }
                    .foregroundStyle(ink)
                    .padding(.horizontal, 15)
                    .padding(.vertical, scripts.count == 1 ? 14 : 0)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(
                        fill,
                        in: RoundedRectangle(cornerRadius: WidgetShape.mediumRowRadius, style: .continuous)
                    )
                    
                }
            }
        }
    }
}

// MARK: - Large: title plus the five most urgent scripts

struct LargeScriptsView: View {
    let scripts: [ScriptSnapshot]
    let now: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("My Scripts")
                .font(.title2.weight(.bold))
                .padding(.horizontal, 4)

            VStack(spacing: 8) {
                ForEach(scripts) { script in
                    let ink = Palette.cardText
                let fill = script.cardBackground(now: now)

                    Link(destination: script.deepLink) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(script.nickname)
                                    .font(.headline)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                                Text(script.repeatsLabel)
                                    .font(.caption)
                                    .opacity(0.8)
                            }
                            Spacer(minLength: 8)
                            // was: Text(script.statusLabel(now: now)).font(.subheadline.weight(.semibold))...
                            StatusPill(script: script, now: now, font: .subheadline.weight(.semibold))
                        }
                        .foregroundStyle(ink)
                        .padding(.horizontal, 15)
                        .frame(maxWidth: .infinity, maxHeight: 72)
                        .frame(maxHeight: .infinity)
                        .background(
                            fill,
                            in: RoundedRectangle(cornerRadius: 12)
                        )
                    }
                }
            }

            Spacer(minLength: 0)
        }
    }
}

// MARK: - Lock screen: one line of status

struct LockScreenScriptView: View {
    let script: ScriptSnapshot
    let now: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Label(script.nickname, systemImage: "cross.case.fill")
                .font(.headline)
                .lineLimit(1)
            Text(script.statusLabel(now: now))
                .font(.caption)
            Text(script.repeatsLabel)
                .font(.caption2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // Hidden while the phone is locked, if the person has chosen to hide sensitive content
        .privacySensitive()
    }
}

// MARK: - Nothing added yet

struct EmptyWidgetView: View {
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: "cross.case")
                .font(.title2)
            Text("No scripts yet")
                .font(.headline)
            Text("Open Remedi to add one.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
    }
}

// MARK: - Wording shared by the widgets

extension ScriptSnapshot {
    /// The short status shown on widgets. Same words as the pills on the cards in the app.
    func statusLabel(now: Date) -> String {
        let days = daysLeft(from: now)
        switch pill(now: now) {
        case .expired:       return "Expired"
        case .expiringToday: return "Expiring today"
        case .expiresSoon:   return days == 1 ? "Expires in 1 day" : "Expires in \(days) days"
        case .repeatReady:   return "Repeat Ready"
        case .active:        return "Active"
        }
    }

    var repeatsLabel: String {
        repeatsLeft == 1 ? "1 repeat left" : "\(repeatsLeft) repeats left"
    }
}
