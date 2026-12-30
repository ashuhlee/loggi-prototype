import SwiftUI

/// The three tabs. The bar is Apple's, with Loggi's icons in it.
struct MainView: View {
    private enum Page { case today, goals, trends }
    @State private var page = Page.today

    var body: some View {
        TabView(selection: $page) {
            Tab(value: Page.today) { TodayView() } label: { label("Today", icon: .homeIcon) }
            Tab(value: Page.goals) { GoalsView() } label: { label("Goals", icon: .goalsIcon) }
            Tab(value: Page.trends) { TrendsView { page = .today } } label: { label("Trends", icon: .trendsIcon) }
        }
        .tint(.barInk)
        .preferredColorScheme(.light)
    }

    private func label(_ title: String, icon: UIImage) -> some View {
        Label { Text(title) } icon: { Image(uiImage: icon) }
    }
}

#Preview {
    MainView()
}
