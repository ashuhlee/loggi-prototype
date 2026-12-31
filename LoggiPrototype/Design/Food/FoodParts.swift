import SwiftUI

// MARK: - Move

/// One little kick that settles on its own.
nonisolated struct Move: Sendable {
	/// How far it hops, in points on the card.
	var hop = CGSize.zero
	/// How far it turns, in degrees.
	var spin = 0.0

	/// How much it stretches. 0.1 is 10% taller.
	var stretch = 0.0
	/// The point it turns and stretches from, on the whole drawing.
	var pivot = UnitPoint.center

	/// Seconds after the food starts to arrive.
	var after = 0.0
	var spring = Spring(duration: 0.5, bounce: 0.55)

	static let still = Move()
	var isStill: Bool { hop == .zero && spin == 0 && stretch == 0 }
}

// MARK: - FoodPart

/// One picture in a drawing. `rides` is the move of whatever it sits on, like the yolk on the egg white.
struct FoodPart {
	let name: String
	var move = Move.still
	var rides = Move.still
}

// MARK: - The parts of every food

extension Food {
	/// The drawing's parts, from back to front.
	var parts: [FoodPart] {
		switch self {
		case .broth: brothParts
		case .friedEgg: friedEggParts
		case .pancakes: pancakeParts
		case .taco: tacoParts
		case .drink: drinkParts
		case .fruit: cherryParts
		case .toast: toastParts
		case .salad: saladParts
		case .sushi: sushiParts
		case .plate, .coffee: [FoodPart(name: "whole")]
		}
	}

	// MARK: Broth

	private var brothParts: [FoodPart] {
		[
			FoodPart(name: "bowl"),
			FoodPart(
				name: "herbsLeft",
				move: Move(
					hop: CGSize(width: -3, height: -6),
					spin: -5,
					pivot: UnitPoint(x: 0.38, y: 0.45),
					after: 0.24
				)
			),
			FoodPart(
				name: "herbsRight",
				move: Move(
					hop: CGSize(width: 3, height: -7),
					spin: 5,
					pivot: UnitPoint(x: 0.6, y: 0.45),
					after: 0.28
				)
			),
			FoodPart(
				name: "egg",
				move: Move(
					hop: CGSize(width: 0, height: -13),
					spin: -7,
					stretch: 0.1,
					pivot: UnitPoint(x: 0.5, y: 0.45),
					after: 0.2
				)
			),
			FoodPart(name: "shine"),
		]
	}

	// MARK: Fried egg

	private var friedEggParts: [FoodPart] {
		let white = Move(
			hop: CGSize(width: 0, height: -9),
			stretch: 0.08,
			pivot: UnitPoint(x: 0.5, y: 0.62),
			after: 0.2
		)

		let wobble = Move(
			hop: CGSize(width: 0, height: -5),
			stretch: 0.13,
			pivot: UnitPoint(x: 0.48, y: 0.54),
			after: 0.27,
			spring: Spring(duration: 0.4, bounce: 0.68)
		)

		return [
			FoodPart(name: "board"),
			FoodPart(name: "white", move: white),
			FoodPart(name: "yolk", move: wobble, rides: white),
		]
	}

	// MARK: Pancakes

	private var pancakeParts: [FoodPart] {
		[
			FoodPart(name: "stack"),
			FoodPart(
				name: "butter",
				move: Move(
					hop: CGSize(width: 0, height: -14),
					spin: 7,
					stretch: 0.14,
					pivot: UnitPoint(x: 0.5, y: 0.33),
					after: 0.18
				)
			),
		]
	}

	// MARK: Toast

	private var toastParts: [FoodPart] {
		[
			FoodPart(name: "slices"),
			FoodPart(
				name: "butter",
				move: Move(
					hop: CGSize(width: 0, height: -12),
					spin: -7,
					stretch: 0.14,
					pivot: UnitPoint(x: 0.52, y: 0.41),
					after: 0.18
				)
			),
		]
	}

	// MARK: Salad

	private var saladParts: [FoodPart] {
		// Toppings hop straight up, one after the other from left to right.
		func up(
			_ distance: Double,
			spin: Double,
			x: Double,
			y: Double,
			after: Double
		) -> Move {
			Move(
				hop: CGSize(width: 0, height: -distance),
				spin: spin,
				pivot: UnitPoint(x: x, y: y),
				after: after
			)
		}

		return [
			FoodPart(name: "bowl"),
			FoodPart(
				name: "oliveRight",
				move: up(7, spin: 10, x: 0.82, y: 0.4, after: 0.34)
			),
			FoodPart(
				name: "peppers",
				move: up(3, spin: 0, x: 0.5, y: 0.5, after: 0.18)
			),
			FoodPart(
				name: "tomatoes",
				move: up(4, spin: -2, x: 0.43, y: 0.45, after: 0.2)
			),
			FoodPart(
				name: "spinach",
				move: up(5, spin: 3, x: 0.53, y: 0.42, after: 0.23)
			),
			FoodPart(
				name: "onionRight",
				move: up(7, spin: 8, x: 0.65, y: 0.31, after: 0.3)
			),
			FoodPart(
				name: "onionLeft",
				move: up(8, spin: -8, x: 0.3, y: 0.48, after: 0.21)
			),
			FoodPart(
				name: "oliveLeft",
				move: up(10, spin: -14, x: 0.22, y: 0.41, after: 0.18)
			),
			FoodPart(
				name: "oliveTop",
				move: up(9, spin: 10, x: 0.5, y: 0.26, after: 0.25)
			),
			FoodPart(
				name: "oliveFront",
				move: up(9, spin: 12, x: 0.42, y: 0.56, after: 0.25)
			),
			FoodPart(
				name: "oliveMiddle",
				move: up(10, spin: -12, x: 0.65, y: 0.42, after: 0.31)
			),
			FoodPart(
				name: "cucumberTop",
				move: up(8, spin: -8, x: 0.26, y: 0.29, after: 0.2)
			),
			FoodPart(
				name: "cucumberFront",
				move: up(9, spin: 9, x: 0.52, y: 0.46, after: 0.28)
			),
		]
	}

