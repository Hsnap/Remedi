import Foundation

// MARK: - Model

/// One prescription in the wallet.
/// `Hashable` compares every field, so SwiftUI redraws a card as soon as anything on it changes.
struct PrescriptionModel: Identifiable, Hashable {
    let id = UUID()
    let medication: String
    var nickname: String
    let dosage: String
    let doctor: String
    let repeatsLeft: Int
    let repeatsTotal: Int
    let expiry: Date
    /// Set to true when the prescription data says a repeat is ready to collect.
    /// Shows the "Repeat Ready" pill (unless the expiry warning takes over). Defaults to false.
    var isRepeatReady: Bool = false
    /// The card's colour. Fixed for now, so it doesn't change with expiry. Defaults to peach.
    var cardColour: CardStyle = .peach
    /// Everything read from the scanned eScript JSON, kept so other screens can use it later.
    /// `nil` for the sample and mock scripts, which weren't scanned.
    var eScript: EScript? = nil
    /// The user's own notes, typed on "Script found" or the information page.
    var notes: String = ""
    /// When the script was added to Remedi. Shown as "Added to Remedi" on the information page.
    var addedDate: Date = Date()
    /// When the script was moved to the archive. `nil` while it's in the wallet.
    var archivedDate: Date? = nil

    /// Whole days from today until expiry. Negative once the script has expired.
    var daysLeft: Int {
        let cal = Calendar.current
        return cal.dateComponents([.day],
                                  from: cal.startOfDay(for: Date()),
                                  to: cal.startOfDay(for: expiry)).day ?? 0
    }

    /// The prescribed date from the scanned eScript. Scripts without one (mock and sample data)
    /// show 12 months before the expiry instead.
    var prescribedDate: Date {
        eScript?.prescribedDate
            ?? Calendar.current.date(byAdding: .year, value: -1, to: expiry)
            ?? expiry
    }
}

// MARK: - eScript JSON

/// The JSON inside an eScript QR code (`remedi.escript.v1`), with the same names and nesting.
/// Fields the screens show are required, so a QR code without them is rejected.
/// The rest are optional, so a script missing one of them still scans.
struct EScript: Decodable, Hashable {
    let schema: String?
    let mock: Bool?
    let tokenId: String?
    let medication: Medication
    let repeats: Repeats
    /// `"repeatReady": true` shows the "Repeat Ready" pill. Treated as false when it's missing.
    let repeatReady: Bool?
    let patient: Patient?
    let prescriber: Prescriber
    let clinic: Clinic?
    let prescribedDate: Date?
    let lastDispensedDate: Date?
    let expiryDate: Date

    struct Medication: Decodable, Hashable {
        let name: String
        let form: String?
        let strength: String
        /// How to take it, e.g. "Apply 1 patch twice weekly".
        let dosage: String?
        let quantity: Int?
    }

    struct Repeats: Decodable, Hashable {
        let total: Int
        let remaining: Int
    }

    struct Patient: Decodable, Hashable {
        let name: String?
        let age: Int?
        let dateOfBirth: Date?
    }

    struct Prescriber: Decodable, Hashable {
        let name: String
    }

    struct Clinic: Decodable, Hashable {
        let name: String?
    }

    /// Reads the JSON text from a QR code. Throws if it isn't a compatible eScript.
    static func decode(from json: String) throws -> EScript {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .formatted(dateFormatter)
        return try decoder.decode(EScript.self, from: Data(json.utf8))
    }

    /// Dates in the JSON look like "2027-09-15". They're read as midnight in the phone's
    /// time zone, so `daysLeft` counts whole days the same way it does for other scripts.
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}

extension PrescriptionModel {
    /// Builds a script from a scanned eScript, filling in the fields the screens already show.
    /// The card's title reads "name strength", e.g. "Estradiol 50 mcg/24 hr".
    init(eScript: EScript) {
        self.init(medication: eScript.medication.name,
                  nickname: "",
                  dosage: eScript.medication.strength,
                  doctor: eScript.prescriber.name,
                  repeatsLeft: eScript.repeats.remaining,
                  repeatsTotal: eScript.repeats.total,
                  expiry: eScript.expiryDate,
                  isRepeatReady: eScript.repeatReady ?? false,
                  eScript: eScript)
    }
}

extension [PrescriptionModel] {
    /// Wallet order, arranged by pill. From the back of the stack to the front:
    /// Active, Repeat Ready, Expires in X days, Expiring today, Expired.
    /// Cards with the same pill are ordered by days left, soonest at the front.
    func sortedForWallet() -> [PrescriptionModel] {
        sorted {
            if $0.pillStatus != $1.pillStatus {
                return $0.pillStatus < $1.pillStatus
            }
            return $0.daysLeft > $1.daysLeft
        }
    }
}

extension Date {
    /// A date this many days from today, e.g. `.daysFromNow(120)`. Negative numbers give past dates.
    static func daysFromNow(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: Date()) ?? Date()
    }
}

// MARK: - Sample data

let samplePrescriptions: [PrescriptionModel] = [
    PrescriptionModel(medication: "Omeprazole", nickname: "Tummy Healers 😩", dosage: "20 mg",
                 doctor: "Dr. Lee", repeatsLeft: 4, repeatsTotal: 5, expiry: .daysFromNow(120)),
    PrescriptionModel(medication: "Sertraline", nickname: "Anti-Sadman 🤺", dosage: "50 mg",
                 doctor: "Dr. Brown", repeatsLeft: 5, repeatsTotal: 6, expiry: .daysFromNow(80),
                 cardColour: .lime),
    PrescriptionModel(medication: "Ventolin", nickname: "Asthma 😯", dosage: "100 mcg",
                 doctor: "Dr. Patel", repeatsLeft: 2, repeatsTotal: 3, expiry: .daysFromNow(45),
                 cardColour: .yellow),
    PrescriptionModel(medication: "Metoprolol", nickname: "Cardiovascular ❤️‍🩹", dosage: "50 mg",
                 doctor: "Dr. Chen", repeatsLeft: 2, repeatsTotal: 4, expiry: .daysFromNow(20),
                 isRepeatReady: true, cardColour: .peach),
    PrescriptionModel(medication: "Atorvastatin", nickname: "Cholesterol 🥩", dosage: "20 mg",
                 doctor: "Dr. Huang", repeatsLeft: 1, repeatsTotal: 3, expiry: .daysFromNow(3),
                 cardColour: .blue)
]
