import SwiftUI

/// "Enter calories myself" from the Estimate menu. Measured from the Figma screens "Enter total" and "Enter total, keyboard".
///
/// Figma also has a switch to "Each item" here. This page comes from the list of items, so the back arrow does that.
struct EnterTotalView: View {
    let save: () -> Void

    private enum Field { case calories, words }

    /// Only digits. Empty means no calories.
    @State private var calories: String
    /// Until the number is changed.
    @State private var isEstimate = true
    @State private var words: String
    @FocusState private var field: Field?
    @Environment(\.meal) private var meal

    /// Starts with the estimate, so there's something to correct.
    init(total: Int, words: String, save: @escaping () -> Void) {
        self.save = save
        _calories = State(initialValue: total > 0 ? "\(total)" : "")
        _words = State(initialValue: words)
    }

    private var hasWords: Bool { !words.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        SheetPage(title: "Enter it manually", isTyping: field != nil) {
            VStack(alignment: .leading, spacing: 16) {
                MealAndTime()
                caloriesBox
                TextField("What did you eat?", text: $words, prompt: Text("What did you eat?").foregroundStyle(Color.softInk), axis: .vertical)
                    .focused($field, equals: .words)
                    .mealTextBox()
            }
            .padding(.horizontal, 24)
        } actions: {
            saveButton
        }
    }

    @ViewBuilder private var saveButton: some View {
        let isEmpty = calories.isEmpty && !hasWords
        WideButton(color: calories.isEmpty ? .quiet : .brandLime, action: save) {
            Text(calories.isEmpty && hasWords ? "Save without calories" : "Save \(meal.wrappedValue.rawValue)")
                .foregroundStyle(isEmpty ? Color.softInk : .ink)
        }
        .disabled(isEmpty)
    }

    private var caloriesBox: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Calories")
                .font(.system(size: 15, weight: .semibold))
                .frame(height: 22)
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                TextField("Calories", text: $calories, prompt: Text("0").foregroundStyle(Color.softInk))
                    .focused($field, equals: .calories)
                    .keyboardType(.numberPad)
                    .font(.custom("Lokeya", size: 44))
                    .tint(.link)
                    .fixedSize() // As wide as the number, so kcal stays next to it
                Text("kcal")
                    .font(.custom("Lokeya", size: 20))
                    .accessibilityHidden(true)
            }
            .frame(height: 48)
        }
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .frame(height: 100, alignment: .topLeading)
        .background(Color.surface, in: .rect(cornerRadius: 26, style: .circular))
        .overlay {
            if field == .calories {
                RoundedRectangle(cornerRadius: 26, style: .circular).strokeBorder(Color.ink, lineWidth: 2).transition(.identity)
            }
        }
        .contentShape(.rect)
        .onTapGesture { field = .calories }
        .onChange(of: calories, tidy)
    }

    /// Keeps up to four digits, without zeros in front. Pasted words don't get in.
    /// The first number typed replaces the estimate, so nobody has to delete it first.
    private func tidy(from old: String, to new: String) {
        var typed = new[...]
        if isEstimate, new.count > old.count {
            if new.hasPrefix(old) { typed = new.dropFirst(old.count) } else if new.hasSuffix(old) { typed = new.dropLast(old.count) }
        }
        isEstimate = false
        let digits = String(typed.filter { $0.isASCII && $0.isNumber }.drop { $0 == "0" }.prefix(4))
        if digits != new { calories = digits }
    }
}

#Preview {
    NavigationStack { EnterTotalView(total: 600, words: MealItem.typed, save: {}) }
}
