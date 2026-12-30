import SwiftUI

// MARK: - ItemSheet

/// Add item and Edit item, over Look right?. Measured from the Figma screens "Review - Edit item" and "Review - Choose emoji".
///
/// It's one sheet with two sizes. Change emoji makes it grow and swaps the fields for food emojis, while the tile,
/// colors and check mark stay. The arrow shrinks it again, the check mark saves and closes it from either size.
struct ItemSheet: View {
	// MARK: Passed in

	let save: (MealItem) -> Void

	// MARK: State (what it remembers)

	private enum Field { case name, calories, search }

	@State private var viewModel: ItemViewModel

	@State private var isPicking = false
	@State private var size: PresentationDetent
	@State private var sizes: Set<PresentationDetent>

	@FocusState private var field: Field?

	@Environment(\.dismiss) private var dismiss

	// MARK: Size

	// Apple adds a little for the home bar
	private let small = PresentationDetent.height(516)

	// MARK: Setup

	/// State that starts with something passed in has to be set here.
	init(item: MealItem, isNew: Bool, save: @escaping (MealItem) -> Void) {
		self.save = save
		_viewModel = State(initialValue: ItemViewModel(item: item, isNew: isNew))
		_size = State(initialValue: small)
		_sizes = State(initialValue: [small])
	}

	// MARK: Body (what it shows)

	var body: some View {
		NavigationStack {
			VStack(spacing: 0) {
				tile.padding(.top, 14)
				colors.padding(.top, 16)

				if isPicking {
					emojis.transition(.quickSwap)
				} else {
					fields.transition(.quickSwap)
				}
			}
			.buttonStyle(.plain)
			.foregroundStyle(Color.ink)
			.frame(maxHeight: .infinity, alignment: .top)

			.navigationBarTitleDisplayMode(.inline)
			.toolbar { bar }
		}

		// A small tap you can feel when the emoji changes
		.sensoryFeedback(.selection, trigger: viewModel.item.emoji)

		// The sheet itself
		.presentationDetents(sizes, selection: $size)
		.presentationDragIndicator(.hidden)

		// Has to be a plain color. With a view, Apple's glass stays underneath, with its outline and shadow.
		.presentationBackground(isPicking ? .white : Color.paleSheet)

		// Back to one size once it has shrunk
		.task(id: isPicking) {
			guard !isPicking else { return }
			try? await Task.sleep(for: .seconds(0.6))
			// Any sooner and it jumps to small instead of sliding
			if !Task.isCancelled { sizes = [small] }
		}

		// Pulled down instead of using the arrow
		.onChange(of: size) { if size == small, isPicking { showFields() } }
	}

	// MARK: The bar at the top

	@ToolbarContentBuilder private var bar: some ToolbarContent {
		// Two separate buttons, so iOS changes one into the other with its own glass effect.
		if isPicking {
			ToolbarItem(placement: .topBarLeading) {
				BarButton(title: "Back", icon: .backArrow, action: showFields)
			}
		} else {
			ToolbarItem(placement: .topBarLeading) {
				BarButton(title: "Close", icon: .closeIcon) { dismiss() }
			}
		}

		ToolbarItem(placement: .principal) {
			Text(isPicking ? "Choose emoji" : viewModel.title)
				.font(.system(size: 17, weight: .semibold))
				.foregroundStyle(Color.barInk)
				.contentTransition(.identity)
				.animation(nil, value: isPicking)  // Just cuts
				.accessibilityAddTraits(.isHeader)
		}

		ToolbarItem(placement: .topBarTrailing) {
			BarButton(title: "Save", icon: .checkIcon) {
				save(viewModel.item)
				dismiss()
			}
			.buttonStyle(.glassProminent)
			.tint(.brandNavy)
			.disabled(!viewModel.canSave)
		}
	}

	// MARK: Growing and shrinking

