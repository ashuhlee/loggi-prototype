import Foundation

/// Made-up days that match the Trends and Steps screens in Figma: 18 meals and 49,609 steps that week.
enum SampleDays {
	struct Log {
		let meals, steps: Int
		var word: String { meals == 1 ? "meal" : "meals" }
	}

	static func meals(_ log: Log?) -> String {
		log.map { "\($0.meals) \($0.word)" } ?? "Nothing logged"
	}

	static let calendar: Calendar = {
		var calendar = Calendar(identifier: .gregorian)
		calendar.locale = Locale(identifier: "en_US")
		return calendar
	}()

	static let today = date(2027, 1, 13)

	/// The past year. There's nothing after this month, because days to come can't be logged.
	static let months = (0...12).reversed().compactMap {
		calendar.date(byAdding: .month, value: -$0, to: date(2027, 1, 1))
	}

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
			(blanks..<blanks + count).contains(place)
				? calendar.date(byAdding: .day, value: place - blanks, to: month) : nil
		}
	}

	private static func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
		calendar.date(from: DateComponents(year: year, month: month, day: day))
			?? .distantPast
	}
}
