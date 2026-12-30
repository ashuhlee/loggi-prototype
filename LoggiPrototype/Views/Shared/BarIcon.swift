import SwiftUI

// MARK: - BarIcon

/// Loggi's own bar icons, drawn from the Figma shapes.
struct BarIcon: View {
	enum Name {
		case calendar, plus, back, close, check, home, flag, chart, camera
	}

	let name: Name
	var size: CGFloat = 24
	var color = Color.barInk

	var body: some View {
		let icon = spec

		PathShape(data: icon.data)
			.fill(color, style: FillStyle(eoFill: true))
			.frame(width: 24, height: 24)
			.offset(x: icon.x, y: icon.y)
			.scaleEffect(size / 24)
			.frame(width: size, height: size)
	}

	/// Every shape, with where it sits in its 24 by 24 box.
	private var spec: (x: CGFloat, y: CGFloat, data: String) {
		switch name {
		case .calendar:
			(
				2.8, 2.8,
				"M 13.75 12.15 C 14.49 12.15 15.09 12.75 15.09 13.5 C 15.09 14.24 14.49 14.84 13.75 14.84 C 13.00 14.84 12.40 14.24 12.40 13.5 C 12.40 12.75 13.00 12.15 13.75 12.15 Z M 5.58 2.5 L 12.91 2.5 L 12.91 0 L 14.58 0 L 14.58 2.5 L 17 2.5 C 17.82 2.50 18.5 3.17 18.5 4 L 18.5 17 C 18.5 17.82 17.82 18.5 17 18.5 L 1.5 18.5 C 0.67 18.49 0 17.82 0 17 L 0 4 C 0 3.17 0.67 2.5 1.5 2.5 L 3.91 2.5 L 3.91 0 L 5.58 0 L 5.58 2.5 Z M 1.66 16.83 L 16.83 16.83 L 16.83 4.16 L 14.58 4.16 L 14.58 5.5 L 12.91 5.5 L 12.91 4.16 L 5.58 4.16 L 5.58 5.5 L 3.91 5.5 L 3.91 4.16 L 1.66 4.16 L 1.66 16.83 Z"
			)
		case .plus:
			(
				6, 6,
				"M 6.83 5.16 L 12 5.16 L 12 6.83 L 6.83 6.83 L 6.83 12 L 5.16 12 L 5.16 6.83 L 0 6.83 L 0 5.16 L 5.16 5.16 L 5.16 0 L 6.83 0 L 6.83 5.16 Z"
			)
		case .back:
			(
				2.88, 4.44,
				"M 8.74 1.18 L 3.20 6.73 L 18.12 6.73 L 18.12 8.40 L 3.20 8.40 L 8.74 13.94 L 7.56 15.12 L 0 7.56 L 7.56 0 L 8.74 1.18 Z"
			)
		case .close:
			(
				0, 0,
				"M 13.18 12 L 20 5.18 L 18.82 4 L 12 10.82 L 5.18 4 L 4 5.18 L 10.82 12 L 4 18.82 L 5.18 20 L 12 13.18 L 18.82 20 L 20 18.82 Z"
			)
		case .check:
			(
				0, 0,
				"M 9.2 18.48 L 3.01 12.29 L 4.19 11.11 L 9.2 16.12 L 19.81 5.51 L 20.99 6.69 Z"
			)
		case .home:
			(
				0.6, 1.4,
				"M 11.36 0 C 11.55 0 11.73 0.06 11.88 0.17 L 22.67 8.58 L 22.74 8.64 L 21.70 9.95 L 20.45 8.98 L 20.45 18.08 C 20.45 18.50 20.28 18.90 19.99 19.20 C 19.69 19.50 19.29 19.66 18.87 19.66 L 3.87 19.66 C 3.45 19.66 3.04 19.50 2.75 19.20 C 2.45 18.90 2.28 18.50 2.28 18.08 L 2.28 8.97 L 1.03 9.94 L 0 8.63 L 10.84 0.17 C 10.99 0.06 11.17 0.00 11.36 0 Z M 3.95 7.67 L 3.95 18 L 8.28 18 L 8.28 12.08 C 8.28 11.66 8.45 11.26 8.74 10.96 C 9.04 10.66 9.44 10.5 9.87 10.5 L 12.87 10.5 C 13.29 10.5 13.69 10.66 13.99 10.96 C 14.28 11.26 14.45 11.66 14.45 12.08 L 14.45 18 L 18.78 18 L 18.78 7.68 L 11.36 1.89 L 3.95 7.67 Z M 9.95 18 L 12.78 18 L 12.78 12.16 L 9.95 12.16 L 9.95 18 Z"
			)
		case .flag:
			(
				2.9, 1.4,
				"M 18.15 0.13 L 13.83 6.83 L 18.15 13.53 L 18.24 13.66 L 1.66 13.66 L 1.66 21.16 L 0 21.16 L 0 0 L 18.24 0 L 18.15 0.13 Z M 1.66 12 L 15.17 12 L 11.83 6.83 L 15.17 1.66 L 1.66 1.66 L 1.66 12 Z"
			)
		case .chart:
			(
				1.4, 2.9,
				"M 6.16 19.66 L 0 19.66 L 0 10.5 L 6.16 10.5 L 6.16 19.66 Z M 1.66 18 L 4.5 18 L 4.5 12.16 L 1.66 12.16 L 1.66 18 Z M 13.66 19.66 L 7.5 19.66 L 7.5 6 L 13.66 6 L 13.66 19.66 Z M 9.16 18 L 12 18 L 12 7.66 L 9.16 7.66 L 9.16 18 Z M 21.16 19.66 L 15 19.66 L 15 0 L 21.16 0 L 21.16 19.66 Z M 16.66 18 L 19.5 18 L 19.5 1.66 L 16.66 1.66 L 16.66 18 Z"
			)
		case .camera:
			(
				1.42, 2.92,
				"M 13.58 0 C 13.71 0 13.85 0.03 13.96 0.1 C 14.08 0.16 14.19 0.26 14.26 0.37 L 15.52 2.25 L 20.33 2.25 C 20.54 2.25 20.75 2.34 20.91 2.49 C 21.06 2.65 21.15 2.86 21.15 3.08 L 21.15 15.83 C 21.15 16.04 21.06 16.25 20.91 16.41 C 20.75 16.56 20.54 16.65 20.33 16.65 L 0.83 16.65 C 0.61 16.65 0.4 16.56 0.24 16.41 C 0.09 16.25 0 16.04 0 15.83 L 0 3.08 C 0 2.86 0.09 2.65 0.24 2.49 C 0.4 2.34 0.61 2.25 0.83 2.25 L 5.63 2.25 L 6.89 0.37 C 6.96 0.26 7.07 0.16 7.19 0.1 C 7.31 0.03 7.44 0 7.58 0 L 13.58 0 Z M 6.76 3.53 C 6.69 3.64 6.58 3.74 6.46 3.8 C 6.35 3.87 6.21 3.9 6.08 3.9 L 1.65 3.9 L 1.65 15 L 19.5 15 L 19.5 3.9 L 15.08 3.9 C 14.94 3.9 14.81 3.87 14.69 3.8 C 14.57 3.74 14.46 3.64 14.39 3.53 L 13.13 1.65 L 8.02 1.65 L 6.76 3.53 Z M 9.68 4.59 C 10.57 4.41 11.49 4.5 12.33 4.85 C 13.16 5.19 13.88 5.78 14.38 6.53 C 14.88 7.29 15.15 8.17 15.15 9.08 C 15.15 10.29 14.67 11.45 13.81 12.31 C 12.95 13.17 11.79 13.65 10.58 13.65 C 9.67 13.65 8.79 13.38 8.03 12.88 C 7.28 12.38 6.69 11.66 6.35 10.83 C 6 9.99 5.91 9.07 6.09 8.18 C 6.26 7.3 6.7 6.48 7.34 5.84 C 7.98 5.2 8.8 4.76 9.68 4.59 Z M 10.58 6.15 C 10 6.15 9.43 6.32 8.95 6.64 C 8.47 6.96 8.09 7.42 7.87 7.96 C 7.65 8.49 7.59 9.08 7.71 9.65 C 7.82 10.21 8.1 10.73 8.51 11.14 C 8.92 11.55 9.44 11.83 10 11.94 C 10.57 12.06 11.16 12 11.69 11.78 C 12.23 11.56 12.69 11.18 13.01 10.7 C 13.33 10.22 13.5 9.65 13.5 9.08 C 13.5 8.3 13.19 7.56 12.64 7.01 C 12.1 6.46 11.35 6.15 10.58 6.15 Z"
			)
		}
	}
}

