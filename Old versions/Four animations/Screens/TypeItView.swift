import SwiftUI

/// The "Type it" sheet with a meal typed in, measured from the Figma screens "Type it" and "Type it, estimating".
struct TypeItView: View {
    var close: (() -> Void)?
    /// Off when a loading page does the waiting instead of the button.
    var waitsHere = true
    /// Called when the pretend estimate is ready.
    let estimated: () -> Void

    /// How long the pretend estimate takes, in seconds.
    private let estimateTime = 1.2

    @State private var estimating = false
    @State private var typed = MealItem.typed
    @FocusState private var isTyping: Bool
    @Environment(\.usesAppleBar) private var canType // Only Apple's sheet makes room for the keyboard

    var body: some View {
        SheetPage(title: "Type it", close: close, isTyping: isTyping) {
            VStack(alignment: .leading, spacing: 16) {
                MealAndTime()
                TextField("What did you eat?", text: $typed, axis: .vertical)
                    .focused($isTyping)
                    .allowsHitTesting(canType)
                    .font(.system(size: 17, weight: .medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                    .background(Color.surface, in: .rect(cornerRadius: 28, style: .circular))
                spotted
            }
            .padding(.horizontal, 24)
        } actions: {
            WideButton(color: estimating ? .quiet : .brandLime, action: estimate) {
                HStack(spacing: 6) {
                    if estimating {
                        ProgressView()
                        Text("Estimating…").foregroundStyle(Color.softInk)
                    } else {
                        Image(systemName: "sparkles").scaleEffect(y: -1)
                        Text("Estimate meal")
                    }
                }
            }
            .allowsHitTesting(!estimating)
            WideButton(action: {}) { Text("Enter it manually") } // Doesn't go anywhere yet.
        }
        .task(id: estimating) {
            guard estimating else { return }
            try? await Task.sleep(for: .seconds(estimateTime))
            guard !Task.isCancelled else { return }
            estimated()

            // Once it's out of view, get the button ready for anyone who comes back.
            try? await Task.sleep(for: .seconds(1.2))
            estimating = false
        }
    }

    private func estimate() {
        isTyping = false
        if waitsHere { estimating = true } else { estimated() }
    }

    private var spotted: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Spotted so far")
                .font(.system(size: 15, weight: .semibold))
                .frame(height: 22)
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    chip("Eggs × 2", .tilePeach)
                    chip("Toast", .brandLilac)
                    chip("Oat latte", .tileBlue)
                }
                chip("Whipped cream", .brandPink)
            }
        }
    }

    private func chip(_ name: String, _ color: Color) -> some View {
        Text(name)
            .font(.system(size: 16, weight: .semibold))
            .padding(.horizontal, 16)
            .frame(height: 44)
            .background(color, in: .capsule)
    }
}

#Preview {
    TypeItView(close: {}, estimated: {})
}
