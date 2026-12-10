import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \HikeEntry.date, order: .reverse) private var hikes: [HikeEntry]

    @State private var weatherManager = TrailWeatherManager()
    @State private var showingAddSheet = false

    private var totalMiles: Double {
        hikes.reduce(0) { $0 + $1.distanceMiles }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    InteractiveSunView(weatherManager: weatherManager)

                    // Quick Stats Strip
                    HStack(spacing: 12) {
                        StatBadge(title: "Total Hikes", value: "\(hikes.count)", icon: "map.fill", color: .green)
                        StatBadge(title: "Total Miles", value: String(format: "%.1f mi", totalMiles), icon: "shoeprints.fill", color: .brown)
                    }

                    // Hike Log Cards
                    if hikes.isEmpty {
                        ContentUnavailableView(
                            "No Trails Logged Yet",
                            systemImage: "mountain.2.fill",
                            description: Text("Tap + to record your first adventure or tap the sun above to scout the weather.")
                        )
                        .padding(.top, 24)
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(hikes) { hike in
                                HikeCardView(hike: hike)
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            modelContext.delete(hike)
                                        } label: {
                                            Label("Delete Hike", systemImage: "trash")
                                        }
                                    }
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("TrailPulse")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.green)
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddHikeSheet(currentWeatherSummary: "\(weatherManager.conditionText) • \(weatherManager.temperatureText)")
            }
        }
    }
}

struct StatBadge: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
            VStack(alignment: .leading) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.headline)
            }
            Spacer()
        }
        .padding(12)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
    }
}

struct HikeCardView: View {
    let hike: HikeEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(hike.moodEmoji)
                    .font(.title2)
                VStack(alignment: .leading) {
                    Text(hike.trailName)
                        .font(.headline)
                    Text(hike.locationName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(hike.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 16) {
                Label(String(format: "%.1f mi", hike.distanceMiles), systemImage: "point.topleft.down.curvedto.point.bottomright.up")
                Label("\(hike.elevationGainFeet) ft", systemImage: "arrow.up.right")
                Spacer()
                Text(hike.weatherSnapshot)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(.orange.opacity(0.15), in: Capsule())
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(.secondary)

            if !hike.notes.isEmpty {
                Text(hike.notes)
                    .font(.subheadline)
                    .padding(.top, 2)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}
