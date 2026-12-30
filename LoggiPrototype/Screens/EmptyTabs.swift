import SwiftUI

// Goals and Trends, before there's anything in them. Measured from "Goals, none yet" and "Trends - Coming soon" in Figma.

struct GoalsView: View {
    var body: some View {
        EmptyTab(title: "Goals", date: "Wednesday, January 13") {
            CalendarButton(showsTitle: true)
            Spacer()
            AddButton(title: "Add goal", tint: .brandLime, width: 118)
        } message: {
            StatusMessage(
                title: "No goals yet",
                detail: "Start with something small.\nLoggi ticks off what it can see.",
                detailColor: .ink,
                gap: 8
            ) { Image("Buddy/toast-calm").resizable() }
        } button: {
            WideButton(color: .brandLime, action: {}) { // Doesn't go anywhere yet.
                Label("Add goal", systemImage: "plus")
            }
        }
    }
}

struct TrendsView: View {
    let goHome: () -> Void
    @State private var showsCalendar = false

    var body: some View {
        EmptyTab(title: "Trends") {
            Spacer()
            Button(action: goHome) {
                BarIcon(name: .home)
                    .frame(width: 48, height: 48)
                    .contentShape(.circle)
            }
            .glassEffect(.regular.interactive(), in: .circle)
            .accessibilityLabel("Today")
        } message: {
            StatusMessage(
                title: "Coming soon",
                detail: "Your meals, steps and weight in one place.\nFor now, past days are in your calendar.",
                detailColor: .ink,
                gap: 8
            ) { Image("Buddy/toast-asleep").resizable() }
        } button: {
            WideButton(color: .brandLime) { showsCalendar = true } label: {
                Label("Open calendar", systemImage: "calendar")
            }
            .sheet(isPresented: $showsCalendar) { CalendarSheet { showsCalendar = false } }
        }
    }
}

/// The heading at the top, and a message with one button in the middle of what's left.
private struct EmptyTab<Bar: View, Message: View, Action: View>: View {
    let title: String
    var date: String?
    @ViewBuilder let bar: Bar
    @ViewBuilder let message: Message
    @ViewBuilder let button: Action

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) { bar }
                .foregroundStyle(Color.barInk)
                .frame(height: 48)
                .padding(.top, 10)
            Text(title)
                .font(.system(size: 28, weight: .semibold))
                .accessibilityAddTraits(.isHeader)
                .frame(height: 34)
                .padding(.top, 28)
            if let date {
                Text(date)
                    .font(.system(size: 17))
                    .foregroundStyle(Color.softInk)
                    .frame(height: 22)
                    .padding(.top, 2)
            }
            VStack(spacing: 28) {
                message.fixedSize(horizontal: false, vertical: true)
                button.labelIconToTitleSpacing(6)
            }
            .frame(maxHeight: .infinity)
        }
        .padding(.horizontal, 24)
        .foregroundStyle(Color.ink)
        .buttonStyle(.plain)
        .background(.white)
    }
}

#Preview("Goals") { GoalsView() }
#Preview("Trends") { TrendsView {} }