	// MARK: Sushi

	private var sushiParts: [FoodPart] {
		// Each roll hops a bit later than the one before. The back one stays lower,
		// so it doesn't show above the Estimate tag.
		func up(_ distance: Double, x: Double, y: Double, after: Double) -> Move {
			Move(
				hop: CGSize(width: 0, height: -distance),
				spin: -4,
				stretch: 0.04,
				pivot: UnitPoint(x: x, y: y),
				after: after
			)
		}

		return [
			FoodPart(name: "board"),
			FoodPart(name: "rollBack", move: up(4, x: 0.65, y: 0.48, after: 0.39)),
			FoodPart(name: "rollMiddle", move: up(9, x: 0.49, y: 0.57, after: 0.28)),
			FoodPart(name: "rollFront", move: up(10, x: 0.33, y: 0.67, after: 0.17)),
		]
	}

	// MARK: Taco

	private var tacoParts: [FoodPart] {
		// Fillings pop out of the opening, up and to the left.
		func out(
			_ distance: Double,
			spin: Double = 0,
			x: Double,
			y: Double,
			after: Double
		) -> Move {
			Move(
				hop: CGSize(width: -0.6 * distance, height: -0.8 * distance),
				spin: spin,
				pivot: UnitPoint(x: x, y: y),
				after: after
			)
		}

		return [
			FoodPart(name: "back"),
			FoodPart(name: "lettuceBack", move: out(4, x: 0.4, y: 0.5, after: 0.17)),
			FoodPart(name: "meat", move: out(5, x: 0.4, y: 0.5, after: 0.19)),
			FoodPart(
				name: "bits",
				move: out(12, spin: 3, x: 0.4, y: 0.5, after: 0.2)
			),
			FoodPart(
				name: "tomatoRight",
				move: out(11, spin: 8, x: 0.8, y: 0.35, after: 0.28)
			),
			FoodPart(
				name: "tomatoLeft",
				move: out(11, spin: -8, x: 0.25, y: 0.65, after: 0.22)
			),
			FoodPart(
				name: "tomatoTop",
				move: out(15, spin: -8, x: 0.5, y: 0.25, after: 0.25)
			),
			FoodPart(
				name: "onion",
				move: out(14, spin: -10, x: 0.23, y: 0.52, after: 0.3)
			),
			FoodPart(name: "lettuce", move: out(4, x: 0.5, y: 0.5, after: 0.18)),
			FoodPart(name: "shell"),
		]
	}

	// MARK: Drink

	private var drinkParts: [FoodPart] {
		let bob = Spring(duration: 0.65, bounce: 0.6)

		let pick = Move(
			hop: CGSize(width: 2, height: -9),
			spin: 9,
			pivot: UnitPoint(x: 0.62, y: 0.35),
			after: 0.24
		)

		return [
			FoodPart(name: "glass"),
			FoodPart(
				name: "iceLow",
				move: Move(
					hop: CGSize(width: 2, height: -5),
					spin: -8,
					pivot: UnitPoint(x: 0.52, y: 0.64),
					after: 0.18,
					spring: bob
				)
			),
			FoodPart(
				name: "ice",
				move: Move(
					hop: CGSize(width: -2, height: -9),
					spin: 10,
					pivot: UnitPoint(x: 0.45, y: 0.47),
					after: 0.2,
					spring: bob
				)
			),
			FoodPart(name: "olive", move: pick),
			FoodPart(name: "rim"),
			FoodPart(name: "stick", move: pick),
			FoodPart(
				name: "orange",
				move: Move(
					hop: CGSize(width: 0, height: -4),
					spin: -11,
					pivot: UnitPoint(x: 0.5, y: 0.42),
					after: 0.18
				)
			),
		]
	}

	// MARK: Cherries

	private var cherryParts: [FoodPart] {
		// Everything swings from the top of the stem.
		let stem = UnitPoint(x: 0.488, y: 0.07)
		let right = Move(
			spin: -9,
			pivot: stem,
			after: 0.12,
			spring: Spring(duration: 0.95, bounce: 0.76)
		)

		let left = Move(
			spin: 7,
			pivot: stem,
			after: 0.2,
			spring: Spring(duration: 0.85, bounce: 0.76)
		)

		return [
			FoodPart(name: "cherryRight", move: right),
			FoodPart(name: "cherryLeft", move: left),
			FoodPart(
				name: "leafRight",
				move: Move(spin: -7, pivot: stem, after: 0.12)
			),
			FoodPart(name: "leafLeft", move: Move(spin: 7, pivot: stem, after: 0.16)),
			FoodPart(name: "stemRight", move: right),
			FoodPart(name: "stemLeft", move: left),
			FoodPart(name: "tip"),
		]
	}
}
