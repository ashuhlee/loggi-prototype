import SwiftUI

// MARK: - EggLoader

/// Loggi's loader: a thin line draws the egg from the logo, then runs out again.
/// Made from the Figma screen "Snap it, estimating" on the Dump page.
struct EggLoader: View {
	// MARK: Passed in

	/// Fades in under the egg when loading takes a while.
	let text: String

	/// Seconds before the text shows.
	var textDelay = 3.0

	// MARK: Timing

	/// One round, in seconds. The line draws, waits, runs out, and there's a short rest.
	private let round = 2.4
	private let draws = 0.0...0.9
	private let runsOut = 1.3...2.2

	// MARK: State (what it remembers)

	@Environment(\.accessibilityReduceMotion) private var reduceMotion

	@State private var start = Date.now
	@State private var showsText = false

	// MARK: Body (what it shows)

	var body: some View {
		TimelineView(.animation(paused: reduceMotion)) { now in
			let time = now.date.timeIntervalSince(start).truncatingRemainder(
				dividingBy: round
			)

			EggLine()
				.trim(
					from: reduceMotion ? 0 : progress(time, in: runsOut),
					to: reduceMotion ? 1 : progress(time, in: draws)
				)
				.stroke(
					Color.loader,
					style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
				)
		}
		.frame(width: 61, height: 61)
		.overlay(alignment: .top) {
			// Hangs under the egg, so the egg stays put when the text comes in.
			Text(text)
				.font(.system(size: 16, weight: .medium))
				.foregroundStyle(Color.loader)
				.fixedSize()
				.opacity(showsText ? 1 : 0)
				.offset(y: 74.5)
		}

		// What VoiceOver says
		.accessibilityElement()
		.accessibilityLabel(text)

		// The text comes in later
		.task {
			try? await Task.sleep(for: .seconds(textDelay))
			guard !Task.isCancelled else { return }
			withAnimation(.easeOut(duration: 0.4)) { showsText = true }
		}
	}

	// MARK: How far along the line is

	private func progress(_ time: Double, in span: ClosedRange<Double>) -> Double
	{
		let part = (time - span.lowerBound) / (span.upperBound - span.lowerBound)
		return UnitCurve.easeInOut.value(at: min(max(part, 0), 1))
	}
}

// MARK: - EggLine

/// The outline of the egg, as one line that starts on the left and goes around clockwise.
private struct EggLine: Shape {
	func path(in rect: CGRect) -> Path {
		// Measured on the 64 wide egg in Figma.
		let corner = 17.23
		let inner = 8.62

		var path = Path()

		// Top left
		path.addArc(
			center: CGPoint(x: corner, y: corner),
			radius: corner,
			startAngle: .degrees(180),
			endAngle: .degrees(360),
			clockwise: false
		)

		// Top right, the only corner that curves inward
		path.addArc(
			center: CGPoint(x: 43.08, y: 20.92),
			radius: inner,
			startAngle: .degrees(180),
			endAngle: .degrees(90),
			clockwise: true
		)

		// Bottom right
		path.addArc(
			center: CGPoint(x: 46.77, y: 46.77),
			radius: corner,
			startAngle: .degrees(270),
			endAngle: .degrees(450),
			clockwise: false
		)

		// Bottom left, then back up to the start
		path.addArc(
			center: CGPoint(x: corner, y: 46.77),
			radius: corner,
			startAngle: .degrees(90),
			endAngle: .degrees(180),
			clockwise: false
		)
		path.addLine(to: CGPoint(x: 0, y: corner))

		// Drawn 64 wide, so make it fit
		return path.applying(
			CGAffineTransform(scaleX: rect.width / 64, y: rect.height / 64)
		).offsetBy(dx: rect.minX, dy: rect.minY)
	}
}

// MARK: - Preview

#Preview {
	EggLoader(text: "Getting your photo…").frame(width: 345, height: 300)
		.background(Color.surface)
}
