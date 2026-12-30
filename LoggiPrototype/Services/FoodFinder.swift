import UIKit
import Vision

extension UIImage {
	/// Looks for food or a drink, on the iPhone itself. Nothing is sent anywhere.
	/// Only for this prototype, so a photo of something else shows "Not sure what that is". Gemini does this in Loggi.
	func hasFood() async -> Bool {
		#if targetEnvironment(simulator)
			// The simulator can't tell what's in a photo, so only the sample plate counts
			return size == UIImage(resource: .samplePlate).size
		#else
			guard let cgImage,
				let labels = try? await ClassifyImageRequest().perform(on: cgImage)
			else { return true }
			return labels.contains {
				["food", "drink"].contains($0.identifier) && $0.confidence > 0.1
			}
		#endif
	}
}
