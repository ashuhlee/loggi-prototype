import SwiftUI

@main
struct LoggiPrototypeApp: App {
    init() {
        // Apple's back button with Loggi's own arrow in it, instead of the usual chevron.
        UINavigationBar.appearance().backIndicatorImage = .backArrow
        UINavigationBar.appearance().backIndicatorTransitionMaskImage = .backArrow
    }

    var body: some Scene {
        WindowGroup {
            MainView()
        }
    }
}
