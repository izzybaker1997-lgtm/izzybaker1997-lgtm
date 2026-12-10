import SwiftUI
import SwiftData

struct AddHikeSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let currentWeatherSummary: String

    @State private var trailName = ""
    @State private var locationName = ""
    @State private var distanceMiles = 3.2
    @State private var elevationGain = 450
    @State private var selectedEmoji = "🌲"
    @State private var notes = ""

    private let trailMoods = ["🌲", "⛰️", "☀️", "🦌", "🥾", "🌊"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Trail Details") {
                    TextField("Trail Name (e.g., Wildcat Peak Loop)", text: $trailName)
                    TextField("Park or Region", text: $locationName)
                }

                Section("Metrics") {
                    HStack {
                        Text("Distance")
                        Spacer()
                        TextField("Miles", value: $distanceMiles, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Text("mi")
                    }
                    Stepper("Elevation Gain: \(elevationGain) ft", value: $elevationGain, in: 0...10000, step: 50)
                }

                Section("Vibe & Field Notes") {
                    Picker("Trail Vibe", selection: $selectedEmoji) {
                        ForEach(trailMoods, id: \.self) { emoji in
                            Text(emoji).tag(emoji)
                        }
                    }
                    .pickerStyle(.segmented)

                    TextField("Wildlife spotted, trail conditions, gear notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Log New Hike")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let entry = HikeEntry(
                            trailName: trailName.isEmpty ? "Unnamed Trail" : trailName,
                            locationName: locationName.isEmpty ? "Local Ridge" : locationName,
                            distanceMiles: distanceMiles,
                            elevationGainFeet: elevationGain,
                            moodEmoji: selectedEmoji,
                            notes: notes,
                            weatherSnapshot: currentWeatherSummary
                        )
                        modelContext.insert(entry)
                        dismiss()
                    }
                    .disabled(trailName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
