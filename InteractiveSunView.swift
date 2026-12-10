import SwiftUI

struct InteractiveSunView: View {
    @Bindable var weatherManager: TrailWeatherManager
    @State private var isSpinning = false
    @State private var pulseScale: CGFloat = 1.0
    @State private var tapCount = 0

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 16) {
                // Tappable Interactive Sun Button
                Button {
                    tapCount += 1
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.55)) {
                        isSpinning.toggle()
                        pulseScale = 1.15
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        withAnimation(.spring()) { pulseScale = 1.0 }
                    }
                    weatherManager.requestAndFetchWeather()
                } label: {
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [.yellow.opacity(0.45), .orange.opacity(0.05)],
                                    center: .center,
                                    startRadius: 10,
                                    endRadius: 48
                                )
                            )
                            .frame(width: 84, height: 84)
                            .scaleEffect(pulseScale)

                        Image(systemName: weatherManager.symbolName)
                            .font(.system(size: 40, weight: .semibold))
                            .symbolRenderingMode(.multicolor)
                            .symbolEffect(.bounce, value: tapCount)
                            .rotationEffect(.degrees(isSpinning ? 180 : 0))
                    }
                }
                .buttonStyle(.plain)
                .sensoryFeedback(.impact(flexibility: .soft), trigger: tapCount)
                .accessibilityLabel("Check trail weather")

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(weatherManager.cityName)
                            .font(.headline)
                        Spacer()
                        Text(weatherManager.temperatureText)
                            .font(.title2.bold())
                            .foregroundStyle(.orange)
                    }

                    Text(weatherManager.conditionText)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Text("Tap the sun for live trail forecast")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.orange)
                }
            }

            // Conversational Trail Advice Bubble
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "figure.hiking")
                    .foregroundStyle(.green)
                    .padding(.top, 2)
                Text(weatherManager.hikerAdvice)
                    .font(.footnote)
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
            }
            .padding(12)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.secondarySystemBackground))
        )
    }
}
