import AVFoundation
import UIKit

/// Whether the camera can be used, and asking for it.
enum CameraAccess {
	/// The simulator shows a camera, but it can't take a photo.
	static var works: Bool {
		#if targetEnvironment(simulator)
			false
		#else
			UIImagePickerController.isSourceTypeAvailable(.camera)
		#endif
	}

	static var status: AVAuthorizationStatus {
		AVCaptureDevice.authorizationStatus(for: .video)
	}

	static func askForAccess() async -> Bool {
		await AVCaptureDevice.requestAccess(for: .video)
	}
}
