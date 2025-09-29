import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Расширенная структура загрузки

struct BorgataLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var rotateBackground = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Animated modern gradient background (no images)
                AngularGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.06, green: 0.65, blue: 1.00), // sky blue
                        Color(red: 0.49, green: 0.23, blue: 0.93), // purple
                        Color(red: 0.93, green: 0.28, blue: 0.60), // pink
                        Color(red: 0.02, green: 0.71, blue: 0.82), // cyan
                    ]),
                    center: .center
                )
                .blur(radius: 80)
                .opacity(0.9)
                .ignoresSafeArea()
                .rotationEffect(.degrees(rotateBackground ? 360 : 0))
                .animation(.linear(duration: 18).repeatForever(autoreverses: false), value: rotateBackground)
                .onAppear { rotateBackground = true }

                // Content
                VStack(spacing: 24) {
                    BorgataCircularProgressWheel(value: progress)
                        .frame(width: min(geo.size.width, geo.size.height) * 0.32,
                               height: min(geo.size.width, geo.size.height) * 0.32)

                    VStack(spacing: 6) {
                        Text("Loading \(progressPercentage)%")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.3), radius: 4, y: 2)
                        Text("Please wait…")
                            .font(.system(size: 15, weight: .regular))
                            .foregroundColor(.white.opacity(0.85))
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}

// MARK: - Circular Progress Wheel

struct BorgataCircularProgressWheel: View {
    let value: Double
    @State private var spin = false

    private var clampedValue: Double { min(max(value, 0.0), 1.0) }

    var body: some View {
        ZStack {
            // Background track
            Circle()
                .stroke(
                    AngularGradient(
                        colors: [Color.white.opacity(0.08), Color.white.opacity(0.22)],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 12, lineCap: .round)
                )
                .shadow(color: .black.opacity(0.35), radius: 10, y: 6)

            // Progress arc
            Circle()
                .trim(from: 0.0, to: max(0.02, clampedValue))
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.06, green: 0.65, blue: 1.00),
                            Color(red: 0.49, green: 0.23, blue: 0.93),
                            Color(red: 0.93, green: 0.28, blue: 0.60),
                            Color(red: 0.02, green: 0.71, blue: 0.82),
                        ]),
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 12, lineCap: .round, lineJoin: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: Color.white.opacity(0.25), radius: 6)

            // Shimmer segment (decorative)
            Circle()
                .trim(from: 0.0, to: 0.22)
                .stroke(
                    AngularGradient(
                        colors: [Color.white.opacity(0.9), Color.white.opacity(0.0)],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                )
                .rotationEffect(.degrees(spin ? 360 : 0))
                .animation(.linear(duration: 1.2).repeatForever(autoreverses: false), value: spin)
        }
        .onAppear { spin = true }
    }
}

// MARK: - Превью

#Preview("Vertical") {
    BorgataLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    BorgataLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}
