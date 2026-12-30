import SwiftUI

/// Today, with the foods as buttons. Each one opens Type it or Snap it, whichever the switch says.
/// "Offline" shows what Snap it does without a connection. It only pretends: the real connection isn't checked.
struct TodayView: View {
    @State private var logging: MealToLog?
    @State private var way = Way.typeIt.rawValue
    @State private var meal = Meal.breakfast
    /// Makes every photo take 6 seconds longer, to see the egg loader.
    @State private var hasSlowPhotos = false
    @State private var needsConnection = false
    /// The food that was tapped, for "Type it instead".
    @State private var tapped = Food.broth

    private let offline = "Offline"

    var body: some View {
        today
            .background(.white)
            .sheet(item: $logging) { meal in
                LogMealSheet(way: meal.way, food: meal.food, extraWait: meal.extraWait) { logging = nil }
            }
            .smallDialog(
                "Photos need a connection", icon: .camera, button: "Type it instead", isPresented: $needsConnection,
                action: { logging = MealToLog(way: .typeIt, food: tapped) }
            ) {
                Text("Type or say your meal instead,\nand add calories later.")
            }
            .environment(\.meal, $meal)
    }

    private func open(_ food: Food) {
        meal = .breakfast
        tapped = food
        if way == offline { return needsConnection = true }
        logging = MealToLog(way: Way(rawValue: way) ?? .typeIt, food: food, extraWait: hasSlowPhotos ? 6 : 0)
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

                Segments(title: "How to log it", choices: Way.allCases.map(\.rawValue) + [offline], picked: $way)
                    .padding(.top, 22)

                if way == Way.snapIt.rawValue { slowPhotos.padding(.top, 12) }

                foods.padding(.top, 16)
            }
            .padding(.horizontal, 24)
        }
        .contentMargins(.bottom, 16, for: .scrollContent)
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
        .foregroundStyle(Color.ink)
        .buttonStyle(PressStyle())
    }

    private var slowPhotos: some View {
        Toggle("Slow photos", isOn: $hasSlowPhotos)
            .font(.system(size: 16, weight: .semibold))
            .tint(.link)
            .padding(.horizontal, 16)
            .frame(height: 52)
            .background(Color.surface, in: .rect(cornerRadius: 20, style: .circular))
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Text("AO")
                .font(.system(size: 19, weight: .semibold))
                .frame(width: 48, height: 48)
                .glassEffect(.regular.interactive(), in: .circle)
            Spacer()
            CalendarButton()
            AddButton(title: "New log", tint: .glassPink, width: 112)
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
}

/// What the sheet opens with.
private struct MealToLog: Identifiable {
    let id = UUID()
    let way: Way
    let food: Food
    var extraWait = 0.0
}

#Preview {
    TodayView()
}