	private func showEmojis() {
		field = nil
		withAnimation(.smooth(duration: 0.35)) { isPicking = true }
		sizes = [small, .large]
		size = .large
	}

	private func showFields() {
		field = nil
		viewModel.search = ""
		withAnimation(.smooth(duration: 0.35)) { isPicking = false }
		size = small
	}

	// MARK: Always there

	private var tile: some View {
		Button(action: showEmojis) {
			VStack(spacing: 0) {
				Text(viewModel.item.emoji)
					.font(.system(size: 59))
					// A new id makes this a new view, so the emoji can pop in
					.id(viewModel.item.emoji)
					.transition(
						.asymmetric(
							insertion: .scale(scale: 0.6).combined(with: .opacity),
							removal: .identity
						)
					)

					.frame(width: 104, height: 104)
					.background(
						viewModel.item.tile,
						in: .rect(cornerRadius: 34, style: .circular)
					)

				if !isPicking {
					Text("Change emoji")
						.font(.system(size: 15, weight: .semibold))
						.foregroundStyle(Color.link)
						.frame(height: 22)
						.padding(.top, 10)
						.transition(.quickSwap)
				}
			}
			.contentShape(.rect)
		}
		.allowsHitTesting(!isPicking)

		// What VoiceOver says
		.accessibilityElement(children: .ignore)
		.accessibilityLabel(isPicking ? "Emoji" : "Change emoji")
		.accessibilityValue(viewModel.item.emoji)
		.accessibilityAddTraits(isPicking ? [] : .isButton)
	}

	private var colors: some View {
		HStack(spacing: 16) {
			ForEach(MealItem.tiles, id: \.name) { name, color in
				Button {
					viewModel.item.tile = color
				} label: {
					Circle()
						.fill(color)
						.frame(width: 40, height: 40)
						.frame(width: 52, height: 52)
						.overlay {
							if viewModel.item.tile == color {
								Circle()
									.strokeBorder(Color.ink, lineWidth: 2.5)
									.transition(.identity)
							}
						}
						.contentShape(.circle)
				}
				.accessibilityLabel(name)
				.accessibilityAddTraits(viewModel.item.tile == color ? .isSelected : [])
			}
		}
		.padding(.top, 4)
	}

	// MARK: Small: the fields

	private var fields: some View {
		ScrollView {
			VStack(spacing: 0) {
				VStack(spacing: 0) {
					row("Name", opens: .name) {
						TextField(
							"Name",
							text: $viewModel.item.name,
							prompt: hint("What is it?")
						)
						.focused($field, equals: .name)
						.submitLabel(.done)
					}
					line

					row("Calories each", opens: .calories) {
						HStack(spacing: 4) {
							TextField(
								"Calories each",
								value: $viewModel.item.caloriesEach,
								format: .number,
								prompt: hint("Optional")
							)
							.focused($field, equals: .calories)
							.keyboardType(.numberPad)
							if viewModel.item.caloriesEach != nil { Text("kcal") }
						}
					}
					line

					row("How many") {
						HStack(spacing: 12) {
							Text("\(viewModel.item.count)")
							CountStepper(
								count: $viewModel.item.count,
								name: viewModel.item.name,
								lowest: viewModel.lowestCount
							)
						}
					}
				}
				.padding(.horizontal, 16)
				.background(.white, in: .rect(cornerRadius: 26, style: .circular))

				Text(viewModel.note)
					.font(.system(size: 13))
					.foregroundStyle(Color.softInk)
					.frame(height: 18)
					.padding(.top, 16)
			}
			.padding(.horizontal, 16)
			.padding(.top, 16)
		}
		.scrollBounceBehavior(.basedOnSize)
		.scrollDismissesKeyboard(.immediately)
	}

