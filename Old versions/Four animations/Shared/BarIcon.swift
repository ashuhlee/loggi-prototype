import SwiftUI

/// Loggi's own bar icons, drawn from the Figma shapes.
struct BarIcon: View {
    enum Name { case calendar, plus, back, home, flag, chart }
    let name: Name
    var body: some View {
        let icon = spec
        PathShape(data: icon.data)
            .fill(Color.barInk, style: FillStyle(eoFill: true))
            .frame(width: 24, height: 24)
            .offset(x: icon.x, y: icon.y)
    }
    private var spec: (x: CGFloat, y: CGFloat, data: String) {
        switch name {
        case .calendar: (2.8, 2.8, "M 13.75 12.15 C 14.49 12.15 15.09 12.75 15.09 13.5 C 15.09 14.24 14.49 14.84 13.75 14.84 C 13.00 14.84 12.40 14.24 12.40 13.5 C 12.40 12.75 13.00 12.15 13.75 12.15 Z M 5.58 2.5 L 12.91 2.5 L 12.91 0 L 14.58 0 L 14.58 2.5 L 17 2.5 C 17.82 2.50 18.5 3.17 18.5 4 L 18.5 17 C 18.5 17.82 17.82 18.5 17 18.5 L 1.5 18.5 C 0.67 18.49 0 17.82 0 17 L 0 4 C 0 3.17 0.67 2.5 1.5 2.5 L 3.91 2.5 L 3.91 0 L 5.58 0 L 5.58 2.5 Z M 1.66 16.83 L 16.83 16.83 L 16.83 4.16 L 14.58 4.16 L 14.58 5.5 L 12.91 5.5 L 12.91 4.16 L 5.58 4.16 L 5.58 5.5 L 3.91 5.5 L 3.91 4.16 L 1.66 4.16 L 1.66 16.83 Z")
        case .plus: (6, 6, "M 6.83 5.16 L 12 5.16 L 12 6.83 L 6.83 6.83 L 6.83 12 L 5.16 12 L 5.16 6.83 L 0 6.83 L 0 5.16 L 5.16 5.16 L 5.16 0 L 6.83 0 L 6.83 5.16 Z")
        case .back: (2.88, 4.44, "M 8.74 1.18 L 3.20 6.73 L 18.12 6.73 L 18.12 8.40 L 3.20 8.40 L 8.74 13.94 L 7.56 15.12 L 0 7.56 L 7.56 0 L 8.74 1.18 Z")
        case .home: (0.6, 1.4, "M 11.36 0 C 11.55 0 11.73 0.06 11.88 0.17 L 22.67 8.58 L 22.74 8.64 L 21.70 9.95 L 20.45 8.98 L 20.45 18.08 C 20.45 18.50 20.28 18.90 19.99 19.20 C 19.69 19.50 19.29 19.66 18.87 19.66 L 3.87 19.66 C 3.45 19.66 3.04 19.50 2.75 19.20 C 2.45 18.90 2.28 18.50 2.28 18.08 L 2.28 8.97 L 1.03 9.94 L 0 8.63 L 10.84 0.17 C 10.99 0.06 11.17 0.00 11.36 0 Z M 3.95 7.67 L 3.95 18 L 8.28 18 L 8.28 12.08 C 8.28 11.66 8.45 11.26 8.74 10.96 C 9.04 10.66 9.44 10.5 9.87 10.5 L 12.87 10.5 C 13.29 10.5 13.69 10.66 13.99 10.96 C 14.28 11.26 14.45 11.66 14.45 12.08 L 14.45 18 L 18.78 18 L 18.78 7.68 L 11.36 1.89 L 3.95 7.67 Z M 9.95 18 L 12.78 18 L 12.78 12.16 L 9.95 12.16 L 9.95 18 Z")
        case .flag: (2.9, 1.4, "M 18.15 0.13 L 13.83 6.83 L 18.15 13.53 L 18.24 13.66 L 1.66 13.66 L 1.66 21.16 L 0 21.16 L 0 0 L 18.24 0 L 18.15 0.13 Z M 1.66 12 L 15.17 12 L 11.83 6.83 L 15.17 1.66 L 1.66 1.66 L 1.66 12 Z")
        case .chart: (1.4, 2.9, "M 6.16 19.66 L 0 19.66 L 0 10.5 L 6.16 10.5 L 6.16 19.66 Z M 1.66 18 L 4.5 18 L 4.5 12.16 L 1.66 12.16 L 1.66 18 Z M 13.66 19.66 L 7.5 19.66 L 7.5 6 L 13.66 6 L 13.66 19.66 Z M 9.16 18 L 12 18 L 12 7.66 L 9.16 7.66 L 9.16 18 Z M 21.16 19.66 L 15 19.66 L 15 0 L 21.16 0 L 21.16 19.66 Z M 16.66 18 L 19.5 18 L 19.5 1.66 L 16.66 1.66 L 16.66 18 Z")
        }
    }
}

/// Draws an SVG path made of M, L, C and Z commands.
private nonisolated struct PathShape: Shape {
    let data: String

    func path(in rect: CGRect) -> Path {
        var path = Path()
        var command = ""
        var n: [CGFloat] = []

        func draw() {
            switch command {
            case "M": path.move(to: CGPoint(x: n[0], y: n[1]))
            case "L": path.addLine(to: CGPoint(x: n[0], y: n[1]))
            case "C": path.addCurve(to: CGPoint(x: n[4], y: n[5]), control1: CGPoint(x: n[0], y: n[1]), control2: CGPoint(x: n[2], y: n[3]))
            case "Z": path.closeSubpath()
            default: break
            }
            n = []
        }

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
