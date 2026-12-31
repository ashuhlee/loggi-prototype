import SwiftUI

/// The logic behind "Look right?": the list of foods, and what they add up to.
@Observable final class LookRightViewModel {
	var items: [MealItem]
	var latteSize = "Large"
	
	init(items: [MealItem] = MealItem.sample) {
		self.items = items
	}

	/// The item that's open in Edit item.
	var opened: MealItem?
	var isAdding = false

	// MARK: Worked out from the items

	var total: Int { items.reduce(0) { $0 + $1.calories } }
	
	/// The drawing on the card, from the food with the most calories.
	/// A drink only counts when there's nothing to eat.
	var drawing: Food {
		let foods = items.filter { $0.drawing != .drink }
		let choices = foods.isEmpty ? items : foods
		let biggest = choices.max { $0.calories < $1.calories }
		
		return biggest?.drawing ?? .plate
	}

	/// Like "Eggs, toast and oat latte".
	var foods: String {
		let names = items.map(\.name)

		return
			(names.prefix(1)
			+ names.dropFirst().map { $0.prefix(1).lowercased() + $0.dropFirst() })
			.formatted(.list(type: .and))
	}

	var hasLatte: Bool { items.contains { $0.name == "Oat latte" } }

	/// Not while something is still being estimated.
	var canSave: Bool {
		!items.isEmpty && !items.contains(where: \.isEstimating)
	}

	// MARK: Actions (what happens)

	/// Takes the item off the list. It's gone right away, then the rest slides up.
	func remove(_ item: MealItem) {
		withAnimation(.smooth(duration: 0.3)) {
			items.removeAll { $0.id == item.id }
		}
	}

	/// Puts the item in the list, or takes it off when its count is 0.
	/// Without calories, or with a new name, it gets an estimate first.
	func keep(_ changed: MealItem) {
		if changed.count == 0 { return remove(changed) }

		var item = changed
		let index = items.firstIndex { $0.id == item.id }
		let before = index.map { items[$0] }

		// A new name needs a new estimate, unless the calories changed too
		let isRenamed =
			before.map {
				$0.name != item.name && $0.caloriesEach == item.caloriesEach
			} ?? false
		item.isEstimating = item.caloriesEach == nil || isRenamed

		withAnimation(.smooth) {
			if let index { items[index] = item } else { items.append(item) }
		}

		if item.isEstimating { estimate(item) }
	}

	private func estimate(_ item: MealItem) {
		Task {
			let calories = await Estimator.calories(for: item)

			// It could be gone by now
			guard let index = items.firstIndex(where: { $0.id == item.id }) else {
				return
			}

			items[index].caloriesEach = calories
			items[index].isEstimating = false
		}
	}
}
