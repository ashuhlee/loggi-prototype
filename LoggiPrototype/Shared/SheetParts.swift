import SwiftUI

// Pieces that the logging sheets share.

/// One page of a sheet: title at the top, content in the middle, buttons at the bottom.
/// Goes inside a NavigationStack, where Apple draws the bar.
struct SheetPage<Content: View, Actions: View>: View {
    let title: String
    /// Leave out when there's a back button instead.
    var close: (() -> Void)?
    /// Big on the left, like on Today. Off means small and centered.
    var hasBigHeading = true
    /// Makes a big heading small for now, to leave room for the keyboard.
    var isTyping = false
    /// Small print under the content, just above the buttons.
    var footnote: String?
    @ViewBuilder let content: Content
    @ViewBuilder let actions: Actions

    /// Apple's bar is a little shorter than the one in Figma.
    private let topGap: CGFloat = 8

    @State private var hasScrolled = false
    @State private var contentHeight: CGFloat = 0
    @State private var roomForContent: CGFloat = 0

    private var isBig: Bool { hasBigHeading && !isTyping }
    /// Only sheets with more to scroll to have a line above the buttons.
    private var hasLine: Bool { contentHeight > roomForContent + 1 }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView { headingAndContent }
                .scrollBounceBehavior(.basedOnSize)
                .contentMargins(.top, topGap, for: .scrollContent)
                .contentMargins(.bottom, isTyping ? 24 : 0, for: .scrollContent) // Shows all of a text field, not only its words
                .onScrollGeometryChange(for: Bool.self) { $0.contentOffset.y + $0.contentInsets.top > 40 } action: { _, now in
                    withAnimation(.smooth(duration: 0.2)) { hasScrolled = now }
                }
                .frame(maxHeight: .infinity, alignment: .top)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { roomForContent = $0 - topGap }

            Rectangle()
                .fill(Color.hairline)
                .frame(height: 1)
                .opacity(hasLine ? 1 : 0) // Keeps its space, so nothing moves when it comes and goes
                .animation(.smooth(duration: 0.2), value: hasLine)
            VStack(spacing: 12) { actions }
                .padding(.horizontal, 24)
                .padding(.top, footnote == nil ? 15 : 11)
                .padding(.bottom, isTyping ? 12 : 2) // Apple's sheet already keeps the home bar clear
                .background(.white) // Covers the content while the keyboard moves the buttons
        }
        .foregroundStyle(Color.ink)
        .buttonStyle(.plain)
        .background(.white) // Without its own white, the shade Apple puts behind a sliding page shows through
        .animation(.smooth(duration: 0.3), value: isTyping)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let close {
                ToolbarItem(placement: .topBarLeading) { BarButton(title: "Close", icon: .closeIcon, action: close) }
            }
            ToolbarItem(placement: .principal) { smallTitle.animation(.smooth(duration: 0.3), value: isTyping) }
        }
    }

    /// The small, centered title takes over when the big heading makes room or scrolls away.
    private var smallTitle: some View {
        Text(title)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(Color.barInk)
            .accessibilityAddTraits(.isHeader)
            .opacity(isBig && !hasScrolled ? 0 : 1)
            .accessibilityHidden(isBig && !hasScrolled) // Or VoiceOver reads the heading twice
    }

    private var headingAndContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            if isBig {
                Text(title)
                    .font(.system(size: 28, weight: .semibold)) // Same as Today, Goals and Trends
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
            content.layoutPriority(1) // Gets its room before the gap above the small print
            if let footnote, !isTyping {
                Spacer(minLength: 12)
                Text(footnote)
                    .font(.system(size: 13))
                    .lineSpacing(2)
                    .foregroundStyle(Color.softInk)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true) // Never cut short to make room for the content
                    .frame(maxWidth: .infinity)
            }
        }
        .frame(maxWidth: .infinity, minHeight: roomForContent, alignment: .topLeading)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
    }
}

/// A picture with a title and a line of text under it, in the middle of the space it gets.
struct StatusMessage<Picture: View>: View {
    let title: String
    let detail: String
    var detailColor = Color.softInk
    var gap: CGFloat = 16
    @ViewBuilder let picture: Picture

    var body: some View {
        VStack(spacing: 0) {
            picture
                .frame(width: 96, height: 96)
                .accessibilityHidden(true)
            Text.headline(title, size: 28)
                .frame(minHeight: 30)
                .padding(.top, gap)
                .accessibilityAddTraits(.isHeader)
            Text(detail)
                .font(.system(size: 15))
                .lineSpacing(2)
                .foregroundStyle(detailColor)
                .padding(.top, 8)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// An icon in a round tile, for the top of a StatusMessage.
struct IconCircle: View {
    let icon: String
    var size: CGFloat = 28
    var color = Color.quiet

    var body: some View {
        Image(systemName: icon)
            .font(.system(size: size))
            .frame(width: 96, height: 96)
            .background(color, in: .circle)
    }
}

extension AnyTransition {
    /// Gone right away, then the new thing fades in. For swapping things in one spot, so they never overlap.
    static var swap: AnyTransition {
        .asymmetric(insertion: .opacity.animation(.easeOut(duration: 0.2).delay(0.12)), removal: .identity)
    }
}

extension Text {
    /// Loggi's own font. It has no apostrophe or question mark, so those come from SF Pro.
    static func headline(_ string: String, size: CGFloat) -> Text {
        string.reduce(Text("")) { text, letter in
            let font: Font = "’?".contains(letter) ? .system(size: size, weight: .bold) : .custom("Lokeya", size: size)
            return Text("\(text)\(Text(String(letter)).font(font))")
        }
    }
}

extension View {
    /// The gray box around "What did you eat?".
    func mealTextBox() -> some View {
        font(.system(size: 17, weight: .medium))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(Color.surface, in: .rect(cornerRadius: 28, style: .circular))
    }

    /// How a full-width button looks. On its own for menus, which bring their own button.
    func wideButton(_ color: Color) -> some View {
        font(.system(size: 16, weight: .semibold))
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(color, in: .capsule)
            .contentShape(.capsule)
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
                .wideButton(color)
                .transaction { $0.animation = nil } // The text and color just change, like Estimate meal to Estimating…
        }
        .buttonStyle(SolidStyle()) // Apple's own styles fade back in after a press
        .geometryGroup() // Keeps the whole button together while the keyboard moves it
    }
}

/// Lets a menu shrink back into its button first. For choices that open another page.
@MainActor func afterMenuCloses(_ action: @escaping () -> Void) {
    Task {
        try? await Task.sleep(for: .seconds(0.3))
        action()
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
