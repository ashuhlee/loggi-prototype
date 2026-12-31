import FoundationModels
import Playgrounds

#Playground {
	let foods = try await Estimator.foods(
		in: "Two eggs on toast and an oat latte"
	)
	print(foods)
}
