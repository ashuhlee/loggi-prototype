import SwiftUI

/// "Enter calories myself" from the Estimate menu. Measured from the Figma screens "Enter total" and "Enter total, keyboard".
///
/// Figma also has a switch to "Each item" here. This page comes from the list of items, so the back arrow does that.
struct EnterTotalView: View {
	// MARK: Passed in

	let save: () -> Void

	// MARK: State (what it remembers)

	private enum Field { case calories, words }

	@State private var viewModel: EnterTotalViewModel
	@FocusState private var field: Field?

	@Environment(\.meal) private var meal

	// MARK: Setup

	init(total: Int, words: String, save: @escaping () -> Void) {
		self.save = save
		_viewModel = State(
			initialValue: EnterTotalViewModel(total: total, words: words)
		)
	}

	// MARK: Body (what it shows)

	var body: some View {
		SheetPage(title: "Enter it manually", isTyping: field != nil) {
			VStack(alignment: .leading, spacing: 16) {
				MealAndTime()
				caloriesBox
				TextField(
					"What did you eat?",
					text: $viewModel.words,
					prompt: Text("What did you eat?").foregroundStyle(Color.softInk),
					axis: .vertical
				)
				.focused($field, equals: .words)
				.mealTextBox()
			}
			.padding(.horizontal, 24)
		} actions: {
			saveButton
		}
	}

	// MARK: Pieces of the body

	private var saveButton: some View {
		WideButton(
			color: viewModel.hasCalories ? .brandLime : .quiet,
			action: save
		) {
			Text(viewModel.saveTitle(for: meal.wrappedValue))
				.foregroundStyle(viewModel.canSave ? Color.ink : .softInk)
		}
		.disabled(!viewModel.canSave)
	}

	private var caloriesBox: some View {
		VStack(alignment: .leading, spacing: 0) {
			Text("Calories")
				.font(.system(size: 15, weight: .semibold))
				.frame(height: 22)

			HStack(alignment: .firstTextBaseline, spacing: 5) {
				TextField(
					"Calories",
					text: $viewModel.calories,
					prompt: Text("0").foregroundStyle(Color.softInk)
				)
				.focused($field, equals: .calories)
				.keyboardType(.numberPad)
				.font(.custom("Lokeya", size: 44))
				.tint(.link)
				.fixedSize()  // As wide as the number, so kcal stays next to it

				Text("kcal")
					.font(.custom("Lokeya", size: 20))
					.accessibilityHidden(true)
			}
			.frame(height: 48)
		}
		.padding(.horizontal, 20)
		.padding(.top, 14)
		.frame(maxWidth: .infinity, alignment: .topLeading)
		.frame(height: 100, alignment: .topLeading)
		.background(Color.surface, in: .rect(cornerRadius: 26, style: .circular))

		// Outlined while typing
		.overlay {
			if field == .calories {
				RoundedRectangle(cornerRadius: 26, style: .circular)
					.strokeBorder(Color.ink, lineWidth: 2)
					.transition(.identity)
			}
		}

		// A tap anywhere on it starts typing
		.contentShape(.rect)
		.onTapGesture { field = .calories }
		.onChange(of: viewModel.calories, viewModel.tidy)
	}
}

// MARK: - Preview

#Preview {
	NavigationStack {
		EnterTotalView(total: 600, words: MealItem.typed, save: {})
	}
}
