import SwiftUI

// MARK: - Adding a photo

/// The ways to add a photo.
struct PhotoSources {
	let library: () -> Void
	let camera: () -> Void
	let files: () -> Void
}

/// Opens a menu with the ways to add a photo, right where it's tapped.
private struct PhotoMenu<Label: View>: View {
	let sources: PhotoSources
	@ViewBuilder let label: Label

	var body: some View {
		Menu {
			Button(
				"Photo Library",
				systemImage: "photo.on.rectangle",
				action: sources.library
			)
			Button(
				"Take Photo",
				systemImage: "camera",
				action: { afterMenuCloses(sources.camera) }
			)
			Button("Choose File", systemImage: "folder", action: sources.files)
		} label: {
			label
		}
		.menuOrder(.fixed)  // Or it turns around when it opens upward
	}
}

// MARK: - The first page

/// The first page of "Snap it", before there's a photo. Measured from the Figma screen "Snap it, start".
struct SnapItStartView: View {
	let close: () -> Void
	let sources: PhotoSources

	var body: some View {
		SheetPage(
			title: "Snap it",
			close: close,
			footnote:
				"Only the photo you use is sent, without\nits location. Loggi doesn’t keep it."
		) {
			StatusMessage(
				title: "What’s on your plate?",
				detail: "Get the whole plate in the shot.\nFrom above works best."
			) {
				IconCircle(icon: "photo.badge.plus", color: .white)
			}
			.frame(minHeight: 280)
			.background(Color.surface, in: .rect(cornerRadius: 28, style: .circular))
			.padding(.horizontal, 24)
		} actions: {
			WideButton(color: .brandLime, action: sources.camera) {
				Label("Take a photo", systemImage: "camera.fill")
			}
			WideButton(action: sources.library) {
				Label("Choose a photo", systemImage: "photo.on.rectangle")
			}
		}
	}
}

// MARK: - The second page

/// The second page of "Snap it", with the photo. Measured from the Figma screens "Snap it", "Snap it, estimating"
/// and "Snap it, can't tell".
struct SnapItPhotoView: View {
	// MARK: Passed in

	let sources: PhotoSources
	let typeInstead: () -> Void

	/// Called when the estimate is ready.
	let estimated: ([MealItem]) -> Void

	// MARK: State (what it remembers)

	@State private var viewModel: SnapItViewModel
	@FocusState private var isTyping: Bool

	private var plate: Plate { viewModel.plate }

	// MARK: Setup

	init(
		plate: Plate,
		sources: PhotoSources,
		typeInstead: @escaping () -> Void,
		estimated: @escaping ([MealItem]) -> Void
	) {
		self.sources = sources
		self.typeInstead = typeInstead
		self.estimated = estimated
		_viewModel = State(initialValue: SnapItViewModel(plate: plate))
	}

	// MARK: Body (what it shows)

	var body: some View {
		SheetPage(
			title: "Snap it",
			isTyping: isTyping,
			footnote: plate.isUnclear
				? nil
				: "Only this photo is sent, without\nits location. Loggi doesn’t keep it."
		) {
			VStack(alignment: .leading, spacing: 16) {
				photoBox

				if plate.isUnclear {
					StatusMessage(
						title: "Not sure what that is",
						detail: "Try more light, and get the\nwhole plate in the shot.",
						detailColor: .ink,
						gap: 8
					) {
						Image("Buddy/toast-unsure").resizable()
					}
					.transition(.swap)
				} else {
					anythingHidden.transition(.swap)
				}
			}
			.padding(.horizontal, 24)
			.allowsHitTesting(!viewModel.isEstimating)
		} actions: {
			Group {
				if plate.isUnclear {
					PhotoMenu(sources: sources) {
						Label("Try another photo", systemImage: "camera.fill")
							.wideButton(.brandLime)
					}
					WideButton(action: typeInstead) { Text("Type it instead") }
				} else {
					estimateButton
				}
			}
			.transition(.identity)  // Buttons just change
		}

		// Estimates once the button is tapped
		.task(id: viewModel.isEstimating) {
			await viewModel.estimate(then: estimated)
		}

		// Shows the loader, but only for photos that take long
		.task(id: plate.photo == nil) { await viewModel.watchForSlowPhoto() }
	}

	// MARK: The photo

	private var photoBox: some View {
		// As in Figma, but the photo gets a bit shorter when a small iPhone needs the room.
		let heights: ClosedRange<CGFloat> = plate.isUnclear ? 200...240 : 240...300

		return Color.surface
			.overlay {
				if let photo = plate.photo {
					Image(uiImage: photo)
						.resizable()
						.scaledToFill()
						.frame(
							minWidth: 0,
							maxWidth: .infinity,
							minHeight: 0,
							maxHeight: .infinity
						)

						// Hides the soft edges the blur makes
						.scaleEffect(plate.isUnclear ? 1.12 : 1)
						.blur(radius: plate.isUnclear ? 8 : 0)
						.allowsHitTesting(false)

						// What VoiceOver says
						.accessibilityElement()
						.accessibilityLabel("Your photo")

						// Gone right away, then the new one fades in
						.transition(.asymmetric(insertion: .opacity, removal: .identity))
				} else if viewModel.isSlow {
					EggLoader(
						text: "Getting your photo…",
						textDelay: 3 - viewModel.loaderDelay
					)
					.transition(.identity)  // Gone before the photo fades in
				}
			}

			// Size and shape
			.frame(minHeight: heights.lowerBound, maxHeight: heights.upperBound)
			.clipShape(.rect(cornerRadius: 34, style: .circular))

			// The button on top
			.overlay(alignment: .bottomLeading) {
				if !plate.isUnclear { changePhoto.padding(12).transition(.identity) }
			}
	}

