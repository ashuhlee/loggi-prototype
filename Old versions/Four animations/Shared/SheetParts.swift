import SwiftUI

// Pieces that Type it and Look right? share.

extension EnvironmentValues {
    /// Space to keep clear for the home bar at the bottom of a sheet.
    @Entry var sheetBottomInset: CGFloat = 34
    /// Set on full pages only: where the top bar starts, measured from the top of the screen.
    @Entry var pageTop: CGFloat?
    /// How round the top corners are right now.
    @Entry var pageCorner: CGFloat = 38
    /// True inside a NavigationStack, where Apple draws the title and the round button.
    @Entry var usesAppleBar = false
    /// Big headings on the left, like on Today. Off means small and centered.
    @Entry var bigHeadings = true
}

/// A page's white background. The corners are round while it moves, and square once it fills the screen.
struct PageBackground: View {
    @Environment(\.pageCorner) private var corner

    var body: some View {
        UnevenRoundedRectangle(topLeadingRadius: corner, topTrailingRadius: corner).fill(.white)
    }
}

extension Shape where Self == UnevenRoundedRectangle {
    /// A sheet's outline: round at the top, square at the bottom.
    static var sheet: Self { UnevenRoundedRectangle(topLeadingRadius: 38, topTrailingRadius: 38) }
}

extension AnyTransition {
    /// Slides away, then stays out of sight for a second before it's really gone.
    ///
    /// iOS holds on to a menu for almost a second after it closes. If the button it came from is
    /// already gone by then, its navy glass flashes on the next screen.
    static func leave(toward edge: Edge) -> AnyTransition {
        .move(edge: edge)
            .combined(with: .opacity.animation(.linear(duration: 0.05).delay(1.2)))
    }
}

/// One page of a sheet, or a full page: title at the top, content in the middle, buttons at the bottom.
struct SheetPage<Content: View, Actions: View>: View {
    let title: String
    /// Leave out when there's a back button instead.
    var close: (() -> Void)?
    /// Makes a big heading small for now, to leave room for the keyboard.
    var isTyping = false
    @ViewBuilder let content: Content
    @ViewBuilder let actions: Actions

    @Environment(\.sheetBottomInset) private var bottomInset
    @Environment(\.pageTop) private var pageTop
    @Environment(\.usesAppleBar) private var usesAppleBar
    @Environment(\.bigHeadings) private var bigHeadings
    @State private var hasScrolled = false
    @State private var contentHeight: CGFloat = 0
    @State private var roomForContent: CGFloat = 0

    private var isFullPage: Bool { pageTop != nil }
    private var isBig: Bool { bigHeadings && !isTyping }
    /// Only sheets with more to scroll to have a line above the buttons.
    private var hasLine: Bool { !isFullPage && contentHeight > roomForContent + 1 }
    /// The small, centered title takes over when the big heading makes room or scrolls away.
    private var smallTitle: some View {
        Text(title)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(Color.barInk)
            .accessibilityAddTraits(.isHeader)
            .opacity(isBig && !hasScrolled ? 0 : 1)
            .accessibilityHidden(isBig && !hasScrolled) // Or VoiceOver reads the heading twice
    }

    var body: some View {
        if usesAppleBar {
            page
                .padding(.top, 8) // Apple's bar is a little shorter than the one in Figma
                .background(.white) // Without its own white, the shade Apple puts behind a sliding page shows through
                .animation(.smooth(duration: 0.3), value: isTyping)
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    if let close {
                        ToolbarItem(placement: .topBarLeading) { Button("Close", systemImage: "xmark", action: close) }
                    }
                    ToolbarItem(placement: .principal) { smallTitle.animation(.smooth(duration: 0.3), value: isTyping) }
                }
        } else {
            VStack(spacing: 0) {
                titleRow
                page
            }
        }
    }

    private var titleRow: some View {
        smallTitle
            .offset(y: 2)
            .frame(maxWidth: .infinity)
            .frame(height: isFullPage ? 48 : 44)
            .overlay(alignment: .leading) {
                if let close { SheetButton(size: isFullPage ? 48 : 44, action: close) }
            }
            .padding(.horizontal, isFullPage ? 24 : 16)
            .padding(.top, pageTop ?? 16)
            .padding(.bottom, isFullPage ? 28 : 22)
    }

    private var headingAndContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            if isBig {
                Text(title)
                    .font(.system(size: 28, weight: .semibold)) // Same as Today, Goals and Trends
                    .foregroundStyle(Color.barInk)
                    .accessibilityAddTraits(.isHeader)
                    .frame(height: 34)
                    .padding(.top, 7)
                    .padding(.bottom, 28)
                    .padding(.horizontal, 24)
                    // Gone before the page slides up over it, and back once the page has made room.
                    .transition(.asymmetric(
                        insertion: .opacity.animation(.easeOut(duration: 0.2).delay(0.12)),
                        removal: .opacity.animation(.easeOut(duration: 0.08))
                    ))
            }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
    }

    private var scrollingContent: some View {
        ScrollView { headingAndContent }
            .scrollBounceBehavior(.basedOnSize)
            .onScrollGeometryChange(for: Bool.self) { $0.contentOffset.y + $0.contentInsets.top > 40 } action: { _, now in
                withAnimation(.smooth(duration: 0.2)) { hasScrolled = now }
            }
    }

    private var page: some View {
        VStack(spacing: 0) {
            Group {
                if usesAppleBar {
                    scrollingContent
                } else {
                    // Scrolls only on iPhones too small to fit it all.
                    ViewThatFits(in: .vertical) {
                        headingAndContent
                        scrollingContent
                    }
                }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { roomForContent = $0 }

            Rectangle()
                .fill(Color.hairline)
                .frame(height: 1)
                .opacity(hasLine ? 1 : 0) // Keeps its space, so nothing moves when it comes and goes
                .animation(.smooth(duration: 0.2), value: hasLine)
            VStack(spacing: 12) { actions }
                .padding(.horizontal, 24)
                .padding(.top, 15)
                .padding(.bottom, isTyping ? 12 : bottomInset + 2)
        }
        .foregroundStyle(Color.ink)
        .buttonStyle(.plain)
    }
}

