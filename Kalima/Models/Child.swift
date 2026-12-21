import Foundation
import SwiftData

// CloudKit rules: every property has a default (or is optional), no @Attribute(.unique),
// relationships are optional and have an inverse.
@Model
final class Child {
    var name: String = ""
    var motherName: String = ""
    var birthDate: Date = Date()
    var createdAt: Date = Date()

    @Relationship(deleteRule: .cascade, inverse: \WordEntry.child)
    var entries: [WordEntry]? = []

    @Relationship(deleteRule: .cascade, inverse: \DayCompletion.child)
    var completions: [DayCompletion]? = []

    init(name: String, birthDate: Date, motherName: String = "") {
        self.name = name
        self.motherName = motherName
        self.birthDate = birthDate
    }

    /// Age in months (used for the screen subtitle and the therapist summary).
    var ageInMonths: Int {
        Calendar.current.dateComponents([.month], from: birthDate, to: Date()).month ?? 0
    }
}
