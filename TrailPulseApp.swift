import SwiftUI
import SwiftData

@main
struct TrailPulseApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: HikeEntry.self)
    }
}
