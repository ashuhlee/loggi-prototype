import SwiftUI

/// The logic behind Type it. The words themselves belong to the sheet, because other pages use them too.
@Observable final class TypeItViewModel {
	private(set) var isEstimating = false

	func startEstimate() {
		isEstimating = true
	}

	/// Waits for the estimate, then opens the next page.
	func estimate(_ words: String, then showResult: ([MealItem]) -> Void) async {
		guard isEstimating else { return }
		let found = (try? await Estimator.foods(in: words)) ?? []
		guard !Task.isCancelled else { return }
		
		let items = found.isEmpty ? MealItem.sample : found.map { MealItem($0) }
		showResult(items)

		// Once it's out of view, get the button ready for anyone who comes back.
		try? await Task.sleep(for: .seconds(1.2))
		isEstimating = false
	}
}
