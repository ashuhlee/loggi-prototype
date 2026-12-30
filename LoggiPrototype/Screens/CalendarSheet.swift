import SwiftUI

/// Opened from the calendar button on Today. Measured from the Figma screen "Calendar". No title, so it stays calm.
///
/// The sheet, its bar and the swipe between months are Apple's. Only the days are drawn by hand.
struct CalendarSheet: View {
    let close: () -> Void

    @State private var picked = SampleDays.today
    /// The month on screen. Swiping and the arrows both change it.
    @State private var month: Date? = SampleDays.months.last

    private let months = SampleDays.months
    private var monthIndex: Int { month.flatMap { months.firstIndex(of: $0) } ?? months.count - 1 }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                monthAndArrows.padding(.top, 12) // Apple's bar is a little shorter than the one in Figma
                weekdays.padding(.top, 6)
                pages.padding(.top, 6)
                pickedDay.padding(.top, 28)
                WideButton(color: .brandLime, action: close) { Text("Open this day") } // The day's page isn't built yet.
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
            }
            .buttonStyle(PressStyle())
            .foregroundStyle(Color.ink)
            .frame(maxHeight: .infinity, alignment: .top)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { BarButton(title: "Close", icon: .closeIcon, action: close) }
                ToolbarItem(placement: .topBarTrailing) { Button("Today", action: close) }
            }
        }
        .sensoryFeedback(.selection, trigger: picked)
        .presentationDetents([.height(626)]) // Apple adds the home bar's space, then shrinks the sheet a little so it floats
        .presentationBackground(.white) // Without this, Apple makes a short sheet see-through
    }

    private var monthAndArrows: some View {
        HStack(spacing: 0) {
            Text(months[monthIndex], format: .dateTime.month(.wide).year())
                .font(.system(size: 20, weight: .semibold))
                .contentTransition(.identity)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            arrow("chevron.left", label: "Previous month", by: -1)
            arrow("chevron.right", label: "Next month", by: 1)
        }
        .frame(height: 44)
        .padding(.horizontal, 24)
    }

    private func arrow(_ symbol: String, label: String, by step: Int) -> some View {
        let isLast = !months.indices.contains(monthIndex + step)
        return Button {
            withAnimation(.snappy) { month = months[monthIndex + step] }
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
                .frame(width: 56, height: 44)
                .contentShape(.rect)
        }
        .opacity(isLast ? 0.3 : 1)
        .disabled(isLast)
        .accessibilityLabel(label)
    }

    private var weekdays: some View {
        HStack(spacing: 0) {
            ForEach(Array(SampleDays.calendar.veryShortWeekdaySymbols.enumerated()), id: \.offset) { _, letter in
                Text(letter)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.softInk)
                    .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 18)
        .padding(.horizontal, 24)
        .accessibilityHidden(true) // Every day already says its weekday
    }

    private var pages: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 0) {
                ForEach(months, id: \.self) { month in
                    MonthDays(month: month, picked: $picked)
                        .padding(.horizontal, 24)
                        .containerRelativeFrame(.horizontal)
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $month)
        .scrollIndicators(.hidden)
        .frame(height: MonthDays.height)
    }

    private var pickedDay: some View {
        let log = SampleDays.logs[picked]
        return HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Text(picked, format: .dateTime.weekday(.wide).month(.wide).day())
                    .font(.system(size: 17, weight: .semibold))
                    .frame(height: 22)
                Text(log.map { "\($0.steps.formatted()) steps" } ?? "Nothing logged")
                    .font(.system(size: 15))
                    .foregroundStyle(Color.softInk)
                    .frame(height: 20)
            }
            Spacer()
            if let log {
                Text("\(Text("\(log.meals)").font(.system(size: 26, weight: .medium))) \(log.word)")
                    .font(.system(size: 17, weight: .medium))
            }
        }
        .frame(height: 42)
        .padding(.horizontal, 24)
        .accessibilityElement(children: .combine)
    }
}

/// One month of round days. Always six rows, so the button below never moves.
private struct MonthDays: View {
    let month: Date
    @Binding var picked: Date

    static let height: CGFloat = 6 * 50 + 5 * 6

    var body: some View {
        let days = SampleDays.grid(for: month)
        VStack(spacing: 6) {
            ForEach(0..<6, id: \.self) { week in
                HStack(spacing: 0) {
                    ForEach(0..<7, id: \.self) { weekday in
                        if let date = days[week * 7 + weekday] {
                            day(date)
                        } else {
                            Color.clear.frame(height: 50)
                        }
                    }
                }
            }
        }
    }

    private func day(_ date: Date) -> some View {
        let log = SampleDays.logs[date]
        let isToday = date == SampleDays.today
        let isLater = date > SampleDays.today
        let isPicked = date == picked

        return Button {
            picked = date
        } label: {
            Text(date, format: .dateTime.day())
                .font(.system(size: 17, weight: log != nil || isPicked ? .semibold : .medium))
                .foregroundStyle(isLater ? Color.ink.opacity(0.4) : log != nil || isPicked ? .ink : .softInk)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background {
                    if log != nil { Circle().fill(isToday ? Color.brandLilac : .quiet).frame(width: 40, height: 40) }
                }
                .background {
                    if isPicked {
                        Circle()
                            .strokeBorder(Color.ink, lineWidth: 2)
                            .frame(width: 48, height: 48)
                            .transition(.identity) // Jumps to the day, instead of fading in with the button's press
                    }
                }
                .contentShape(.rect)
        }
        .disabled(isLater)
        .accessibilityLabel(Text(date, format: .dateTime.weekday(.wide).month(.wide).day()))
        .accessibilityValue(isLater ? "" : (isToday ? "Today, " : "") + SampleDays.meals(log))
        .accessibilityAddTraits(isPicked ? .isSelected : [])
    }
}

/// Made-up days that match the Trends and Steps screens in Figma: 18 meals and 49,609 steps that week.
private enum SampleDays {
    struct Log {
        let meals, steps: Int
        var word: String { meals == 1 ? "meal" : "meals" }
    }

    static func meals(_ log: Log?) -> String { log.map { "\($0.meals) \($0.word)" } ?? "Nothing logged" }

    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US")
        return calendar
    }()

    static let today = date(2027, 1, 13)
    /// The past year. There's nothing after this month, because days to come can't be logged.
    static let months = (0...12).reversed().compactMap { calendar.date(byAdding: .month, value: -$0, to: date(2027, 1, 1)) }
    static let logs: [Date: Log] = [
        date(2027, 1, 7): Log(meals: 2, steps: 7120),
        date(2027, 1, 8): Log(meals: 3, steps: 6284),
        date(2027, 1, 9): Log(meals: 3, steps: 9310),
        date(2027, 1, 10): Log(meals: 2, steps: 5390),
        date(2027, 1, 11): Log(meals: 4, steps: 7466),
        date(2027, 1, 12): Log(meals: 3, steps: 7611),
        today: Log(meals: 1, steps: 6428),
    ]

    /// 42 places, with nothing where the month hasn't started or is already over.
    static func grid(for month: Date) -> [Date?] {
        let blanks = calendar.component(.weekday, from: month) - 1
        let count = calendar.range(of: .day, in: .month, for: month)?.count ?? 30
        return (0..<42).map { place in
            (blanks..<blanks + count).contains(place) ? calendar.date(byAdding: .day, value: place - blanks, to: month) : nil
        }
    }

    private static func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day)) ?? .distantPast
    }
}

#Preview {
    Color.white.sheet(isPresented: .constant(true)) { CalendarSheet(close: {}) }
}
