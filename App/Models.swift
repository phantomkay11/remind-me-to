import Foundation
import SwiftData

@Model final class Item {
    var id = UUID()
    var text: String
    var who: String?
    var due: Date?
    var placeName: String?
    var done = false
    var created = Date()

    init(text: String, who: String? = nil, due: Date? = nil, placeName: String? = nil) {
        self.text = text
        self.who = who
        self.due = due
        self.placeName = placeName
    }

    var details: String {
        [due.map { $0.formatted(date: .abbreviated, time: .shortened) },
         placeName.map { "at \($0)" },
         who.map { "with \($0)" }].compactMap { $0 }.joined(separator: " · ")
    }
}

@Model final class Place {
    var name: String
    var latitude: Double
    var longitude: Double

    init(name: String, latitude: Double, longitude: Double) {
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
    }
}
