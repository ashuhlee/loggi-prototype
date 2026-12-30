import SwiftUI

/// The pink card on "Look right?". The food pops in once, while the sheet is still sliding up.
struct EstimateCard: View {
    let food: Food
    var total = 600
    var slow = false

    /// Seconds before the food follows the sheet. Short, so the food is already there when the sheet lands.
    var wait = 0.05
    /// What "Edit what you typed" does.
    var edit: () -> Void = {}

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false
    @State private var arrived = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("About")
                .font(.system(size: 15, weight: .semibold))
                .frame(height: 18)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(total)")
                    .font(.custom("Lokeya", size: 40))
                    .contentTransition(.numericText())
                Text("kcal")
                    .font(.custom("Lokeya", size: 20))
            }
            .frame(height: 51)
        }
        .foregroundStyle(Color.ink)
        .padding(.leading, 20)
        .padding(.top, 16)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .frame(height: 101, alignment: .topLeading)
        .background(alignment: .topTrailing) { picture.frame(width: 392, height: 101) }
        .background(Color.brandPink)
        .clipShape(.rect(cornerRadius: 24, style: .circular))
        .overlay(alignment: .topTrailing) { tag.padding(.top, 10).padding(.trailing, 11) }
        .task { await play() }
    }

    private var picture: some View {
        let place = food.place
        let atRest = shown || reduceMotion
        let popsUp = !atRest && !food.hangs
        return FoodPicture(food: food, trigger: arrived, slow: slow)
            .frame(width: place.size, height: place.size)
            .rotationEffect(.degrees(place.turn))
            .scaleEffect(popsUp ? 0.8 : 1, anchor: .bottom)
            .rotationEffect(.degrees(popsUp ? 8 : 0), anchor: .bottom)
            .offset(y: atRest ? 0 : food.hangs ? -150 : 95)
            .fadesAsOne(reduceMotion)
            .opacity(reduceMotion && !shown ? 0 : 1)
            .position(x: place.x, y: place.y)
    }

    private var tag: some View {
        Menu {
            Button("Edit what you typed", systemImage: "pencil", action: editAfterMenuCloses)
            Button("Enter calories myself", systemImage: "keyboard") {} // Doesn't go anywhere yet.
        } label: {
            Label {
                Text("Estimate")
            } icon: {
                Image(systemName: "sparkles").scaleEffect(y: -1)
            }
            .labelStyle(.titleAndIcon)
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 112, height: 44)
            .contentShape(.capsule)
        }
        .glassEffect(.regular.tint(.glassNavy).interactive(), in: .capsule)
    }

    /// Lets the menu shrink back into the tag before the page leaves.
    private func editAfterMenuCloses() {
        Task {
            try? await Task.sleep(for: .seconds(0.3))
            edit()
        }
    }

    private func play() async {
        let time = slow ? SlowMotion.factor : 1
        try? await Task.sleep(for: .seconds(wait * time))
        guard !Task.isCancelled else { return }

        // With Reduce Motion on, the food only fades in.
        let pop: Animation = reduceMotion ? .easeOut(duration: 0.25) : .spring(duration: 0.55, bounce: 0.3)
        withAnimation(pop.speed(1 / time)) { shown = true }
        if !reduceMotion { arrived += 1 }
    }
}

private extension View {
    /// Fades all the parts as one picture, so nothing shows through.
    @ViewBuilder func fadesAsOne(_ on: Bool) -> some View {
        if on { compositingGroup() } else { self }
    }
}

#Preview {
    EstimateCard(food: .pancakes).padding(24)
}
