import SwiftUI

/// What comes up over Type it when Look right? is a full page: the loading page first, if there is one,
/// and then Look right? slides in from the right.
///
/// In the real app, this is a `.fullScreenCover`, with a NavigationStack inside for the slide.
struct EstimatePage: View {
    let food: Food
    let loads: Bool
    var slow = false
    /// Closes everything and goes to Today.
    let close: () -> Void
    /// Goes back to Type it.
    let edit: () -> Void

    @State private var isReady = false
    @State private var hasLanded = false

    /// How long the pretend estimate takes, in seconds. Long enough for each food to bounce once.
    private let loadingTime = LoadingView.bounceTime * 4

    /// Measured from Apple's own page slide.
    private var slide: Animation {
        .interpolatingSpring(mass: 1, stiffness: 600, damping: 53).speed(slow ? 1 / SlowMotion.factor : 1)
    }

    var body: some View {
        if loads {
            GeometryReader { screen in
                ZStack {
                    LoadingView(slow: slow, cancel: edit)
                        .overlay { Color.black.opacity(isReady ? 0.13 : 0) }
                        .offset(x: isReady ? -screen.size.width * 0.3 : 0)
                        .allowsHitTesting(!isReady)
                        .accessibilityHidden(isReady)

                    if isReady {
                        LookRightView(food: food, slow: slow, foodWait: 0, close: close, edit: edit)
                            .background { SlidingCard(corner: hasLanded ? 0 : 55) }
                            .geometryGroup()
                            .transition(.move(edge: .trailing))
                    }
                }
            }
            .task {
                try? await Task.sleep(for: .seconds(loadingTime * (slow ? SlowMotion.factor : 1)))
                guard !Task.isCancelled else { return }
                withAnimation(slide) { isReady = true } completion: { hasLanded = true }
            }
        } else {
            LookRightView(food: food, slow: slow, close: close, edit: edit)
        }
    }
}

/// A copy of how Apple draws a page while it slides in: round on the left, with a soft shadow.
private struct SlidingCard: View {
    let corner: CGFloat

    var body: some View {
        UnevenRoundedRectangle(topLeadingRadius: corner, bottomLeadingRadius: corner, bottomTrailingRadius: corner, topTrailingRadius: corner)
            .fill(.white)
            .shadow(color: .black.opacity(0.08), radius: 20)
    }
}

#Preview("Full screen") {
    EstimatePage(food: .taco, loads: false, close: {}, edit: {})
}

#Preview("Loading") {
    EstimatePage(food: .taco, loads: true, close: {}, edit: {})
}
