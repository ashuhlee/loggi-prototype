import SwiftUI

// MARK: - EstimateCard

/// The pink card on "Look right?". The food pops in once, while the sheet is still sliding up.
struct EstimateCard: View {
	// MARK: Passed in

	let food: Food
	var total = 600

	/// Seconds before the food follows the sheet. Short, so the food is already there when the sheet lands.
	var wait = 0.05

	/// How the meal was logged, for "How estimates work".
	var way = Way.typeIt
	var enterTotal: () -> Void = {}

	// MARK: State (what it remembers)

	@Environment(\.accessibilityReduceMotion) private var reduceMotion

	@State private var shown = false
	@State private var arrived = 0
	@State private var explains = false

	// MARK: Body (what it shows)

	var body: some View {
		VStack(alignment: .leading, spacing: 0) {
			Text("About")
				.font(.system(size: 15, weight: .semibold))
				.frame(height: 18)

			HStack(alignment: .firstTextBaseline, spacing: 6) {
				Text("\(total)")
					.font(.custom("Lokeya", size: 40))
				Text("kcal")
					.font(.custom("Lokeya", size: 20))
			}
			.frame(height: 51)
			
			.contentTransition(.numericText(value: Double(total)))
			.animation(.snappy, value: total)
		}
		.foregroundStyle(Color.ink)
		.padding(.leading, 20)
		.padding(.top, 16)
		.frame(maxWidth: .infinity, alignment: .topLeading)
		.frame(height: 101, alignment: .topLeading)

		// The food, behind the words
		.background(alignment: .topTrailing) {
			picture.frame(width: 392, height: 101)
		}
		.background(Color.brandPink)
		.clipShape(.rect(cornerRadius: 24, style: .circular))

		// The Estimate menu, on top
		.overlay(alignment: .topTrailing) {
			tag.padding(.top, 10).padding(.trailing, 11)
		}

		// Pops the food in
		.task { await play() }

		// Opened from the menu
		.smallDialog("How estimates work", isPresented: $explains) {
			Text(
				"Google Gemini \(way == .snapIt ? "looks at your photo" : "reads what you typed") and suggests the foods, portions and calories. It’s a good guess, not an exact count."
			)
			Text(
				"If something looks off, tap it to change it. The total updates too."
			)
		}
	}

	// MARK: Pieces of the body

	private var picture: some View {
		let place = food.place
		let atRest = shown || reduceMotion
		let popsUp = !atRest && !food.hangs

		return FoodPicture(food: food, trigger: arrived)
			.frame(width: place.size, height: place.size)
			.rotationEffect(.degrees(place.turn))

			// Before it pops in, it's smaller, tilted and out of sight
			.scaleEffect(popsUp ? 0.8 : 1, anchor: .bottom)
			.rotationEffect(.degrees(popsUp ? 8 : 0), anchor: .bottom)
			.offset(y: atRest ? 0 : food.hangs ? -150 : 95)

			// With Reduce Motion on, it only fades
			.fadesAsOne(reduceMotion)
			.opacity(reduceMotion && !shown ? 0 : 1)

			// Where it sits on the card
			.position(x: place.x, y: place.y)
	}

	/// Going back to change the words or the photo isn't in here, the back arrow already does that.
	private var tag: some View {
		Menu {
			Button("Enter calories myself", systemImage: "keyboard") {
				afterMenuCloses(enterTotal)
			}
			Button("How estimates work", systemImage: "questionmark.circle") {
				afterMenuCloses { explains = true }
			}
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

	// MARK: Actions (what happens)

	private func play() async {
		try? await Task.sleep(for: .seconds(wait))
		guard !Task.isCancelled else { return }

		// With Reduce Motion on, the food only fades in.
		let pop: Animation =
			reduceMotion
			? .easeOut(duration: 0.25) : .spring(duration: 0.55, bounce: 0.3)
		withAnimation(pop) { shown = true }
		if !reduceMotion { arrived += 1 }
	}
}

// MARK: - Fading

extension View {
	/// Fades all the parts as one picture, so nothing shows through.
	@ViewBuilder fileprivate func fadesAsOne(_ on: Bool) -> some View {
		if on { compositingGroup() } else { self }
	}
}

// MARK: - Preview

#Preview {
	EstimateCard(food: .pancakes).padding(24)
}
