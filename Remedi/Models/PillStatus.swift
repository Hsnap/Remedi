import Foundation

// MARK: - Pill status

/// The status shown in a card's pill. The wallet arranges cards by this.
enum PillStatus: Int, Comparable {
    // The numbers set the stack order: lower sits further back, higher sits at the front
    case active = 0         // "Active"
    case repeatReady = 1    // "Repeat Ready"
    case expiresSoon = 2    // "Expires in X days"
    case expiringToday = 3  // "Expiring today"
    case expired = 4        // "Expired"

    static func < (lhs: PillStatus, rhs: PillStatus) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

extension PrescriptionModel {
    /// The expiry warning starts when fewer than this many days are left.
    static let expiryWarningDays = 14

    /// Which pill this script shows. Checked from top to bottom; the first match wins.
    var pillStatus: PillStatus {
        if daysLeft < 0 { return .expired }
        if daysLeft == 0 { return .expiringToday }
        // The expiry warning comes first, even if a repeat is ready
        if daysLeft < Self.expiryWarningDays { return .expiresSoon }
        if isRepeatReady { return .repeatReady }
        // No repeats, used-up repeats, or nothing to report yet
        return .active
    }
}
