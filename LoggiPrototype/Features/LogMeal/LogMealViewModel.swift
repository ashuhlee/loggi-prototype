import PhotosUI
import SwiftUI

/// The logic behind the logging sheet: which pages are open, and getting the photo.
@Observable final class LogMealViewModel {
	/// Seconds to add to every photo, only to try out the loader.
	private let extraWait: Double

	init(extraWait: Double = 0) {
		self.extraWait = extraWait
	}

	// MARK: The pages

	/// The pages that can slide in after the first one.
	enum Step: Hashable {
		case photo, allowCamera, cameraOff, typeIt
		case lookRight(Way)
		case enterTotal(Int, words: String)
	}

	/// The pages that are open now. Adding one opens it, taking it out goes back.
	var steps: [Step] = []

	var hasPhotoPage: Bool { steps.first == .photo }

	func typeInstead() {
		steps.append(.typeIt)
	}

	func lookRight(after way: Way) {
		steps.append(.lookRight(way))
	}

	/// Starts with what people typed. After a photo, it's the foods that were found.
	func enterTotal(_ total: Int, foods: String, after way: Way) {
		steps.append(.enterTotal(total, words: way == .typeIt ? typed : foods))
	}

	// MARK: What people added

	var typed = MealItem.typed
	var items = MealItem.sample
	let plate = Plate()

	// MARK: Asking for a photo

	var showsCamera = false
	var showsPhotos = false
	var showsFiles = false

	func choosePhoto() {
		showsPhotos = true
	}

	func chooseFile() {
		showsFiles = true
	}

	func takePhoto() {
		switch CameraAccess.status {
		case .authorized: openCamera()
		case .notDetermined: steps.append(.allowCamera)
		default: steps.append(.cameraOff)
		}
	}

	/// iPhone's own question. After a no, the other ways to add a photo still work.
	func askForCamera() {
		Task {
			if await CameraAccess.askForAccess() {
				openCamera()
			} else {
				steps.removeAll { $0 == .allowCamera }
			}
		}
	}

	private func openCamera() {
		if CameraAccess.works {
			showsCamera = true
		} else {
			load { UIImage(resource: .samplePlate).fitted() }
		}
	}

	/// Takes away "Allow camera access" and "Camera is off" while the camera or a picker covers them.
	/// That way the photo always slides in from the first page.
	private func closeCameraPages() {
		withTransaction(\.disablesAnimations, true) {
			steps.removeAll { $0 == .allowCamera || $0 == .cameraOff }
		}
	}

	// MARK: Getting the photo

	var chosenPhoto: PhotosPickerItem?

	/// A photo that was just taken, until the camera is out of the way.
	private var takenPhoto: UIImage?
	private var loading: Task<Void, Never>?

	/// How long iPhone's photo and file pickers take to slide away, in seconds.
	private let pickerCloses = 0.3

	/// The camera is done. There's no photo if they tapped Cancel.
	func closeCamera(with photo: UIImage?) {
		takenPhoto = photo
		closeCameraPages()

		// Already there when the camera closes
		if hasPhotoPage { useTakenPhoto() }
		showsCamera = false
	}

	func useTakenPhoto() {
		guard let photo = takenPhoto else { return }
		takenPhoto = nil
		load { photo.fitted() }
	}

	func loadChosenPhoto() {
		guard let item = chosenPhoto else { return }
		chosenPhoto = nil  // So the same photo can be chosen again

		load(slidesAfter: pickerCloses) {
			guard let data = try? await item.loadTransferable(type: Data.self) else {
				return nil
			}
			return UIImage.fitted(from: data)
		}
	}

	func load(_ file: URL) {
		load(slidesAfter: pickerCloses) {
			// Files outside the app need asking for, every time.
			let isAllowed = file.startAccessingSecurityScopedResource()
			defer { if isAllowed { file.stopAccessingSecurityScopedResource() } }

			guard let data = try? Data(contentsOf: file) else { return nil }
			return UIImage.fitted(from: data)
		}
	}

	/// Makes room for the new photo right away, and shows it as soon as it's ready.
	/// The first photo slides in on its own page. After that, a new one takes its place there.
	private func load(
		slidesAfter wait: Double = 0,
		_ read: @escaping @Sendable () async -> UIImage?
	) {
		closeCameraPages()
		loading?.cancel()

		let isFirst = !hasPhotoPage
		if isFirst { plate.startOver() } else { plate.makeRoom() }

		// Reads the photo in the background, so nothing on screen has to wait
		loading = Task {
			async let photo = Task.detached { [extraWait] in
				if extraWait > 0 { try? await Task.sleep(for: .seconds(extraWait)) }
				return await read()
			}.value

			// The first photo waits for the picker to slide away
			if isFirst {
				try? await Task.sleep(for: .seconds(wait))
				guard !Task.isCancelled else { return }
				steps = [.photo]
			}

			// Shows it as soon as it's ready
			let ready = await photo
			guard !Task.isCancelled else { return }
			withAnimation(.easeOut(duration: 0.3)) { plate.show(ready) }

			// It couldn't be read, and there's no other one to go back to
			if plate.photo == nil { steps = [] }
		}
	}
}
