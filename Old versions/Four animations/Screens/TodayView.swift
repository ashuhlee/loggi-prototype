import SwiftUI

/// Today, with the foods as buttons. Each one opens Type it, and "Estimate meal" goes on to "Look right?".
/// The switch picks how it gets there.
struct TodayView: View {
    @State private var sliding: OpenedMeal?
    @State private var opened: OpenedMeal?
    @State private var page: FullPage?
    @State private var showsCalendar = false
    @State private var meal = Meal.breakfast
    @State private var slow = false
    @State private var bigHeadings = true
    @State private var way = Way.slide.rawValue

    var body: some View {
        GeometryReader { screen in
            let safeArea = screen.safeAreaInsets
            let height = screen.size.height + safeArea.top + safeArea.bottom

            ZStack(alignment: .top) {
                today
                    .padding(.top, safeArea.top)
                    .frame(width: screen.size.width, height: height, alignment: .top)
                    .background(.white)
                    .overlay(alignment: .bottom) { navbar.padding(.bottom, 21) }

                EdgeSheet(
                    item: $opened,
                    top: safeArea.top, // Apple's regular sheet height, so the top bar is covered
                    bottomInset: max(safeArea.bottom, 16),
                    slow: slow,
                    delay: { $0.isSecondSheet ? swapDelay : 0 }
                ) { opened, close in
                    switch opened.step {
                    case .typeIt:
                        TypeItView(close: close) { swap(to: .lookRight) }
                    case .lookRight:
                        LookRightView(food: opened.food, slow: slow, foodWait: swapDelay + 0.05, close: close) { swap(to: .typeIt) }
                    case .typeItThenPage(let loading):
                        TypeItView(close: close, waitsHere: !loading) { page = FullPage(food: opened.food, loading: loading) }
                            .accessibilityHidden(page != nil)
                    }
                }
                .frame(width: screen.size.width, height: height)

                // Type it stays open underneath, ready for "Edit what you typed".
                EdgeSheet(
                    item: $page,
                    top: 0,
                    bottomInset: max(safeArea.bottom, 16),
                    fullScreen: true,
                    slow: slow
                ) { page, backToTypeIt in
                    EstimatePage(food: page.food, loads: page.loading, slow: slow, close: closeAll, edit: backToTypeIt)
                        .environment(\.pageTop, safeArea.top + 10)
                }
                .frame(width: screen.size.width, height: height)
            }
            .ignoresSafeArea()
        }
        .sheet(item: $sliding) { meal in
            SlideFlow(food: meal.food) { sliding = nil }
        }
        .environment(\.bigHeadings, bigHeadings)
        .environment(\.meal, $meal)
        .preferredColorScheme(.light)
    }

    /// How long the first sheet gets to slide away before the second one comes up.
    private let swapDelay = 0.2

    private func open(_ food: Food) {
        meal = .breakfast
        switch Way(rawValue: way) {
        case .slide, nil: sliding = OpenedMeal(food: food, step: .typeIt)
        case .swap: opened = OpenedMeal(food: food, step: .typeIt)
        case .fullScreen: opened = OpenedMeal(food: food, step: .typeItThenPage(loading: false))
        case .loading: opened = OpenedMeal(food: food, step: .typeItThenPage(loading: true))
        }
    }

    private func closeAll() {
        page = nil
        opened = nil
    }

    /// Changes one sheet for another. The gray behind them stays.
    private func swap(to step: OpenedMeal.Step) {
        guard let food = opened?.food else { return }
        opened = OpenedMeal(food: food, step: step, isSecondSheet: true)
    }

    private var today: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                topBar.padding(.top, 10)

                Text("Wednesday, January 13")
                    .font(.system(size: 17))
                    .foregroundStyle(Color.softInk)
                    .frame(height: 22)
                    .padding(.top, 28)
                Text("Today")
                    .font(.system(size: 28, weight: .semibold))
                    .frame(height: 34)
                    .padding(.top, 2)

