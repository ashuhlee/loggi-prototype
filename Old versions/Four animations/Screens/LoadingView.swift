import SwiftUI

/// The page people see while their meal is being estimated. The toast bounces each food on its head,
/// and every food flips over into the next one.
struct LoadingView: View {
    var slow = false
    /// Stops the estimate and goes back to Type it.
    let cancel: () -> Void

    /// Seconds for one bounce.
    static let bounceTime = 0.72

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.sheetBottomInset) private var bottomInset
    @State private var start = Date.now

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                TimelineView(.animation(paused: reduceMotion)) { time in
                    let seconds = time.date.timeIntervalSince(start) / (slow ? SlowMotion.factor : 1)
                    BouncingToast(bounces: reduceMotion ? 0 : max(0, seconds) / Self.bounceTime)
                }
                .accessibilityHidden(true)

                Text("Estimating your meal")
                    .font(.system(size: 22, weight: .semibold))
                    .padding(.top, 28)
                Text(MealItem.typed)
                    .font(.system(size: 17))
                    .foregroundStyle(Color.softInk)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 300)
                    .padding(.top, 8)
                if reduceMotion { ProgressView().padding(.top, 20) }
            }
            .padding(.top, 40)
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            WideButton(action: cancel) { Text("Cancel") }
                .padding(.horizontal, 24)
                .padding(.bottom, bottomInset + 2)
        }
        .foregroundStyle(Color.ink)
        .buttonStyle(.plain)
    }
}

/// The toast at one moment. `bounces` counts up by one with every bounce.
private struct BouncingToast: View {
    let bounces: Double

    private let size: CGFloat = 152
    private let height: CGFloat = 104
    private let foods = MealItem.sample.map(\.emoji)

    var body: some View {
        let progress = bounces.truncatingRemainder(dividingBy: 1)
        let up = 4 * progress * (1 - progress) // 0 on the head, 1 at the top
        let flip = min(1, max(0, (progress - 0.3) / 0.4)) // Turns over near the top
        let food = Int(bounces) + (flip < 0.5 ? 0 : 1)
        // Squashes when the food lands, then wobbles back.
        let squash = bounces < 1 ? 0 : 0.075 * exp(-7 * progress) * cos(progress * 16)

        ZStack(alignment: .bottom) {
            ZStack {
                Image("Buddy/toast").resizable()
                Image("Buddy/toast-face").resizable()
                    .offset(y: -3.5 * up) // Looks up at the food
            }
            .frame(width: size, height: size)
            .scaleEffect(x: 1 + squash * 0.7, y: 1 - squash, anchor: UnitPoint(x: 0.5, y: 0.86))

            Text(foods[food % foods.count])
                .font(.system(size: 52))
                .scaleEffect(x: abs(cos(flip * .pi)))
                .rotationEffect(.degrees(sin(progress * .pi) * 10))
                .offset(x: 9, y: -size * 0.74 + squash * 60 - height * up)
        }
        .frame(width: 220, height: size * 0.86 + height + 50, alignment: .bottom)
    }
}

#Preview {
    LoadingView(cancel: {})
}
