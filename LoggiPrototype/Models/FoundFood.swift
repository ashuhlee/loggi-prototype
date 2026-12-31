import FoundationModels

@Generable struct FoundFood {
	var name: String
	var emoji: String

	@Guide(description: "How many there are, like 2 for two eggs")
	var count: Int

	@Guide(description: "Calories for one of them")
	var caloriesEach: Int
}