// MARK: - Icons for Apple's bars

extension UIImage {
	static let backArrow = barImage(.back)
	static let closeIcon = barImage(.close)
	static let checkIcon = barImage(.check)
	static let homeIcon = barImage(.home)
	static let goalsIcon = barImage(.flag)
	static let trendsIcon = barImage(.chart)

	/// One of Loggi's icons as a plain image. Bar buttons need an image to get Apple's own glass change;
	/// anything drawn in SwiftUI almost disappears while it's pressed.
	private static func barImage(_ name: BarIcon.Name) -> UIImage {
		let icon = ImageRenderer(content: BarIcon(name: name))
		icon.scale = 3

		return icon.uiImage?.withRenderingMode(.alwaysTemplate) ?? UIImage()
	}
}

// MARK: - BarButton

/// A round button in a sheet's bar, with one of Loggi's icons. VoiceOver reads the title.
struct BarButton: View {
	let title: String
	let icon: UIImage
	let action: () -> Void

	var body: some View {
		Button(action: action) {
			Label {
				Text(title)
			} icon: {
				Image(uiImage: icon)
			}
		}
	}
}

// MARK: - Drawing a path

/// Draws an SVG path made of M, L, C and Z commands.
private nonisolated struct PathShape: Shape {
	let data: String

	func path(in rect: CGRect) -> Path {
		var path = Path()
		var command = ""
		var n: [CGFloat] = []

		// Draws the last command, once all its numbers are in
		func draw() {
			switch command {
			case "M": path.move(to: CGPoint(x: n[0], y: n[1]))
			case "L": path.addLine(to: CGPoint(x: n[0], y: n[1]))
			case "C":
				path.addCurve(
					to: CGPoint(x: n[4], y: n[5]),
					control1: CGPoint(x: n[0], y: n[1]),
					control2: CGPoint(x: n[2], y: n[3])
				)
			case "Z": path.closeSubpath()
			default: break
			}
			n = []
		}

		// A letter starts a new command, and the numbers after it belong to it
		for token in data.split(separator: " ") {
			if let number = Double(token) {
				n.append(number)
			} else {
				draw()
				command = String(token)
			}
		}
		draw()
		return path
	}
}
