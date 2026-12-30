import ImageIO
import UIKit

extension UIImage {
	/// Small enough to move smoothly, and always the right way up.
	nonisolated func fitted(to longestSide: CGFloat = 1600) -> UIImage {
		let shrink = min(1, longestSide / max(size.width, size.height))
		let size = CGSize(width: size.width * shrink, height: size.height * shrink)

		let format = UIGraphicsImageRendererFormat()
		format.scale = 1
		format.opaque = true

		return UIGraphicsImageRenderer(size: size, format: format).image { _ in
			draw(in: CGRect(origin: .zero, size: size))
		}
	}

	/// The same, straight from a file. Much faster, because the full size never gets opened.
	nonisolated static func fitted(
		from data: Data,
		to longestSide: CGFloat = 1600
	) -> UIImage? {
		let options: [CFString: Any] = [
			kCGImageSourceCreateThumbnailFromImageAlways: true,
			kCGImageSourceCreateThumbnailWithTransform: true,
			kCGImageSourceShouldCacheImmediately: true,
			kCGImageSourceThumbnailMaxPixelSize: longestSide,
		]

		guard let source = CGImageSourceCreateWithData(data as CFData, nil),
			let image = CGImageSourceCreateThumbnailAtIndex(
				source,
				0,
				options as CFDictionary
			)
		else { return nil }

		return UIImage(cgImage: image)
	}
}
