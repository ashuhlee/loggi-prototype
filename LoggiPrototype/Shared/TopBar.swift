import SwiftUI

// The glass buttons at the top of Today, Goals and Trends.

/// Opens the calendar. Just the icon, or with the word next to it.
struct CalendarButton: View {
    var showsTitle = false
    @State private var showsCalendar = false

    var body: some View {
        Button { showsCalendar = true } label: {
            HStack(spacing: 5) {
                BarIcon(name: .calendar)
                if showsTitle { Text("Calendar").font(.system(size: 16, weight: .medium)) }
            }
            .padding(.leading, showsTitle ? 11 : 0)
            .padding(.trailing, showsTitle ? 19 : 0)
            .frame(minWidth: 48, minHeight: 48)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .capsule)
        .accessibilityLabel("Calendar")
        .sheet(isPresented: $showsCalendar) { CalendarSheet { showsCalendar = false } }
    }
}

/// New log and Add goal. Doesn't open anything yet.
struct AddButton: View {
    let title: String
    let tint: Color
    let width: CGFloat

    var body: some View {
        HStack(spacing: 0) {
            Text(title).font(.system(size: 16, weight: .medium))
            BarIcon(name: .plus)
        }
        .frame(width: width, height: 48)
        .glassEffect(.regular.tint(tint).interactive(), in: .capsule)
    }
}
