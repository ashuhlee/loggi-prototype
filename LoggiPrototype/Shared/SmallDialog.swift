import SwiftUI

extension View {
    /// A small card that bounces up from the bottom, for one short thing to read.
    /// Closes with the X, a tap outside or a swipe down.
    func smallDialog<Content: View>(
        _ title: String, isPresented: Binding<Bool>, @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        modifier(SmallDialogPresenter(title: title, buttons: nil, isPresented: isPresented, dialogContent: content))
    }

    /// The same card with centered text, for one easy next step. "Not now" takes the place of the X.
    /// The action runs once the card is gone, so it can open a sheet.
    func smallDialog<Content: View>(
        _ title: String, icon: BarIcon.Name? = nil, button: String, isPresented: Binding<Bool>,
        action: @escaping () -> Void, @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        let buttons = SmallDialogButtons(icon: icon, main: button, action: action)
        return modifier(SmallDialogPresenter(title: title, buttons: buttons, isPresented: isPresented, dialogContent: content))
    }
}

/// What the centered style has instead of the X.
private struct SmallDialogButtons {
    let icon: BarIcon.Name?
    let main: String
    let action: () -> Void
}

/// Puts the dialog over everything, sheets included. Apple's own slide is off, so only the card moves.
private struct SmallDialogPresenter<DialogContent: View>: ViewModifier {
    let title: String
    let buttons: SmallDialogButtons?
    @Binding var isPresented: Bool
    let dialogContent: () -> DialogContent

    @State private var isUp = false
    @State private var choseMain = false

    func body(content: Content) -> some View {
        content
            .onChange(of: isPresented) { setUp(isPresented) }
            .fullScreenCover(isPresented: $isUp, onDismiss: finish) {
                SmallDialog(title: title, buttons: buttons, choseMain: $choseMain, closed: { isPresented = false }, content: dialogContent)
                    .presentationBackground(.clear)
            }
    }

    private func finish() {
        guard choseMain else { return }
        choseMain = false
        buttons?.action()
    }

    private func setUp(_ up: Bool) {
        var still = Transaction()
        still.disablesAnimations = true
        withTransaction(still) { isUp = up }
    }
}

private struct SmallDialog<Content: View>: View {
    let title: String
    let buttons: SmallDialogButtons?
    @Binding var choseMain: Bool
    /// Called once the card and the dimming are gone.
    let closed: () -> Void
    @ViewBuilder let content: () -> Content

    /// Where the card is: a screen below, up, or just under the bottom edge.
    private enum Place { case waiting, up, gone }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var place = Place.waiting
    @State private var isDimmed = false
    @State private var height: CGFloat = 400
    @State private var drag: CGFloat = 0
    /// How much taller the card is while it's pulled up.
    @State private var stretch: CGFloat = 0
    @State private var bottomRadius: CGFloat = 38

