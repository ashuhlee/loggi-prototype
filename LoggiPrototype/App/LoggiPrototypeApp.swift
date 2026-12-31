import FirebaseAppCheck
import FirebaseCore
import SwiftUI

@main
struct LoggiPrototypeApp: App {
	init() {
		
		AppCheck.setAppCheckProviderFactory(AppCheckDebugProviderFactory())
		FirebaseApp.configure()
		
		// Apple's back button with custom arrow in it instead of default
		UINavigationBar.appearance().backIndicatorImage = .backArrow
		UINavigationBar.appearance().backIndicatorTransitionMaskImage = .backArrow
	}

	var body: some Scene {
		WindowGroup {
			MainView()
		}
	}
}
