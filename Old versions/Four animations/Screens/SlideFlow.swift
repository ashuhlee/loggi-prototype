import SwiftUI

/// Type it and Look right? as two steps in one sheet, the way Wise does it.
///
/// Everything that moves here is Apple's: the sheet, the page that slides in as a rounded card, the X that
/// melts into a back arrow, and swiping from the left edge to go back. This can go into Loggi as it is.
struct SlideFlow: View {
    let food: Food
    let close: () -> Void

    @State private var reviewing = false

    var body: some View {
        NavigationStack {
            TypeItView(close: close, estimated: { reviewing = true })
                .navigationDestination(isPresented: $reviewing) {
                    LookRightView(food: food, foodWait: 0, close: close, edit: { reviewing = false }, showsClose: false)
                }
        }
        .environment(\.usesAppleBar, true)
        .environment(\.sheetBottomInset, 0) // Apple's sheet already keeps the home bar clear
    }
}

#Preview {
    Color.white.sheet(isPresented: .constant(true)) { SlideFlow(food: .broth, close: {}) }
}
