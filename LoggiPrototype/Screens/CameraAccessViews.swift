import SwiftUI

private let photoPromise = "Only the photo you use is sent, without\nits location. Loggi doesn’t keep it."

/// Comes up once, before iPhone's own question. Apple asks for a single button here and no way to close it.
struct AllowCameraView: View {
    let next: () -> Void

    var body: some View {
        SheetPage(title: "Snap it", hasBigHeading: false, footnote: photoPromise) {
            StatusMessage(title: "Allow camera access", detail: "Snap your plate and Loggi estimates\nthe calories. iPhone will ask you next.") {
                IconCircle(icon: "camera.fill", size: 26)
            }
        } actions: {
            WideButton(color: .brandLime, action: next) { Text("Continue") }
        }
        .navigationBarBackButtonHidden()
        .interactiveDismissDisabled()
    }
}

/// For anyone who said no to the camera before. Only Settings can turn it back on.
struct CameraOffView: View {
    /// Leave out when there's a back arrow instead.
    var close: (() -> Void)?
    let choosePhoto: () -> Void

    @Environment(\.openURL) private var openURL

    var body: some View {
        SheetPage(title: "Snap it", close: close, hasBigHeading: false, footnote: photoPromise) {
            StatusMessage(title: "Camera is off", detail: "Turn on Camera for Loggi in Settings,\nor choose a photo you already have.") {
                IconCircle(icon: "camera.fill", size: 26)
            }
        } actions: {
            WideButton(color: .brandLime, action: openSettings) { Text("Open Settings") }
            WideButton(action: choosePhoto) { Text("Choose a photo") }
        }
        .navigationBarBackButtonHidden(close != nil)
    }

    private func openSettings() {
        if let settings = URL(string: UIApplication.openSettingsURLString) { openURL(settings) }
    }
}

#Preview("Asking first") {
    NavigationStack { AllowCameraView(next: {}) }
}

#Preview("Camera is off") {
    NavigationStack { CameraOffView(close: {}, choosePhoto: {}) }
}
