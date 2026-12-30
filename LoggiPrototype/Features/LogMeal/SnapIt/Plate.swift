import SwiftUI

/// The photo being logged, and what people add about it. There's no photo while it's still loading.
@Observable final class Plate {
	private(set) var photo: UIImage?

	/// True when the estimate couldn't tell what's in the photo.
	var isUnclear = false
	var extras: Set<String> = []
	var note = ""

	/// The last photo, in case the new one can't be read.
	private var previous: UIImage?

	func startOver() {
		photo = nil
		previous = nil
		isUnclear = false
		extras = []
		note = ""
	}

	/// Takes the photo away while a new one loads. Keeps what was added, since it's most likely the same plate.
	func makeRoom() {
		previous = photo ?? previous
		photo = nil
		isUnclear = false
	}

	func show(_ new: UIImage?) {
		photo = new ?? previous
		previous = nil
	}
}
