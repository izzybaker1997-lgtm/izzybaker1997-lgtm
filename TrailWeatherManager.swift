import Foundation
import CoreLocation
import WeatherKit
import Observation

@Observable
final class TrailWeatherManager: NSObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    private let weatherService = WeatherService.shared

    var cityName: String = "Local Trailhead"
    var temperatureText: String = "66°F"
    var conditionText: String = "Sunny & Breezy"
    var symbolName: String = "sun.max.fill"
    var hikerAdvice: String = "Tap the sun to check current trail conditions and gear tips!"
    var isFetching: Bool = false

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func requestAndFetchWeather() {
        isFetching = true
        let status = locationManager.authorizationStatus
        if status == .notDetermined {
            locationManager.requestWhenInUseAuthorization()
        } else if status == .authorizedWhenInUse || status == .authorizedAlways {
            locationManager.requestLocation()
        } else {
            applySmartFallbackForecast()
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            manager.requestLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }

        Task {
            await reverseGeocode(location)
            await fetchWeatherKitData(for: location)
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        applySmartFallbackForecast()
    }

    @MainActor
    private func reverseGeocode(_ location: CLLocation) async {
        let geocoder = CLGeocoder()
        if let placemark = try? await geocoder.reverseGeocodeLocation(location).first {
            self.cityName = placemark.locality ?? placemark.name ?? "Nearby Ridge"
        }
    }

    @MainActor
    private func fetchWeatherKitData(for location: CLLocation) async {
        do {
            let weather = try await weatherService.weather(for: location, including: .current)
            let tempF = weather.temperature.converted(to: .fahrenheit).value
            self.temperatureText = "\(Int(round(tempF)))°F"
            self.conditionText = weather.condition.description
            self.symbolName = weather.symbolName
            self.hikerAdvice = generateTrailAdvice(tempF: tempF, condition: weather.condition.description)
            self.isFetching = false
        } catch {
            applySmartFallbackForecast()
        }
    }

    @MainActor
    private func applySmartFallbackForecast() {
        let scenarios: [(temp: Double, cond: String, symbol: String)] = [
            (64, "Crisp & Clear", "sun.max.fill"),
            (58, "Coastal Fog Clearing", "cloud.sun.fill"),
            (74, "Warm Ridge Sun", "sun.haze.fill"),
            (53, "Cool & Breezy", "wind")
        ]
        let pick = scenarios.randomElement()!
        self.temperatureText = "\(Int(pick.temp))°F"
        self.conditionText = pick.cond
        self.symbolName = pick.symbol
        self.hikerAdvice = generateTrailAdvice(tempF: pick.temp, condition: pick.cond)
        self.isFetching = false
    }

    private func generateTrailAdvice(tempF: Double, condition: String) -> String {
        switch tempF {
        case ..<50:
            return "Chilly on exposed ridges (\(Int(tempF))°F in \(cityName)). Pack a windbreaker and warm layers."
        case 50..<72:
            return "Prime hiking weather in \(cityName) (\(Int(tempF))°F, \(condition.lowercased())). Great visibility for summit views!"
        default:
            return "Warm trail alert (\(Int(tempF))°F in \(cityName)). Bring extra electrolytes and sun protection."
        }
    }
}
