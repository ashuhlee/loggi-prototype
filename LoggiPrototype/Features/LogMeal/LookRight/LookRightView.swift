import SwiftUI

// MARK: - LookRightView

/// "Look right?", the last step of every way of logging. Measured from the Figma screen "Review".
struct LookRightView: View {
	// MARK: Passed in

	let food: Food
	var way = Way.typeIt
	let save: () -> Void

	/// Opens the page to type the calories, with the total and the foods that are here now.
	var enterTotal: (_ total: Int, _ foods: String) -> Void = { _, _ in }

	// MARK: State (what it remembers)

	@Environment(\.meal) private var meal

	@State private var viewModel: LookRightViewModel
	
	init(
		items: [MealItem] = MealItem.sample,
		food: Food,
		way: Way = .typeIt,
		save: @escaping () -> Void,
		enterTotal: @escaping (_ total: Int, _ foods: String) -> Void = { _, _ in }
	)
	{
		self.food = food
		self.way = way
		self.save = save
		self.enterTotal = enterTotal
		
		_viewModel = State(initialValue: LookRightViewModel(items: items))
	}

	// MARK: Body (what it shows)

	var body: some View {
		SheetPage(title: "Look right?") {
			VStack(alignment: .leading, spacing: 16) {
				MealAndTime()
				EstimateCard(
					food: food,
					total: viewModel.total,
					wait: 0,
					way: way
				) {
					enterTotal(viewModel.total, viewModel.foods)
				}
				itemList
				if viewModel.hasLatte { latteQuestion }
			}
			.padding(.horizontal, 24)
		} actions: {
			let canSave = viewModel.canSave

			WideButton(color: canSave ? .brandLime : .quiet, action: save) {
				Text("Save \(meal.wrappedValue.rawValue)")
					.foregroundStyle(canSave ? Color.ink : .softInk)
			}
			.disabled(!canSave)
		}

		// Edit item and Add item
		.sheet(item: $viewModel.opened) { item in
			ItemSheet(item: item, isNew: false, save: viewModel.keep)
		}
		.sheet(isPresented: $viewModel.isAdding) {
			ItemSheet(item: .new, isNew: true, save: viewModel.keep)
		}
	}

	// MARK: Pieces of the body

	private var itemList: some View {
		VStack(spacing: 0) {
			ForEach($viewModel.items) { $item in
				MealItemRow(
					item: $item,
					open: { viewModel.opened = item },
					remove: { viewModel.remove(item) }
				)
				.overlay(alignment: .top) {
					if item.id != viewModel.items.first?.id { divider }
				}
				.transition(.asymmetric(insertion: .opacity, removal: .identity))
			}

			Button {
				viewModel.isAdding = true
			} label: {
				HStack(spacing: 12) {
					Image(systemName: "plus")
						.font(.system(size: 16, weight: .medium))
						.frame(width: 44)
					Text("Add something").font(.system(size: 16, weight: .semibold))
					Spacer()
				}
				.foregroundStyle(Color.link)
				.padding(.horizontal, 16)
				.frame(height: 52)
				.contentShape(.rect)
			}
			.overlay(alignment: .top) { if !viewModel.items.isEmpty { divider } }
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
			Segments(
				title: "How big was the latte?",
				choices: ["Small", "Medium", "Large"],
				picked: $viewModel.latteSize
			)
		}
		.padding(14)
		.background(Color.surface, in: .rect(cornerRadius: 28, style: .circular))
	}
}

// MARK: - MealItemRow

private struct MealItemRow: View {
	@Binding var item: MealItem
	let open: () -> Void
	let remove: () -> Void

	var body: some View {
		HStack(spacing: 12) {
			// The emoji, name and calories. A tap opens Edit item.
			Button(action: open) {
				HStack(spacing: 12) {
					Text(item.emoji)
						.font(.system(size: 26.4))
						.frame(width: 44, height: 44)
						.background(
							item.tile,
							in: .rect(cornerRadius: 15, style: .circular)
						)
						.accessibilityHidden(true)

					VStack(alignment: .leading, spacing: 0) {
						Text(item.name)
							.font(.system(size: 17, weight: .semibold))
							.lineLimit(1)
							// Long names shrink a little on narrow iPhones
							.minimumScaleFactor(0.85)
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

			// How many
			Text("\(item.count)")
				.font(.system(size: 18, weight: .semibold))
				.frame(width: 26, alignment: .trailing)
			CountStepper(count: count, name: item.name)
		}
		.padding(.leading, 12)
		.padding(.trailing, 14)
		.frame(height: 62)
		.animation(nil, value: item)  // The numbers and text just change
	}

	/// Going down to 0 takes the item off the list.
	private var count: Binding<Int> {
		Binding {
			item.count
		} set: {
			$0 == 0 ? remove() : (item.count = $0)
		}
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

// MARK: - CountStepper

/// Minus and plus in one gray pill. Goes down to 0, which removes the item.
struct CountStepper: View {
	@Binding var count: Int
	let name: String
	var lowest = 0

	var body: some View {
		HStack(spacing: 0) {
			button(
				"minus",
				by: -1,
				label: count == 1 && lowest == 0 ? "Remove \(name)" : "Less \(name)"
			)
			button("plus", by: 1, label: "More \(name)")
		}
		.frame(width: 88, height: 32)
		.background(Color.quiet, in: .capsule)
		.overlay { Rectangle().fill(Color.hairline).frame(width: 1, height: 16) }
	}

	private func button(_ symbol: String, by change: Int, label: String)
		-> some View
	{
		Button {
			count = max(lowest, count + change)
		} label: {
			Image(systemName: symbol)
				.font(.system(size: 14, weight: .semibold))
				.frame(width: 44, height: 32)
				.contentShape(.rect)
		}
		.accessibilityLabel(label)
	}
}

// MARK: - Preview

#Preview {
	NavigationStack { LookRightView(food: .broth, save: {}) }
}