	private func row(
		_ title: String,
		opens target: Field? = nil,
		@ViewBuilder value: () -> some View
	) -> some View {
		HStack(spacing: 12) {
			Text(title).layoutPriority(1)
			Spacer(minLength: 0)
			value()
				.fontWeight(.semibold)
				.multilineTextAlignment(.trailing)
		}
		.font(.system(size: 17))
		.frame(height: 56)
		.contentShape(.rect)
		.onTapGesture { if let target { field = target } }
	}

	/// Apple's own gray is too light to read.
	private func hint(_ words: String) -> Text {
		Text(words).foregroundStyle(Color.softInk)
	}

	private var line: some View {
		Rectangle().fill(Color.hairline).frame(height: 1)
	}

	// MARK: Large: the emojis

	private var emojis: some View {
		VStack(spacing: 0) {
			searchField.padding(.horizontal, 24).padding(.top, 16)

			ScrollView {
				VStack(alignment: .leading, spacing: 16) {
					if viewModel.search.isEmpty {
						ForEach(FoodEmoji.groups) { group in
							VStack(alignment: .leading, spacing: 4) {
								Text(group.name)
									.font(.system(size: 15, weight: .semibold))
									.foregroundStyle(Color.softInk)
									.accessibilityAddTraits(.isHeader)
								grid(group.emojis)
							}
						}
					} else if viewModel.matches.isEmpty {
						Text("No emojis for “\(viewModel.search)”")
							.font(.system(size: 15))
							.foregroundStyle(Color.softInk)
							.frame(maxWidth: .infinity)
							.padding(.top, 24)
					} else {
						grid(viewModel.matches)
					}
				}
				.padding(.horizontal, 24)
				.padding(.top, 20)
				.padding(.bottom, 8)
			}
			.scrollDismissesKeyboard(.immediately)
		}
	}

	private var searchField: some View {
		HStack(spacing: 8) {
			Image(systemName: "magnifyingglass").foregroundStyle(Color.softInk)
			TextField(
				"Search emojis",
				text: $viewModel.search,
				prompt: hint("Search emojis")
			)
			.textInputAutocapitalization(.never)
			.focused($field, equals: .search)
			.submitLabel(.search)
			.autocorrectionDisabled()

			if !viewModel.search.isEmpty {
				Button("Clear search", systemImage: "xmark.circle.fill") {
					viewModel.search = ""
				}
				.labelStyle(.iconOnly)
				.foregroundStyle(Color.softInk)
			}
		}
		.font(.system(size: 17, weight: .medium))
		.padding(.horizontal, 16)
		.frame(height: 44)
		.background(Color.surface, in: .capsule)
		.contentShape(.capsule)
		.onTapGesture { field = .search }
	}

	private func grid(_ emojis: [FoodEmoji]) -> some View {
		LazyVGrid(
			columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7),
			spacing: 0
		) {
			ForEach(emojis) { food in
				Button {
					withAnimation(.spring(duration: 0.35, bounce: 0.4)) {
						viewModel.item.emoji = food.emoji
					}
				} label: {
					Text(food.emoji)
						.font(.system(size: 32))
						.frame(maxWidth: .infinity)
						.frame(height: 52)
						.background {
							if viewModel.item.emoji == food.emoji {
								RoundedRectangle(cornerRadius: 16)
									.fill(Color.picked)
									.frame(width: 48, height: 48)
									.transition(.identity)
							}
						}
						.contentShape(.rect)
				}

				.accessibilityAddTraits(
					viewModel.item.emoji == food.emoji ? .isSelected : []
				)
			}
		}
	}
}

// MARK: - Quick swap

extension AnyTransition {
	/// Like .swap, but without the pause, so the sheet isn't empty while it changes size.
	fileprivate static var quickSwap: AnyTransition {
		.asymmetric(
			insertion: .opacity.animation(.easeOut(duration: 0.15)),
			removal: .identity
		)
	}
}

// MARK: - Preview

#Preview {
	Color.white.sheet(isPresented: .constant(true)) {
		ItemSheet(item: MealItem.sample[2], isNew: false, save: { _ in })
	}
}
