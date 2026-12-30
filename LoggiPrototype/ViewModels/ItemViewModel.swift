import SwiftUI

/// The logic behind Add item and Edit item. Works on a copy, so closing without saving changes nothing.
@Observable final class ItemViewModel {
	var item: MealItem
	let isNew: Bool

	init(item: MealItem, isNew: Bool) {
		self.item = item
		self.isNew = isNew
	}

	// MARK: The fields

	var title: String { isNew ? "Add item" : "Edit item" }
	var canSave: Bool { !item.name.isEmpty }

	/// A new item needs at least one. For the others, 0 takes it off the list.
	var lowestCount: Int { isNew ? 1 : 0 }

	var note: String {
		if item.count == 0 { return "Saving will remove this item." }
		return isNew
			? "Leave calories blank and we’ll estimate them."
			: "Change the name and we’ll estimate it again."
	}

	// MARK: The emojis

	var search = ""
	var matches: [FoodEmoji] { FoodEmoji.matching(search) }
}
