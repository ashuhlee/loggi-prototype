import SwiftUI

/// The logic behind the second page of Snap it, the one with the photo.
@Observable final class SnapItViewModel {
	/// The photo and what was added. Belongs to the sheet, so it's still there after going back and forth.
	let plate: Plate

	init(plate: Plate) {
		self.plate = plate
	}

	// MARK: What the photo can't show

	let hiddenThings: [String] = ["Butter", "Oil", "Dressing", "Sugar", "Cheese"]

	var note: String {
		get { plate.note }
		set { plate.note = newValue }
	}

	func isPicked(_ name: String) -> Bool {
		plate.extras.contains(name)
	}

	func toggle(_ name: String) {
		if isPicked(name) {
			plate.extras.remove(name)
		} else {
			plate.extras.insert(name)
		}
	}

	// MARK: Slow photos

	/// Quick photos come in without a loader, or it would only flash.
	let loaderDelay = 0.5

	/// True once a photo takes long enough to need the loader, like one that's still in iCloud.
	private(set) var isSlow = false

	func watchForSlowPhoto() async {
		isSlow = false
		guard plate.photo == nil else { return }
		try? await Task.sleep(for: .seconds(loaderDelay))
		if !Task.isCancelled { isSlow = true }
	}

	// MARK: Estimating

	private(set) var isEstimating = false

	var canEstimate: Bool { !isEstimating && plate.photo != nil }

	func startEstimate() {
		isEstimating = true
	}

	/// Waits for the estimate, then opens the next page. Without food in the photo, it stays here.
	func estimate(then showResult: ([MealItem]) -> Void) async {
		guard isEstimating, let photo = plate.photo else { return }

		var items: [MealItem] = []

		if #available(iOS 27.0, *),
			let found = try? await Estimator.foods(in: photo)
		{
			items = found.map { MealItem($0) }
		} else if await Estimator.findsFood(in: photo) {
			// Without a model, a photo with food gets the sample
			items = MealItem.sample
		}

		guard !Task.isCancelled else { return }

		if items.isEmpty {
			withAnimation(.smooth(duration: 0.35)) {
				plate.isUnclear = true
				isEstimating = false
			}
			return
		}

		showResult(items)

		// Once it's out of view, get the button ready for anyone who comes back.
		try? await Task.sleep(for: .seconds(1.2))
		isEstimating = false
	}
}