                HStack {
                    option("Big headings", isOn: $bigHeadings)
                    option("Slow motion", isOn: $slow)
                        .disabled(way == Way.slide.rawValue) // Apple's own animations can't be slowed down
                        .opacity(way == Way.slide.rawValue ? 0.35 : 1)
                }
                .padding(.top, 22)

                Segments(title: "How it gets there", choices: Way.allCases.map(\.rawValue), picked: $way)
                    .padding(.top, 12)

                foods.padding(.top, 16)
            }
            .padding(.horizontal, 24)
        }
        .contentMargins(.bottom, 103, for: .scrollContent)
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
        .foregroundStyle(Color.ink)
        .buttonStyle(PressStyle())
    }

    /// Turns something on or off, to compare. Only for this prototype.
    private func option(_ title: String, isOn: Binding<Bool>) -> some View {
        Button { isOn.wrappedValue.toggle() } label: {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .quietPill(isOn.wrappedValue ? .brandLilac : .quiet)
        }
        .accessibilityAddTraits(isOn.wrappedValue ? .isSelected : [])
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Text("AO")
                .font(.system(size: 19, weight: .semibold))
                .frame(width: 48, height: 48)
                .glassEffect(.regular.interactive(), in: .circle)
            Spacer()
            Button { showsCalendar = true } label: {
                BarIcon(name: .calendar)
                    .frame(width: 48, height: 48)
                    .contentShape(.circle)
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .circle)
            .accessibilityLabel("Calendar")
            .sheet(isPresented: $showsCalendar) { CalendarSheet { showsCalendar = false } }
            HStack(spacing: 0) {
                Text("New log").font(.system(size: 16, weight: .medium))
                BarIcon(name: .plus)
            }
            .frame(width: 112, height: 48)
            .glassEffect(.regular.tint(.glassPink).interactive(), in: .capsule)
        }
        .foregroundStyle(Color.barInk)
    }

    private var foods: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible())], spacing: 16) {
            ForEach(Food.allCases) { food in
                Button { open(food) } label: {
                    VStack(spacing: 4) {
                        Image("\(food.rawValue)/whole")
                            .resizable()
                            .frame(width: 100, height: 100)
                        Text(food.name)
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 146)
                    .background(food.tile, in: .rect(cornerRadius: 24, style: .circular))
                }
            }
        }
    }

    private var navbar: some View {
        HStack(spacing: 0) {
            tab("Today", icon: .home, selected: true)
            tab("Goals", icon: .flag)
            tab("Trends", icon: .chart)
        }
        .foregroundStyle(Color.barInk)
        .padding(4)
        .frame(width: 312, height: 62)
        .glassEffect(.regular, in: .capsule)
    }

    private func tab(_ title: String, icon: BarIcon.Name, selected: Bool = false) -> some View {
        VStack(spacing: 3) {
            BarIcon(name: icon)
            Text(title)
                .font(.system(size: 10, weight: .semibold))
                .frame(height: 12)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 54)
        .background { if selected { Capsule().fill(Color.quiet) } }
    }
}

/// The ways to get from Type it to "Look right?".
private enum Way: String, CaseIterable {
    /// One sheet, Look right? slides in sideways. All Apple's own animations.
    case slide = "Slide"
    /// One sheet closes, the next one opens.
    case swap = "Swap"
    /// Look right? is a full page that comes up over Type it.
    case fullScreen = "Full screen"
    /// A loading page comes up first, then Look right? slides in.
    case loading = "Loading"
}

/// A full page on top of Type it.
private struct FullPage: Identifiable {
    let id = UUID()
    let food: Food
    let loading: Bool
}

/// What the sheet is showing. Each one gets its own id, so its sheet and animation always start fresh.
private struct OpenedMeal: Identifiable {
    enum Step { case typeIt, lookRight, typeItThenPage(loading: Bool) }

    let id = UUID()
    let food: Food
    let step: Step
    var isSecondSheet = false
}

#Preview {
    TodayView()
}
