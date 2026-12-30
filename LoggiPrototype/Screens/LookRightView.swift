import SwiftUI

/// "Look right?", the last step of every way of logging. Measured from the Figma screen "Review".
struct LookRightView: View {
    let food: Food
    var way = Way.typeIt
    let save: () -> Void
    /// Opens the page to type the calories, with the total and the foods that are here now.
    var enterTotal: (_ total: Int, _ foods: String) -> Void = { _, _ in }

    @Environment(\.meal) private var meal
    @State private var latteSize = "Large"
    @State private var items = MealItem.sample
    @State private var opened: MealItem?
    @State private var isAdding = false

    private var total: Int { items.reduce(0) { $0 + $1.calories } }
    /// Like "Eggs, toast and oat latte".
    private var foods: String {
        let names = items.map(\.name)
        return (names.prefix(1) + names.dropFirst().map { $0.prefix(1).lowercased() + $0.dropFirst() }).formatted(.list(type: .and))
    }
    private var isEstimating: Bool { items.contains(where: \.isEstimating) }

    var body: some View {
        SheetPage(title: "Look right?") {
            VStack(alignment: .leading, spacing: 16) {
                MealAndTime()
                EstimateCard(food: food, total: total, wait: 0, way: way) {
                    enterTotal(total, foods)
                }
                itemList
                if items.contains(where: { $0.name == "Oat latte" }) { latteQuestion }
            }
            .padding(.horizontal, 24)
        } actions: {
            let canSave = !isEstimating && !items.isEmpty
            WideButton(color: canSave ? .brandLime : .quiet, action: save) {
                Text("Save \(meal.wrappedValue.rawValue)").foregroundStyle(canSave ? Color.ink : .softInk)
            }
            .disabled(!canSave)
        }
        .sheet(item: $opened) { item in
            ItemSheet(item: item, isNew: false, save: keep)
        }
        .sheet(isPresented: $isAdding) {
            ItemSheet(item: .new, isNew: true, save: keep)
        }
    }

    /// Takes the item off the list. It's gone right away, then the rest slides up.
    private func remove(_ item: MealItem) {
        withAnimation(.smooth(duration: 0.3)) { items.removeAll { $0.id == item.id } }
    }

    /// Puts the item in the list, or takes it off when its count is 0.
    /// Without calories, or with a new name, it gets a pretend estimate first.
    private func keep(_ changed: MealItem) {
        if changed.count == 0 { return remove(changed) }
        var item = changed
        let index = items.firstIndex { $0.id == item.id }
        let before = index.map { items[$0] }
        let isRenamed = before.map { $0.name != item.name && $0.caloriesEach == item.caloriesEach } ?? false
        item.isEstimating = item.caloriesEach == nil || isRenamed

        withAnimation(.smooth) {
            if let index { items[index] = item } else { items.append(item) }
        }
        guard item.isEstimating else { return }
        Task {
            try? await Task.sleep(for: .seconds(2))
            guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
            items[index].caloriesEach = 150 // Always the same, nothing is really estimated
            items[index].isEstimating = false
        }
    }

    private var itemList: some View {
        VStack(spacing: 0) {
            ForEach($items) { $item in
                MealItemRow(item: $item, open: { opened = item }, remove: { remove(item) })
                    .overlay(alignment: .top) { if item.id != items.first?.id { divider } }
                    .transition(.asymmetric(insertion: .opacity, removal: .identity))
            }
            Button { isAdding = true } label: {
                HStack(spacing: 12) {
                    Image(systemName: "plus").font(.system(size: 16, weight: .medium)).frame(width: 44)
                    Text("Add something").font(.system(size: 16, weight: .semibold))
                    Spacer()
                }
                .foregroundStyle(Color.link)
                .padding(.horizontal, 16)
                .frame(height: 52)
                .contentShape(.rect)
            }
            .overlay(alignment: .top) { if !items.isEmpty { divider } }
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
                .font(.system(size: 16, weight: .semibold))
                .frame(height: 22)
                .padding(.leading, 6)
            Segments(title: "How big was the latte?", choices: ["Small", "Medium", "Large"], picked: $latteSize)
        }
        .padding(14)
        .background(Color.surface, in: .rect(cornerRadius: 28, style: .circular))
    }
}