/// The round X at the top left of a sheet or full page.
struct SheetButton: View {
    var size: CGFloat = 44
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 20, weight: .medium))
                .frame(width: size, height: size)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .foregroundStyle(Color.barInk)
        .glassEffect(.regular.interactive(), in: .circle)
        .accessibilityLabel("Close")
    }
}

/// The full-width button at the bottom of a sheet. Lime is the next step, gray is everything else.
/// One flat color, no outline, shadow or glass.
struct WideButton<Label: View>: View {
    var color = Color.quiet
    let action: () -> Void
    @ViewBuilder let label: Label

    var body: some View {
        Button(action: action) {
            label
                .font(.system(size: 16, weight: .semibold))
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(color, in: .capsule)
                .contentShape(.capsule)
                .geometryGroup() // Keeps the label on the button while the keyboard moves it
        }
    }
}

/// The meals in the menu at the top of Type it and Look right?.
enum Meal: String, CaseIterable, Identifiable {
    case breakfast, lunch, dinner, snack

    var id: Self { self }
    var name: String { rawValue.capitalized }
    var icon: String {
        switch self {
        case .breakfast: "sunrise.fill"
        case .lunch: "sun.max.fill"
        case .dinner: "moon.stars.fill"
        case .snack: "carrot.fill"
        }
    }
}

extension EnvironmentValues {
    /// The meal being logged. Shared, so Look right? keeps what was picked on Type it.
    @Entry var meal: Binding<Meal> = .constant(.breakfast)
}

/// The meal and time pills under the title. The meal opens a menu.
struct MealAndTime: View {
    @Environment(\.meal) private var meal

    var body: some View {
        HStack(spacing: 8) {
            Menu {
                Picker("Meal", selection: meal) {
                    ForEach(Meal.allCases) { Label($0.name, systemImage: $0.icon) }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: meal.wrappedValue.icon).font(.system(size: 15)).frame(width: 24)
                    Text(meal.wrappedValue.name).font(.system(size: 15, weight: .semibold))
                    Image(systemName: "chevron.up.chevron.down").font(.system(size: 10, weight: .semibold)).frame(width: 10)
                }
                .quietPill()
                .contentShape(.capsule)
            }
            .accessibilityLabel("Meal")
            .accessibilityValue(meal.wrappedValue.name)
            Text("Today, 8:12 AM")
                .font(.system(size: 15, weight: .medium))
                .quietPill()
        }
    }
}

/// Apple's segmented control. The white pill turns to Liquid Glass while it's pressed or dragged.
///
/// This is the UIKit one, because SwiftUI's can only be 32 or 48 high and Figma has 44.
struct Segments: UIViewRepresentable {
    let title: String
    let choices: [String]
    @Binding var picked: String
    var height: CGFloat = 44

    func makeUIView(context: Context) -> UISegmentedControl {
        let control = UISegmentedControl(items: choices)
        control.accessibilityLabel = title
        control.setTitleTextAttributes(text(.medium), for: .normal)
        control.setTitleTextAttributes(text(.semibold), for: .selected)
        control.addTarget(context.coordinator, action: #selector(Coordinator.pick), for: .valueChanged)
        return control
    }

    func updateUIView(_ control: UISegmentedControl, context: Context) {
        context.coordinator.segments = self
        let index = choices.firstIndex(of: picked) ?? UISegmentedControl.noSegment
        if control.selectedSegmentIndex != index { control.selectedSegmentIndex = index }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UISegmentedControl, context: Context) -> CGSize? {
        CGSize(width: proposal.replacingUnspecifiedDimensions(by: uiView.intrinsicContentSize).width, height: height)
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    private func text(_ weight: UIFont.Weight) -> [NSAttributedString.Key: Any] {
        [.font: UIFont.systemFont(ofSize: 14, weight: weight), .foregroundColor: UIColor(Color.ink)]
    }

    final class Coordinator: NSObject {
        var segments: Segments

        init(_ segments: Segments) { self.segments = segments }

        @objc func pick(_ control: UISegmentedControl) {
            segments.picked = segments.choices[control.selectedSegmentIndex]
        }
    }
}
