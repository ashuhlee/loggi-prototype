import SwiftUI

/// "Look right?", as a sheet or a full page. Measured from the Figma screen "Review".
struct LookRightView: View {
    let food: Food
    var slow = false
    /// Seconds before the food pops in.
    var foodWait = 0.05
    let close: () -> Void
    /// Goes back to what was typed.
    var edit: () -> Void = {}
    var showsClose = true

    @Environment(\.meal) private var meal
    @State private var latteSize = "Large"
    @State private var items = MealItem.sample

    var body: some View {
        SheetPage(title: "Look right?", close: showsClose ? close : nil) {
            VStack(alignment: .leading, spacing: 16) {
                MealAndTime()
                EstimateCard(food: food, total: items.reduce(0) { $0 + $1.calories }, slow: slow, wait: foodWait, edit: edit)
                itemList
                latteQuestion
            }
            .padding(.horizontal, 24)
        } actions: {
            WideButton(color: .brandLime, action: close) { Text("Save \(meal.wrappedValue.rawValue)") }
        }
    }

    private var itemList: some View {
        VStack(spacing: 0) {
            ForEach($items) { $item in
                MealItemRow(item: $item)
                    .overlay(alignment: .top) { if item.id != items.first?.id { divider } }
            }
            HStack(spacing: 12) {
                Image(systemName: "plus").font(.system(size: 17, weight: .medium)).frame(width: 44)
                Text("Add something").font(.system(size: 17, weight: .semibold))
                Spacer()
            }
            .foregroundStyle(Color.link)
            .padding(.horizontal, 16)
            .frame(height: 52)
            .overlay(alignment: .top) { divider }
        }
        .background(Color.surface, in: .rect(cornerRadius: 26, style: .circular))
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.hairline)
            .frame(height: 1)
            .padding(.leading, 68)
            .padding(.trailing, 16)
    }

    private var latteQuestion: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("How big was the latte?")
                .font(.system(size: 17, weight: .semibold))
                .frame(height: 22)
                .padding(.leading, 6)
            Segments(title: "How big was the latte?", choices: ["Small", "Medium", "Large"], picked: $latteSize)
        }
        .padding(14)
        .background(Color.surface, in: .rect(cornerRadius: 28, style: .circular))
    }
}

struct MealItem: Identifiable {
    let name: String
    let emoji: String
    let tile: Color
    let caloriesEach: Int
    var count: Int

    var id: String { name }
    var calories: Int { caloriesEach * count }
    var detail: String { count > 1 ? "\(calories) kcal, \(caloriesEach) each" : "\(calories) kcal" }

    static let typed = "Two eggs on toast and an oat latte with whipped cream"
    static let sample = [
        MealItem(name: "Eggs", emoji: "🥚", tile: .tileBlue, caloriesEach: 75, count: 2),
        MealItem(name: "Toast", emoji: "🍞", tile: .brandLilac, caloriesEach: 90, count: 2),
        MealItem(name: "Oat latte", emoji: "☕️", tile: .tileLime, caloriesEach: 190, count: 1),
        MealItem(name: "Whipped cream", emoji: "🍦", tile: .quiet, caloriesEach: 80, count: 1),
    ]
}

private struct MealItemRow: View {
    @Binding var item: MealItem

    var body: some View {
        HStack(spacing: 12) {
            Text(item.emoji)
                .font(.system(size: 26.4))
                .frame(width: 44, height: 44)
                .background(item.tile, in: .rect(cornerRadius: 15, style: .circular))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(item.name)
                    .font(.system(size: 17, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85) // Long names shrink a little on narrow iPhones
                    .frame(height: 22)
                Text(item.detail)
                    .font(.system(size: 13))
                    .foregroundStyle(Color.softInk)
                    .frame(height: 18)
            }
            Spacer(minLength: 0)
            Text("\(item.count)")
                .font(.system(size: 18, weight: .semibold))
                .contentTransition(.numericText())
                .frame(width: 26, alignment: .trailing)
            HStack(spacing: 0) {
                stepButton("minus", by: -1, label: "Less \(item.name)")
                stepButton("plus", by: 1, label: "More \(item.name)")
            }
            .frame(width: 88, height: 32)
            .background(Color.quiet, in: .capsule)
            .overlay { Rectangle().fill(Color.hairline).frame(width: 1, height: 16) }
        }
        .padding(.leading, 12)
        .padding(.trailing, 14)
        .frame(height: 62)
    }

    private func stepButton(_ symbol: String, by change: Int, label: String) -> some View {
        Button { withAnimation(.snappy) { item.count = max(1, item.count + change) } } label: {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .semibold))
                .frame(width: 44, height: 32)
                .contentShape(.rect)
        }
        .accessibilityLabel(label)
    }
}

#Preview {
    LookRightView(food: .broth, close: {})
}
