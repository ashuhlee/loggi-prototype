import SwiftUI

/// iPhone's own camera screen, with Retake and Use Photo. CameraAccess says if it can be used.
struct Camera: UIViewControllerRepresentable {
	/// Gets the photo, or nothing if they tapped Cancel.
	let done: (UIImage?) -> Void

	// MARK: Making it

	func makeUIViewController(context: Context) -> UIImagePickerController {
		let camera = UIImagePickerController()
		camera.sourceType = .camera
		camera.delegate = context.coordinator
		return camera
	}

	func updateUIViewController(
		_ camera: UIImagePickerController,
		context: Context
	) {}

	func makeCoordinator() -> Coordinator { Coordinator(done: done) }

	/// Hears what happened in Apple's camera, and passes the photo on.
	final class Coordinator: NSObject, UIImagePickerControllerDelegate,
		UINavigationControllerDelegate
	{
		let done: (UIImage?) -> Void

		init(done: @escaping (UIImage?) -> Void) { self.done = done }

		func imagePickerController(
			_ picker: UIImagePickerController,
			didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
		) {
			done(info[.originalImage] as? UIImage)
		}

		func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
			done(nil)
		}
	}
}
