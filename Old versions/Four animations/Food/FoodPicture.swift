import SwiftUI

/// A food drawing whose parts each play their move when `trigger` changes.
struct FoodPicture: View {
    let food: Food
    let trigger: Int
    var slow = false

    var body: some View {
        ZStack {
            ForEach(food.parts, id: \.name) { part in
                Image("\(food.rawValue)/\(part.name)")
                    .resizable()
                    .modifier(Kick(move: part.move, trigger: trigger, slow: slow))
                    .modifier(Kick(move: part.rides, trigger: trigger, slow: slow))
            }
        }
        .accessibilityHidden(true)
    }
}

/// Plays a move. It starts and ends at rest, and peaks at exactly the amounts in the move.
private struct Kick: ViewModifier {
    let move: Move
    let trigger: Int
    let slow: Bool

    func body(content: Content) -> some View {
        if move.isStill {
            content
        } else {
            let move = move
            let time = slow ? SlowMotion.factor : 1
            content.keyframeAnimator(initialValue: 0.0, trigger: trigger) { view, amount in
                view
                    .scaleEffect(x: 1 - move.stretch * amount * 0.6, y: 1 + move.stretch * amount, anchor: move.pivot)
                    .rotationEffect(.degrees(move.spin * amount), anchor: move.pivot)
                    .offset(x: move.hop.width * amount, y: move.hop.height * amount)
            } keyframes: { _ in
                KeyframeTrack {
                    LinearKeyframe(0, duration: max(0.01, move.after * time))
                    SpringKeyframe(
                        0,
                        duration: 2.4 * time,
                        spring: Spring(duration: move.spring.duration * time, bounce: move.spring.bounce),
                        startVelocity: startSpeed / time
                    )
                }
            }
        }
    }

    /// The push that makes this spring peak at 1 before it settles back to 0.
    private var startSpeed: Double {
        let damping = min(max(move.spring.dampingRatio, 0.05), 0.95)
        let frequency = 2 * Double.pi / move.spring.duration
        return frequency * exp(damping * acos(damping) / (1 - damping * damping).squareRoot())
    }
}