	private var changePhoto: some View {
		PhotoMenu(sources: sources) {
			Label {
				Text("Change photo")
			} icon: {
				// Icons copy the weight of their text. Regular matches the icons in the menu.
				Image(systemName: "photo.on.rectangle").fontWeight(.regular)
			}
			.font(.system(size: 17, weight: .regular))
			.foregroundStyle(Color.barInk)
			.labelIconToTitleSpacing(6)
			.padding(.horizontal, 20)
			.frame(height: 44)
			.contentShape(.capsule)
		}
		.glassEffect(.regular.interactive(), in: .capsule)
	}

	// MARK: What the photo can't show

	private var anythingHidden: some View {
		VStack(alignment: .leading, spacing: 12) {
			Text.headline("Anything we can’t see?", size: 22)
				.frame(minHeight: 28)
				.accessibilityAddTraits(.isHeader)

			// Things to pick
			WrappingRow(spacing: 8) {
				ForEach(viewModel.hiddenThings, id: \.self) { chip($0) }
			}

			// A note
			TextField(
				"Note",
				text: $viewModel.note,
				prompt: Text("Or add a note").foregroundStyle(Color.softInk)
			)
			.font(.system(size: 17))
			.focused($isTyping)
			.submitLabel(.done)
			.padding(.horizontal, 20)
			.frame(height: 52)
			.overlay {
				RoundedRectangle(cornerRadius: 20, style: .circular)
					.strokeBorder(Color.hairline, lineWidth: 1.5)
			}
			.contentShape(.rect)
			.onTapGesture { isTyping = true }
		}
	}

	private func chip(_ name: String) -> some View {
		let isPicked = viewModel.isPicked(name)

		return Button {
			viewModel.toggle(name)
		} label: {
			Text(name)
				.font(.system(size: 16, weight: .semibold))
				.padding(.horizontal, 16)
				.frame(height: 44)
				.background(isPicked ? Color.brandLilac : .quiet, in: .capsule)
		}
		.buttonStyle(PressStyle())
		.accessibilityAddTraits(isPicked ? .isSelected : [])
	}

	// MARK: Estimating

	private var estimateButton: some View {
		let isWaiting = viewModel.isEstimating || viewModel.isSlow

		return WideButton(color: isWaiting ? .quiet : .brandLime) {
			viewModel.startEstimate()
			// A moment later, or the button doesn't move along with the keyboard
			Task { isTyping = false }
		} label: {
			HStack(spacing: 6) {
				if viewModel.isEstimating {
					ProgressView()
					Text("Estimating…").foregroundStyle(Color.softInk)
				} else {
					Image(systemName: "sparkles").scaleEffect(y: -1)
					Text("Estimate this plate")
				}
			}
			.foregroundStyle(viewModel.isSlow ? Color.softInk : .ink)
		}
		.allowsHitTesting(viewModel.canEstimate)
	}
}

// MARK: - WrappingRow

/// Puts things next to each other, and starts a new row when one is full.
private struct WrappingRow: Layout {
	let spacing: CGFloat

	func sizeThatFits(
		proposal: ProposedViewSize,
		subviews: Subviews,
		cache: inout ()
	) -> CGSize {
		let spots = spots(for: subviews, width: proposal.width ?? .infinity)

		return CGSize(
			width: spots.map(\.maxX).max() ?? 0,
			height: spots.map(\.maxY).max() ?? 0
		)
	}

	func placeSubviews(
		in bounds: CGRect,
		proposal: ProposedViewSize,
		subviews: Subviews,
		cache: inout ()
	) {
		for (view, spot) in zip(subviews, spots(for: subviews, width: bounds.width))
		{
			view.place(
				at: CGPoint(x: bounds.minX + spot.minX, y: bounds.minY + spot.minY),
				proposal: .unspecified
			)
		}
	}

	private func spots(for views: Subviews, width: CGFloat) -> [CGRect] {
		var next = CGPoint.zero

		return views.map { view in
			let size = view.sizeThatFits(.unspecified)
			// Doesn't fit anymore, so start a new row
			if next.x > 0, next.x + size.width > width + 0.5 {
				next = CGPoint(x: 0, y: next.y + size.height + spacing)
			}

			defer { next.x += size.width + spacing }
			return CGRect(origin: next, size: size)
		}
	}
}

// MARK: - Previews

#Preview("Start") {
	NavigationStack {
		SnapItStartView(
			close: {},
			sources: PhotoSources(library: {}, camera: {}, files: {})
		)
	}
}

#Preview("Photo") {
	let plate = Plate()
	NavigationStack {
		SnapItPhotoView(
			plate: plate,
			sources: PhotoSources(library: {}, camera: {}, files: {}),
			typeInstead: {},
			estimated: { _ in }
		)
	}
	.onAppear { plate.show(UIImage(resource: .samplePlate)) }
}
