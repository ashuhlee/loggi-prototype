import PhotosUI
import SwiftUI

// MARK: - LogMealSheet

/// Logging a meal, as steps in one sheet: Type it or Snap it first, then Look right?.
///
/// Everything that moves here is Apple's: the sheet, the page that slides in as a rounded card, the X that
/// melts into a back arrow, and swiping from the left edge to go back. This can go into Loggi as it is.
struct LogMealSheet: View {
	// MARK: Passed in

	let way: Way
	let food: Food?
	let close: () -> Void

	// MARK: State (what it remembers)

	@State private var viewModel: LogMealViewModel

	// MARK: Setup

	init(
		way: Way,
		food: Food?,
		extraWait: Double = 0,
		close: @escaping () -> Void
	) {
		self.way = way
		self.food = food
		self.close = close
		_viewModel = State(initialValue: LogMealViewModel(extraWait: extraWait))
	}

	// MARK: Body (what it shows)

	var body: some View {
		NavigationStack(path: $viewModel.steps) {
			firstPage.navigationDestination(
				for: LogMealViewModel.Step.self,
				destination: page
			)
		}

		// The camera
		.fullScreenCover(
			isPresented: $viewModel.showsCamera,
			onDismiss: viewModel.useTakenPhoto
		) {
			Camera(done: viewModel.closeCamera).ignoresSafeArea()
		}

		// The photo library. Takes the photo as it is, because converting it first is slow.
		.photosPicker(
			isPresented: $viewModel.showsPhotos,
			selection: $viewModel.chosenPhoto,
			matching: .images,
			preferredItemEncoding: .current
		)
		.onChange(of: viewModel.chosenPhoto) { viewModel.loadChosenPhoto() }

		// Files
		.fileImporter(
			isPresented: $viewModel.showsFiles,
			allowedContentTypes: [.image]
		) { result in
			if case .success(let file) = result { viewModel.load(file) }
		}
	}

	// MARK: The pages

	@ViewBuilder private var firstPage: some View {
		switch way {
		case .typeIt:
			TypeItView(typed: $viewModel.typed, close: close) {
				items in
				viewModel.items = items
				viewModel.lookRight(after: .typeIt)
			}
		case .snapIt:
			SnapItStartView(close: close, sources: sources)
		}
	}

	@ViewBuilder private func page(_ step: LogMealViewModel.Step) -> some View {
		switch step {
		// Snap it
		case .photo:
			SnapItPhotoView(
				plate: viewModel.plate,
				sources: sources,
				typeInstead: viewModel.typeInstead,
				estimated: { items in
					viewModel.items = items
					viewModel.lookRight(after: .snapIt)
				}
			)
		case .allowCamera:
			AllowCameraView(next: viewModel.askForCamera)
		case .cameraOff:
			// Changing a photo keeps the back arrow, so the photo that's there isn't lost.
			CameraOffView(
				close: viewModel.hasPhotoPage ? nil : close,
				choosePhoto: viewModel.choosePhoto
			)

		// Type it
		case .typeIt:
			TypeItView(typed: $viewModel.typed) {
				items in
				viewModel.items = items
				viewModel.lookRight(after: .typeIt)
			}

		// After the estimate
		case .lookRight(let way):
			LookRightView(
				items: viewModel.items,
				food: food,
				way: way,
				save: close
			) { total, foods in
				viewModel.enterTotal(total, foods: foods, after: way)
			}
		case .enterTotal(let total, let words):
			EnterTotalView(total: total, words: words, save: close)
		}
	}

	/// The choices in the photo menus and on the first page of Snap it.
	private var sources: PhotoSources {
		PhotoSources(
			library: viewModel.choosePhoto,
			camera: viewModel.takePhoto,
			files: viewModel.chooseFile
		)
	}
}

// MARK: - Preview

#Preview {
	Color.white.sheet(isPresented: .constant(true)) {
		LogMealSheet(way: .snapIt, food: .friedEgg, close: {})
	}
}
