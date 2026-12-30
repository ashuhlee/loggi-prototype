import AVFoundation
import ImageIO
import SwiftUI
import Vision

/// iPhone's own camera screen, with Retake and Use Photo.
struct Camera: UIViewControllerRepresentable {
    /// Gets the photo, or nothing if they tapped Cancel.
    let done: (UIImage?) -> Void

    /// The simulator shows a camera, but it can't take a photo.
    static var works: Bool {
        #if targetEnvironment(simulator)
        false
        #else
        UIImagePickerController.isSourceTypeAvailable(.camera)
        #endif
    }

    static var access: AVAuthorizationStatus { AVCaptureDevice.authorizationStatus(for: .video) }
    static func askForAccess() async -> Bool { await AVCaptureDevice.requestAccess(for: .video) }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let camera = UIImagePickerController()
        camera.sourceType = .camera
        camera.delegate = context.coordinator
        return camera
    }

    func updateUIViewController(_ camera: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(done: done) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let done: (UIImage?) -> Void

        init(done: @escaping (UIImage?) -> Void) { self.done = done }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            done(info[.originalImage] as? UIImage)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { done(nil) }
    }
}

extension UIImage {
    /// Small enough to move smoothly, and always the right way up.
    nonisolated func fitted(to longestSide: CGFloat = 1600) -> UIImage {
        let shrink = min(1, longestSide / max(size.width, size.height))
        let size = CGSize(width: size.width * shrink, height: size.height * shrink)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in draw(in: CGRect(origin: .zero, size: size)) }
    }

    /// The same, straight from a file. Much faster, because the full size never gets opened.
    nonisolated static func fitted(from data: Data, to longestSide: CGFloat = 1600) -> UIImage? {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: longestSide,
        ]
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        return UIImage(cgImage: image)
    }

    /// Looks for food or a drink, on the iPhone itself. Nothing is sent anywhere.
    /// Only for this prototype, so a photo of something else shows "Not sure what that is". Gemini does this in Loggi.
    func hasFood() async -> Bool {
        #if targetEnvironment(simulator)
        return size == UIImage(resource: .samplePlate).size // The simulator can't tell what's in a photo, so only the sample plate counts
        #else
        guard let cgImage, let labels = try? await ClassifyImageRequest().perform(on: cgImage) else { return true }
        return labels.contains { ["food", "drink"].contains($0.identifier) && $0.confidence > 0.1 }
        #endif
    }
}