struct MealItem: Identifiable, Equatable {
    let id = UUID()
    var name: String
    var emoji: String
    var tile: Color
    var caloriesEach: Int?
    var count: Int
    var isEstimating = false

    var calories: Int { isEstimating ? 0 : (caloriesEach ?? 0) * count }
    var detail: String { count > 1 ? "\(calories) kcal, \(caloriesEach ?? 0) each" : "\(calories) kcal" }

    static let typed = "Two eggs on toast and an oat latte with whipped cream"
    static let sample = [
        MealItem(name: "Eggs", emoji: "🥚", tile: .tileBlue, caloriesEach: 75, count: 2),
        MealItem(name: "Toast", emoji: "🍞", tile: .brandLilac, caloriesEach: 90, count: 2),
        MealItem(name: "Oat latte", emoji: "☕️", tile: .tileLime, caloriesEach: 190, count: 1),
        MealItem(name: "Whipped cream", emoji: "🍦", tile: .quiet, caloriesEach: 80, count: 1),
    ]
    /// What Add item starts with, like in Figma.
    static var new: MealItem { MealItem(name: "Pancakes", emoji: "🥞", tile: .tilePeach, count: 1) }

    /// The colors to pick from.
    static let tiles: [(name: String, color: Color)] = [
        ("Pink", .brandPink), ("Lilac", .brandLilac), ("Peach", .tilePeach), ("Lime", .tileLime), ("Sky", .tileBlue),
    ]
}

private struct MealItemRow: View {
    @Binding var item: MealItem
    let open: () -> Void
    let remove: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: open) {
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
                        detail
                            .font(.system(size: 13))
                            .foregroundStyle(Color.softInk)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                            .frame(height: 18)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(.rect)
            }
            .buttonStyle(SolidStyle())
            .disabled(item.isEstimating)
            .accessibilityHint("Opens Edit item")
            Text("\(item.count)")
                .font(.system(size: 18, weight: .semibold))
                .frame(width: 26, alignment: .trailing)
            CountStepper(count: count, name: item.name)
        }
        .padding(.leading, 12)
        .padding(.trailing, 14)
        .frame(height: 62)
        .animation(nil, value: item) // The numbers and text just change
    }

    /// Going down to 0 takes the item off the list.
    private var count: Binding<Int> {
        Binding { item.count } set: { $0 == 0 ? remove() : (item.count = $0) }
    }

    @ViewBuilder private var detail: some View {
        if item.isEstimating {
            HStack(spacing: 6) {
                ProgressView().controlSize(.mini)
                Text("Estimating…")
            }
        } else {
            Text(item.detail)
        }
    }
}

/// Minus and plus in one gray pill. Goes down to 0, which removes the item.
struct CountStepper: View {
    @Binding var count: Int
    let name: String
    var lowest = 0

    var body: some View {
        HStack(spacing: 0) {
            button("minus", by: -1, label: count == 1 && lowest == 0 ? "Remove \(name)" : "Less \(name)")
            button("plus", by: 1, label: "More \(name)")
        }
        .frame(width: 88, height: 32)
        .background(Color.quiet, in: .capsule)
        .overlay { Rectangle().fill(Color.hairline).frame(width: 1, height: 16) }
    }

    private func button(_ symbol: String, by change: Int, label: String) -> some View {
        Button { count = max(lowest, count + change) } label: {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .semibold))
                .frame(width: 44, height: 32)
                .contentShape(.rect)
        }
        .accessibilityLabel(label)
    }
}

#Preview {
    NavigationStack { LookRightView(food: .broth, save: {}) }
}