    /// Measured from Wise's: it starts far below the screen, so it's already fast when it comes into view.
    private let popUp = Animation.spring(duration: 0.35, bounce: 0.22)
    private let distance: CGFloat = 1120
    /// Measured from Apple's sheets, for the dimming and for letting go of a drag.
    private let glide = Animation.smooth(duration: 0.35)

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(dimming)
                .contentShape(.rect)
                .onTapGesture(perform: close)
                .accessibilityHidden(true)
            card
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
                .offset(y: offset)
                .opacity(reduceMotion && place != .up ? 0 : 1)
                .gesture(swipe)
                .allowsHitTesting(place == .up) // No second tap on the way out
                .background { BottomCornerReader(radius: $bottomRadius) } // Stays put while the card moves
                .padding(8) // Floats as low as Apple's short sheets
        }
        .ignoresSafeArea()
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, close)
        .onAppear {
            withAnimation(glide) { isDimmed = true }
            withAnimation(reduceMotion ? .easeOut(duration: 0.2) : popUp) { place = .up }
        }
    }

    /// Gets lighter while the card is dragged down, like behind Apple's sheets.
    private var dimming: Double {
        isDimmed ? 0.2 * (1 - min(max(drag / height, 0), 1)) : 0
    }

    private var offset: CGFloat {
        if reduceMotion { return drag }
        return switch place {
        case .waiting: distance
        case .up: drag
        case .gone: height + 60
        }
    }

    private var card: some View {
        Group {
            if let buttons { centered(buttons) } else { leftWithX }
        }
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(Color.ink)
        .padding(.bottom, 32 + stretch)
        .background(.white, in: .rect(
            topLeadingRadius: 38, bottomLeadingRadius: bottomRadius,
            bottomTrailingRadius: bottomRadius, topTrailingRadius: 38
        ))
    }

    private var leftWithX: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: close) {
                BarIcon(name: .close).frame(width: 44, height: 44).contentShape(.circle)
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .circle)
            .accessibilityLabel("Close")
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.trailing, -8)

            heading.padding(.top, 12)
            words(.leading).padding(.top, 12)
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }

    private func centered(_ buttons: SmallDialogButtons) -> some View {
        VStack(spacing: 0) {
            if let icon = buttons.icon {
                BarIcon(name: icon, size: 40, color: .ink)
                    .padding(.bottom, 16)
                    .accessibilityHidden(true)
            }
            heading
                .lineLimit(1)
                .minimumScaleFactor(0.8) // Stays on one line on narrow iPhones
            words(.center)
                .multilineTextAlignment(.center)
                .padding(.top, 12)
            VStack(spacing: 10) {
                WideButton(color: .brandLime, action: chooseMain) { Text(buttons.main) }
                WideButton(color: .clear, action: close) { Text("Not now").underline() }
            }
            .padding(.top, 24)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 16)
        .padding(.top, 32)
    }

    private var heading: some View {
        Text.headline(title, size: 28).accessibilityAddTraits(.isHeader)
    }

    private func words(_ alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 12) { content() }
            .font(.system(size: 17))
            .lineSpacing(3)
            .foregroundStyle(Color.softInk)
    }

    private func chooseMain() {
        choseMain = true
        close()
    }

    /// Down moves the card. Up only stretches it, less and less, so the bottom stays in place like Apple's sheets.
    private var swipe: some Gesture {
        DragGesture()
            .onChanged {
                let start: CGFloat = 10 // How far the finger goes before a drag counts
                let pull = $0.translation.height
                drag = max(pull - start, 0)
                stretch = 28 * log(1 + max(-pull - start, 0) / 41) // Measured from Apple's sheets
            }
            .onEnded { swipe in
                if swipe.predictedEndTranslation.height > height / 2 {
                    close()
                } else {
                    withAnimation(glide) { (drag, stretch) = (0, 0) }
                }
            }
    }

    /// Leaves without a bounce, so it feels quick.
    private func close() {
        withAnimation(.smooth(duration: 0.28)) { place = .gone }
        withAnimation(glide) { isDimmed = false } completion: { closed() }
    }
}

/// Reads the corner radius that fits the phone's own corners at this spot.
/// SwiftUI's concentric shape works it out again while the card moves, and can get stuck on the wrong one.
private struct BottomCornerReader: UIViewRepresentable {
    @Binding var radius: CGFloat

    func makeUIView(context: Context) -> Reader {
        let view = Reader()
        view.isUserInteractionEnabled = false
        view.cornerConfiguration = .corners(radius: .containerConcentric(minimum: 38))
        view.found = { radius = $0 }
        return view
    }

    func updateUIView(_ view: Reader, context: Context) {}

    final class Reader: UIView {
        var found: (CGFloat) -> Void = { _ in }
        private var last: CGFloat = 0

        override func layoutSubviews() {
            super.layoutSubviews()
            let radius = effectiveRadius(corner: .bottomLeft)
            guard window != nil, radius != last else { return }
            last = radius
            Task { found(radius) } // Not while SwiftUI is still drawing
        }
    }
}

#Preview("Left with X") {
    @Previewable @State var isOpen = false
    Button("Open") { isOpen = true }
        .smallDialog("How estimates work", isPresented: $isOpen) { Text("One short thing to read.") }
}

#Preview("Centered with buttons") {
    @Previewable @State var isOpen = false
    Button("Open") { isOpen = true }
        .smallDialog("Photos need a connection", icon: .camera, button: "Type it instead", isPresented: $isOpen, action: {}) {
            Text("One easy next step.")
        }
}
