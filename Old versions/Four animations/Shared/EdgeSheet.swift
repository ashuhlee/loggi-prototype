import SwiftUI

/// A copy of Apple's regular full-height sheet, with the same size and speed.
///
/// It's drawn by hand so the prototype can play it in slow motion and swap one sheet for another.
/// In the real app, use Apple's own `.sheet`.
struct EdgeSheet<Item: Identifiable, Content: View>: View {
    @Binding var item: Item?
    let top: CGFloat
    let bottomInset: CGFloat
    /// Fills the whole screen instead, like Apple's `.fullScreenCover`. No swiping down to close.
    var fullScreen = false
    var slow = false
    /// Seconds to hold a sheet back, so the one before it can get out of the way.
    var delay: (Item) -> Double = { _ in 0 }
    @ViewBuilder var content: (_ item: Item, _ close: @escaping () -> Void) -> Content

    @State private var status = SheetStatus()

    private var slide: Animation {
        .spring(duration: 0.34, bounce: 0).speed(slow ? 1 / SlowMotion.factor : 1)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            if let item {
                Color.black.opacity(0.2)
                    .onTapGesture { if !fullScreen { close() } }
                    .transition(.opacity)
                    .zIndex(0)

                SheetPanel(fullScreen: fullScreen, status: status, slide: slide, delay: delay(item) * (slow ? SlowMotion.factor : 1), close: close) {
                    content(item, close)
                        .environment(\.sheetBottomInset, bottomInset)
                }
                .padding(.top, top)
                .transition(.asymmetric(insertion: .identity, removal: .leave(toward: .bottom))) // SheetPanel slides itself in
                .id(item.id) // Every opening gets a fresh sheet
                .zIndex(1)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(slide, value: item?.id)
        .onChange(of: item?.id) { status.isLeaving = item == nil }
        .allowsHitTesting(item != nil) // Lets you tap the page while the sheet is still closing
    }

    private func close() { item = nil }
}

/// Lets a sheet know it's closing. By then it's already out of the page, so nothing else reaches it.
@Observable private final class SheetStatus {
    var isLeaving = false
}

/// The white sheet itself. Swipe down to close it.
private struct SheetPanel<Content: View>: View {
    let fullScreen: Bool
    let status: SheetStatus
    let slide: Animation
    let delay: Double
    let close: () -> Void
    @ViewBuilder let content: Content

    @State private var isUp = false
    @State private var hasLanded = false
    @State private var drag: CGFloat = 0

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { PageBackground() }
            .environment(\.pageCorner, fullScreen && hasLanded && !status.isLeaving ? 0 : 38)
            .geometryGroup() // Keeps everything inside moving as one piece
            .visualEffect { [isUp] panel, size in panel.offset(y: isUp ? 0 : size.size.height) }
            .onAppear {
                withAnimation(slide.delay(delay)) {
                    isUp = true
                } completion: {
                    hasLanded = true
                }
            }
            .offset(y: drag)
            .gesture(swipeToClose, isEnabled: !fullScreen)
            .accessibilityAddTraits(.isModal)
    }

    private var swipeToClose: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { drag = max(0, $0.translation.height) }
            .onEnded {
                if $0.predictedEndTranslation.height > 260 {
                    close()
                } else {
                    withAnimation(slide) { drag = 0 }
                }
            }
    }
}
