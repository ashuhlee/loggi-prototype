import SwiftUI

/// The logic behind the calendar: the month on screen, the picked day, and what was logged.
@Observable final class CalendarViewModel {
	// MARK: The month

	let months = SampleDays.months

	/// The month on screen. Swiping and the arrows both change it.
	var month: Date? = SampleDays.months.last

	private var monthIndex: Int {
		month.flatMap { months.firstIndex(of: $0) } ?? months.count - 1
	}

	var shownMonth: Date { months[monthIndex] }

	func canMove(by step: Int) -> Bool {
		months.indices.contains(monthIndex + step)
	}

	func move(by step: Int) {
		month = months[monthIndex + step]
	}

	// MARK: The days

	var picked = SampleDays.today

	let weekdayLetters = SampleDays.calendar.veryShortWeekdaySymbols

	func days(in month: Date) -> [Date?] { SampleDays.grid(for: month) }
	func log(on date: Date) -> SampleDays.Log? { SampleDays.logs[date] }

	func isToday(_ date: Date) -> Bool { date == SampleDays.today }
	func isLater(_ date: Date) -> Bool { date > SampleDays.today }

	/// What VoiceOver says after the date.
	func spoken(_ date: Date) -> String {
		if isLater(date) { return "" }
		return (isToday(date) ? "Today, " : "") + SampleDays.meals(log(on: date))
	}
}
