import Foundation
import SwiftData

@Model
final class HikeEntry {
    var id: UUID
    var trailName: String
    var locationName: String
    var distanceMiles: Double
    var elevationGainFeet: Int
    var date: Date
    var moodEmoji: String
    var notes: String
    var weatherSnapshot: String

    init(
        trailName: String,
        locationName: String,
        distanceMiles: Double,
        elevationGainFeet: Int,
        date: Date = .now,
        moodEmoji: String = "🌲",
        notes: String = "",
        weatherSnapshot: String = "Clear • 68°F"
    ) {
        self.id = UUID()
        self.trailName = trailName
        self.locationName = locationName
        self.distanceMiles = distanceMiles
        self.elevationGainFeet = elevationGainFeet
        self.date = date
        self.moodEmoji = moodEmoji
        self.notes = notes
        self.weatherSnapshot = weatherSnapshot
    }
}
