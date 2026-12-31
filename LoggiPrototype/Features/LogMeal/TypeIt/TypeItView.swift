import SwiftUI

/// The "Type it" sheet with a meal typed in, measured from the Figma screens "Type it" and "Type it, estimating".
struct TypeItView: View {
	// MARK: Passed in

	@Binding var typed: String

	/// Leave out when it opens after Snap it, where there's a back arrow instead.
	var close: (() -> Void)?

	/// Called when the estimate is ready.
	let estimated: ([MealItem]) -> Void

	// MARK: State (what it remembers)

	@State private var viewModel = TypeItViewModel()
	@FocusState private var isTyping: Bool

	// MARK: Body (what it shows)

	var body: some View {
		SheetPage(title: "Type it", close: close, isTyping: isTyping) {
			VStack(alignment: .leading, spacing: 16) {
				MealAndTime()
				TextField("What did you eat?", text: $typed, axis: .vertical)
					.focused($isTyping)
					.mealTextBox()
				spotted
			}
			.padding(.horizontal, 24)
		} actions: {
			WideButton(
				color: viewModel.isEstimating ? .quiet : .brandLime,
				action: estimate
			) {
				HStack(spacing: 6) {
					if viewModel.isEstimating {
						ProgressView()
						Text("Estimating…").foregroundStyle(Color.softInk)
					} else {
						Image(systemName: "sparkles").scaleEffect(y: -1)
						Text("Estimate meal")
					}
				}
			}
			.allowsHitTesting(!viewModel.isEstimating)

			// Doesn't go anywhere yet.
			WideButton(action: {}) { Text("Enter it manually") }
		}

		// Estimates once the button is tapped
		.task(id: viewModel.isEstimating) {
			await viewModel.estimate(typed, then: estimated)
		}
	}

	// MARK: Actions (what happens)

	private func estimate() {
		viewModel.startEstimate()
		// A moment later, or the button doesn't move along with the keyboard
		Task { isTyping = false }
	}

	// MARK: Pieces of the body

	private var spotted: some View {
		VStack(alignment: .leading, spacing: 12) {
			Text("Spotted so far")
				.font(.system(size: 15, weight: .semibold))
				.frame(height: 22)

			VStack(alignment: .leading, spacing: 8) {
				HStack(spacing: 8) {
					chip("Eggs × 2", .tilePeach)
					chip("Toast", .brandLilac)
					chip("Oat latte", .tileBlue)
				}
				chip("Whipped cream", .brandPink)
			}
		}
	}

	private func chip(_ name: String, _ color: Color) -> some View {
		Text(name)
			.font(.system(size: 16, weight: .semibold))
			.padding(.horizontal, 16)
			.frame(height: 44)
			.background(color, in: .capsule)
	}
}

// MARK: - Preview

#Preview {
	NavigationStack {
		TypeItView(typed: .constant(MealItem.typed), close: {}, estimated: {_ in})
	}
}
